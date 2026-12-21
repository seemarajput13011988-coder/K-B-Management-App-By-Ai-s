import { readFile } from 'node:fs/promises';
import { join } from 'node:path';
const root = process.cwd();
const backendRoot = process.env.KB_RENDER_BACKEND_ROOT || join(root, 'backend-source', 'render-backend');
async function read(path) {
  try { return await readFile(join(root, path), 'utf8'); }
  catch { throw new Error('Required feature source is missing: ' + path); }
}
async function assertContains(path, markers) {
  const source = await read(path);
  const missing = markers.filter(marker => !source.includes(marker));
  if (missing.length) throw new Error(path + ' is missing required feature markers: ' + missing.join(', '));
  console.log('PASS feature source: ' + path);
}
async function assertBackendContains(path, markers) {
  const source = await readFile(join(backendRoot, path), 'utf8');
  const missing = markers.filter(marker => !source.includes(marker));
  if (missing.length) throw new Error('Render backend ' + path + ' is missing UI API contract markers: ' + missing.join(', '));
  console.log('PASS Render API contract: ' + path);
}
await assertContains('src/App.tsx', [
  'Overview','Customers','Plans & Pricing','Payments','Complaints','Tasks',
  'Finance & Billing','Subscriptions','Installations','Inventory','Calendar',
  'Admin Accounts','/api/notifications','/api/push-tokens'
]);
await assertContains('src/App.tsx', ['isSuperAdmin?:boolean','canManageAdmins?:boolean']);
await assertContains('src/StaffOperations.tsx', ['session.user.isSuperAdmin === true', '{superAdmin && <section className="panel ops-panel">']);
await assertContains('src/StaffOperations.tsx', [
  '/api/attendance','/api/attendance/gps-lost','/api/locations','/api/holidays',
  '/api/messages','/api/groups','/api/visits','/api/staff-registration-requests'
]);
await assertContains('src/FinanceWorkspace.tsx', [
  '/api/invoices','/api/invoices/generate','/api/payroll','/api/expenses','/api/customer-ledger'
]);
await assertContains('src/InventoryWorkspace.tsx', ['/api/inventory','/movements']);
await assertContains('src/InstallationsWorkspace.tsx', ['/api/installations']);
await assertContains('src/SubscriptionWorkspace.tsx', ['/api/subscriptions']);
await assertContains('src/CalendarWorkspace.tsx', ['CalendarWorkspace']);
await assertContains('src/LiveStaffMap.tsx', ['LiveStaffMap']);
await assertContains('src/appPreferences.ts', ["'light' | 'dark'", "'en' | 'hi' | 'gu'", 'Switch to day mode', 'Switch to night mode']);
await assertContains('src/lib/ota.ts', ['CapacitorUpdater.notifyAppReady','CapacitorUpdater.download','CapacitorUpdater.next','CapacitorUpdater.reload']);
await assertContains('src/App.tsx', ['GanapatiWelcome','shubh-ganesh-splash','/ganesh-welcome-original.jpg']);
await assertContains('scripts/verify-ganesh-build.mjs', ['ganesh-welcome-original.jpg','shubhGaneshArrive','shubhMandala','shubhPetalFloat']);
await assertContains('src/lib/api.ts', ['/api/auth/login','/api/auth/logout','CapacitorHttp.request']);
await assertContains('src/App.tsx', ["client.get('/api/auth/me')"]);
await assertBackendContains('server.ts', [
  "/api/_readycheck", "/api/app-updates/check", "/api/app-updates/bundle/:version", "apiHandler"
]);
await assertBackendContains('api-handler.ts', [
  "/api/auth/login", "/api/auth/me", "/api/staff-registration-requests",
  "/api/staff-registration-requests/status", "/api/customer-ledger",
  "/api/invoices", "/api/invoices/generate", "/api/payroll",
  "/api/subscriptions", "/api/inventory", "/api/installations",
  "/api/push-tokens", "/api/notifications", "/api/ai/assist"
]);
await assertBackendContains('legacy-routes.ts', [
  "'GET /api/customers'", "'GET /api/payments'", "'GET /api/complaints'",
  "'GET /api/tasks'", "'GET /api/plans'", "'GET /api/attendance'",
  "'POST /api/attendance/gps-lost'", "'POST /api/staff/live-location'",
  "'GET /api/locations'", "'GET /api/locations/history'",
  "'GET /api/holidays'", "'GET /api/messages'", "'GET /api/groups'",
  "'GET /api/visits'", "'GET /api/expenses'", "'GET /api/invoices'"
]);
await assertContains('src/InventoryWorkspace.tsx', ['setItemActive','Archive','Restore','api.put(\'/api/inventory/','Stock history was preserved']);
await assertContains('src/InstallationsWorkspace.tsx', ['deleteJob','api.delete(\'/api/installations/','Delete job']);
await assertContains('src/SubscriptionWorkspace.tsx', ['Cancel renewal','changeStatus(item,\'Cancelled\')','financial audit history']);
await assertBackendContains('api-handler.ts', [
  "path === '/api/inventory' && method === 'GET'",
  "path.startsWith('/api/inventory/') && method==='DELETE'",
  "Object.prototype.hasOwnProperty.call(body,'assignedTo')",
  "path === '/api/installations' && method === 'POST'",
  "path.startsWith('/api/installations/') && method==='DELETE'",
  "if (user.role!=='admin') { send(res,403,{error:'Only administrators can delete installation jobs.'}); return; }",
  "path.startsWith('/api/subscriptions/')",
  "Renewal history is preserved. Change the status to Cancelled instead."
]);
await assertContains('src/App.tsx', ['isQaBuild', 'qa-sandbox-banner', 'isolated test data']);
await assertContains('src/lib/api.ts', ["VITE_QA_MODE === 'true'", "'X-KB-Data-Namespace': 'preview'"]);
await assertContains('.github/workflows/approved-design-implementation-check.yml', ['VITE_QA_MODE: "true"', 'VITE_ENABLE_OTA: "false"']);
await assertBackendContains('route-path.ts', ['requestDataNamespace', 'firestoreCollectionName', "'qa__' + name", 'storageObjectPath', "'qa-preview/' + normalized"]);
await assertBackendContains('firestore-adapter.ts', ['new Proxy(rawFirestore', 'firestoreCollectionName(name)', "property === 'collectionGroup'"]);
await assertBackendContains('server.ts', ["req.get('x-kb-data-namespace')", "process.env.ENABLE_QA_NAMESPACE !== 'true'", "requestDataNamespace.run('preview'"]);
await assertBackendContains('api-handler.ts', ['requestDataNamespace.getStore() === \'preview\'', 'productionUsers', 'sourcePasswordMatches', 'qaMirroredAt']);
await assertBackendContains('legacy-routes.ts', ['storageObjectPath(\'portal-media/video/', 'storageObjectPath(\'portal-media/']);
await assertBackendContains('jobs.ts', ['runScheduledTickForAllNamespaces', "requestDataNamespace.run('production'", "requestDataNamespace.run('preview'"]);
console.log('PASS: critical app modules, UI/API feature contracts, OTA and Ganapati assets are present.');
