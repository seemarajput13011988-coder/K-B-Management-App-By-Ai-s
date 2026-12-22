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
} finally {
  if (browser) await browser.close();
  server.kill('SIGTERM');
}
