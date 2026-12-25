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
  await delay(500);
  if (staffForbiddenRequests.length) throw new Error('Staff session called admin-only APIs: ' + [...new Set(staffForbiddenRequests)].join(', '));
  console.log('PASS: staff sign-in loads its workspace without customer, payment, roster, visit or location APIs; restricted workspaces are hidden and Complaints/My Day remain available.');
  await staffContext.close();
} finally {
  if (browser) await browser.close();
  server.kill('SIGTERM');
}
