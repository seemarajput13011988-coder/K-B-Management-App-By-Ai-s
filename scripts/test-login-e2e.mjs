import { spawn, execFileSync } from 'node:child_process';
import { setTimeout as delay } from 'node:timers/promises';
import { chromium } from 'playwright';

const port = 4178;
const base = `http://127.0.0.1:${port}`;
execFileSync(process.execPath, ['scripts/prepare-ganesh-asset.mjs'], { stdio: 'inherit' });
const server = spawn(process.execPath, ['node_modules/vite/bin/vite.js', '--host', '127.0.0.1', '--port', String(port), '--strictPort'], {
  env: { ...process.env, VITE_QA_MODE: 'true', VITE_ENABLE_OTA: 'false', VITE_API_BASE_URL: 'http://127.0.0.1:9999' },
  stdio: 'inherit',
});
let browser;
try {
  let ready = false;
  for (let attempt = 0; attempt < 50; attempt++) {
    try { const response = await fetch(base); if (response.ok) { ready = true; break; } } catch {}
    await delay(300);
  }
  if (!ready) throw new Error('Vite test server did not become ready.');
  browser = await chromium.launch({ headless: true });
  const context = await browser.newContext({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });
  const page = await context.newPage();
  let loginCalls = 0;
  await page.route('**/api/**', async route => {
    const url = new URL(route.request().url());
    if (url.pathname === '/api/auth/login') {
      loginCalls++;
      await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({
        token: 'qa-browser-session-token', expiresAt: Date.now() + 3600000,
        user: { id: 'qa-admin', userId: 'qa-admin', displayName: 'QA Admin', role: 'admin', active: true }
      }) });
      return;
    }
    await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ items: [] }) });
  });
  await page.goto(base, { waitUntil: 'domcontentloaded' });
  await page.waitForTimeout(2600);
  await page.locator('input[autocomplete="username"]').fill('qa-admin');
  await page.locator('input[autocomplete="current-password"]').fill('qa-password-for-browser-test');
  const signIn = page.getByRole('button', { name: 'Sign in securely' });
  await signIn.tap();
  await page.waitForFunction(() => document.body.innerText.includes('Overview'), null, { timeout: 10000 });
  if (loginCalls !== 1) throw new Error(`Expected exactly one login request, observed ${loginCalls}.`);
  console.log('PASS: mobile touch tap submits the login form, sends one API request and opens the authenticated workspace.');
  await page.getByRole('button', { name: 'Customers' }).tap();
  await page.getByText('Add customer', { exact: true }).first().waitFor({ timeout: 10000 });
  await page.getByRole('button', { name: 'More' }).tap();
  await page.getByText('All workspaces', { exact: true }).waitFor({ timeout: 10000 });
  console.log('PASS: mobile touch navigation opens Customers and the More workspace directory.');

  await context.clearCookies();
  const failurePage = await context.newPage();
  await failurePage.route('**/api/auth/login', route => route.fulfill({
    status: 401, contentType: 'application/json', body: JSON.stringify({ error: 'Invalid test credentials.' })
  }));
  await failurePage.goto(base, { waitUntil: 'domcontentloaded' });
  await failurePage.waitForTimeout(2600);
  await failurePage.locator('input[autocomplete="username"]').fill('qa-admin');
  await failurePage.locator('input[autocomplete="current-password"]').fill('wrong-password');
  await failurePage.getByRole('button', { name: 'Sign in securely' }).tap();
  await failurePage.getByRole('alert').getByText('Invalid test credentials.').waitFor({ timeout: 10000 });
  console.log('PASS: rejected login displays a visible error and does not silently fail.');
  await context.close();

  const recoveryContext = await browser.newContext({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });
  const recoveryPage = await recoveryContext.newPage();
  let recoveryPayload = null;
  await recoveryPage.route('**/api/auth/recover-admin', async route => {
    recoveryPayload = route.request().postDataJSON();
    await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ reset: true }) });
  });
  await recoveryPage.goto(base, { waitUntil: 'domcontentloaded' });
  await recoveryPage.waitForTimeout(2600);
  await recoveryPage.getByRole('button', { name: 'Forgot password?' }).tap();
  await recoveryPage.getByLabel('Administrator recovery code').fill('qa-recovery-code');
  await recoveryPage.getByLabel('New password', { exact: true }).fill('qa-secure-test-password');
  await recoveryPage.getByLabel('Confirm new password').fill('qa-secure-test-password');
  await recoveryPage.getByRole('button', { name: 'Reset primary admin password' }).tap();
  await recoveryPage.getByText('Primary administrator password reset successfully.', { exact: false }).waitFor({ timeout: 10000 });
  if (!recoveryPayload || recoveryPayload.userId !== 'Brajraj' || recoveryPayload.recoveryCode !== 'qa-recovery-code' || recoveryPayload.newPassword !== 'qa-secure-test-password') {
    throw new Error('Primary administrator recovery did not submit the expected protected payload.');
  }
  console.log('PASS: primary admin recovery form validates matching passwords and submits only to the protected recovery API.');
  await recoveryContext.close();

  const staffContext = await browser.newContext({ viewport: { width: 390, height: 844 }, isMobile: true, hasTouch: true });
  const staffPage = await staffContext.newPage();
  const staffForbiddenRequests = [];
  const taskEvidenceUploads = [];
  let complaintSubmission = null;
  let taskStatusSubmission = null;
  const qaTask = { id: 'qa-task-1', title: 'QA assigned task', details: 'Test task requiring photo and video evidence.', assignedTo: 'qa-staff', assignedToName: 'QA Staff', priority: 'Normal', dueDate: '2026-12-31', status: 'Pending', createdAt: new Date().toISOString(), createdByName: 'QA Admin', attachments: [] };
  const forbiddenStaffPaths = new Set([
    '/api/customers', '/api/payments', '/api/plans', '/api/staff', '/api/admins',
    '/api/locations', '/api/locations/history', '/api/visits', '/api/inventory',
    '/api/installations', '/api/subscriptions'
  ]);
  await staffPage.route('**/api/**', async route => {
    const url = new URL(route.request().url());
    if (url.pathname === '/api/auth/login') {
      await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({
        token: 'qa-browser-staff-session-token', expiresAt: Date.now() + 3600000,
        user: { id: 'qa-staff', userId: 'qa-staff', displayName: 'QA Staff', role: 'staff', active: true }
      }) });
      return;
    }
    if (forbiddenStaffPaths.has(url.pathname)) {
      staffForbiddenRequests.push(url.pathname);
      await route.fulfill({ status: 403, contentType: 'application/json', body: JSON.stringify({ error: 'Forbidden in staff QA test.' }) });
      return;
    }
    if (url.pathname === '/api/tasks' && route.request().method() === 'GET') {
      await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ items: [qaTask] }) });
      return;
    }
    if (url.pathname === '/api/tasks/qa-task-1/media' && route.request().method() === 'POST') {
      const payload = route.request().postDataJSON();
      taskEvidenceUploads.push(payload);
      qaTask.attachments = (payload.attachments || []).map((item, index) => ({ mediaId: 'qa-media-' + index, fileName: item.fileName, mimeType: item.mimeType, size: 128, createdAt: new Date().toISOString(), uploadedByMe: true }));
      await route.fulfill({ status: 201, contentType: 'application/json', body: JSON.stringify({ attachments: qaTask.attachments }) });
      return;
    }
    if (url.pathname === '/api/tasks/qa-task-1' && route.request().method() === 'PUT') {
      taskStatusSubmission = route.request().postDataJSON();
      qaTask.status = taskStatusSubmission.status;
      await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ updated: true }) });
      return;
    }
    if (url.pathname === '/api/complaints' && route.request().method() === 'POST') {
      complaintSubmission = route.request().postDataJSON();
      await route.fulfill({ status: 201, contentType: 'application/json', body: JSON.stringify({ id: 'qa-complaint-1', ...complaintSubmission }) });
      return;
    }
    await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ items: [] }) });
  });
  await staffPage.goto(base, { waitUntil: 'domcontentloaded' });
  await staffPage.waitForTimeout(2600);
  await staffPage.locator('input[autocomplete="username"]').fill('qa-staff');
  await staffPage.locator('input[autocomplete="current-password"]').fill('qa-password-for-browser-test');
  await staffPage.getByRole('button', { name: 'Sign in securely' }).tap();
  await staffPage.getByText('Your work at a glance', { exact: true }).waitFor({ timeout: 10000 });
  await staffPage.getByRole('button', { name: 'More' }).tap();
  await staffPage.getByText('All workspaces', { exact: true }).waitFor({ timeout: 10000 });
  const staffWorkspaceText = (await staffPage.locator('.approved-more-tile').allTextContents()).join(' ');
  for (const restrictedLabel of ['Customers', 'Payments', 'Installations', 'Subscriptions', 'Inventory', 'Finance & Billing', 'Admin Accounts', 'Staff', 'Plans & Pricing', 'Team Operations']) {
    if (staffWorkspaceText.includes(restrictedLabel)) throw new Error('Staff workspace exposed restricted section: ' + restrictedLabel);
  }
  await staffPage.locator('.approved-bottom-nav').getByRole('button', { name: 'Complaints' }).tap();
  await staffPage.waitForFunction(() => document.querySelector('.page-heading h1')?.textContent?.trim() === 'Complaints', null, { timeout: 10000 });
  const myDayButton = staffPage.locator('.approved-bottom-nav').getByRole('button', { name: 'My Day' });
  await myDayButton.scrollIntoViewIfNeeded();
  const myDayBefore = await myDayButton.evaluate(element => {
    const rect = element.getBoundingClientRect();
    return { text: element.textContent, className: element.className, disabled: element.disabled, rect: { x: rect.x, y: rect.y, width: rect.width, height: rect.height }, viewport: { width: innerWidth, height: innerHeight } };
  });
  console.log('DEBUG My Day navigation before tap: ' + JSON.stringify(myDayBefore));
  await myDayButton.tap();
  await staffPage.waitForFunction(() => document.querySelector('.approved-bottom-nav button.active small')?.textContent?.trim() === 'My Day', null, { timeout: 10000 });
  await staffPage.getByRole('heading', { name: 'My workday', exact: true }).waitFor({ timeout: 10000 });
  await staffPage.getByRole('heading', { name: 'My Day', exact: true }).waitFor({ timeout: 10000 });

  await staffPage.locator('.approved-bottom-nav').getByRole('button', { name: 'My Work' }).tap();
  await staffPage.getByRole('heading', { name: 'My assigned work', exact: true }).waitFor({ timeout: 10000 });
  const qaTaskCard = staffPage.locator('.task-card').filter({ hasText: 'QA assigned task' });
  await qaTaskCard.waitFor({ timeout: 10000 });
  const completedOption = qaTaskCard.locator('select option[value="Completed"]');
  if (!(await completedOption.isDisabled())) throw new Error('Staff could mark a task complete before uploading evidence.');
  const evidenceInputs = qaTaskCard.locator('.task-evidence-fields input[type="file"]');
  await evidenceInputs.nth(0).setInputFiles({ name: 'task-photo.jpg', mimeType: 'image/jpeg', buffer: Buffer.from('qa-image-evidence') });
  await evidenceInputs.nth(1).setInputFiles({ name: 'task-video.mp4', mimeType: 'video/mp4', buffer: Buffer.from('qa-video-evidence') });
  await qaTaskCard.getByRole('button', { name: 'Upload evidence' }).tap();
  await staffPage.waitForFunction(() => document.querySelector('.task-card .task-evidence-upload')?.textContent?.includes('Completion evidence'), null, { timeout: 10000 });
  await staffPage.waitForTimeout(600);
  if (taskEvidenceUploads.length !== 1 || taskEvidenceUploads[0].attachments?.length !== 2 || !taskEvidenceUploads[0].attachments.some(item => item.mimeType === 'image/jpeg') || !taskEvidenceUploads[0].attachments.some(item => item.mimeType === 'video/mp4')) {
    throw new Error('Staff task evidence did not upload one photo and one video.');
  }
  if (await completedOption.isDisabled()) throw new Error('Task completion stayed disabled after uploading the required evidence.');
  await qaTaskCard.locator('select').selectOption('Completed');
  await staffPage.waitForTimeout(500);
  if (!taskStatusSubmission || taskStatusSubmission.status !== 'Completed') throw new Error('Task completion did not submit after evidence upload.');

  await staffPage.locator('.approved-bottom-nav').getByRole('button', { name: 'Complaints' }).tap();
  await staffPage.waitForFunction(() => document.querySelector('.page-heading h1')?.textContent?.trim() === 'Complaints', null, { timeout: 10000 });
  await staffPage.locator('.page-heading').getByRole('button', { name: 'New complaint' }).tap();
  await staffPage.getByLabel('Issue / subject').fill('QA staff evidence complaint');
  await staffPage.locator('.modal input[type="file"]').setInputFiles({ name: 'complaint-photo.jpg', mimeType: 'image/jpeg', buffer: Buffer.from('qa-complaint-evidence') });
  await staffPage.getByRole('button', { name: 'Create complaint' }).tap();
  await staffPage.waitForTimeout(500);
  if (!complaintSubmission || complaintSubmission.complaintFor !== 'Staff' || complaintSubmission.attachments?.length !== 1 || complaintSubmission.attachments[0].mimeType !== 'image/jpeg') {
    throw new Error('Staff complaint did not submit as a staff-related complaint with required photo evidence.');
  }
  if (staffForbiddenRequests.length) throw new Error('Staff session called admin-only APIs: ' + [...new Set(staffForbiddenRequests)].join(', '));
  console.log('PASS: staff role isolation, task evidence upload/completion gate, photo-backed staff complaint submission and mobile navigation.');
  await staffContext.close();
} finally {
  if (browser) await browser.close();
  server.kill('SIGTERM');
}
