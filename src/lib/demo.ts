// Isolated design-lab demo backend; this file must never call production services.
type DemoRole = 'admin' | 'staff';
type DemoUser = { id: string; userId: string; displayName: string; role: DemoRole; active: boolean; canManageAdmins?: boolean };
type DemoDb = Record<string, any[]>;

const DB_KEY = 'kb-nexus-design-lab-db-v1';
const today = () => new Date().toISOString().slice(0, 10);
const stamp = () => new Date().toISOString();
const id = (prefix: string) => prefix + '-' + Date.now().toString(36) + '-' + Math.random().toString(36).slice(2, 7);

function seed(): DemoDb {
  const staff = [
    { id: 'staff-demo-1', userId: 'demo-staff', displayName: 'Demo Staff', role: 'staff', active: true, phone: '9000000001', createdAt: stamp() },
    { id: 'staff-demo-2', userId: 'rohan-demo', displayName: 'Rohan Mehta', role: 'staff', active: true, phone: '9000000002', createdAt: stamp() },
  ];
  const customers = [
    { id: 'cust-demo-1', name: 'Aarav Shah', phone: '9876500001', address: 'Nava Naroda, Ahmedabad', plan: 'Fiber 50 Mbps', monthlyFee: 599, status: 'Active', joinedAt: today(), dueDate: today(), assignedTo: staff[0].id, assignedToName: staff[0].displayName },
    { id: 'cust-demo-2', name: 'Diya Patel', phone: '9876500002', address: 'Kathwada, Ahmedabad', plan: 'Fiber 100 Mbps', monthlyFee: 799, status: 'Active', joinedAt: today(), dueDate: today(), assignedTo: staff[1].id, assignedToName: staff[1].displayName },
    { id: 'cust-demo-3', name: 'Kabir Joshi', phone: '9876500003', address: 'Haridarshan, Ahmedabad', plan: 'Air Fibre 30 Mbps', monthlyFee: 499, status: 'Inactive', joinedAt: today(), dueDate: today() },
  ];
  return {
    customers,
    payments: [
      { id: 'pay-demo-1', customerId: customers[0].id, customerName: customers[0].name, amount: 599, method: 'UPI', paidAt: today(), month: new Date().toLocaleString('en-IN', { month: 'long', year: 'numeric' }), recordedByName: 'Demo Admin' },
      { id: 'pay-demo-2', customerId: customers[1].id, customerName: customers[1].name, amount: 799, method: 'Cash', paidAt: today(), month: new Date().toLocaleString('en-IN', { month: 'long', year: 'numeric' }), recordedByName: 'Demo Staff' },
    ],
    complaints: [{ id: 'cmp-demo-1', complaintFor: 'Customer', customerId: customers[2].id, customerName: customers[2].name, subject: 'Internet speed is slow', details: 'Connection speed is lower than the selected plan.', priority: 'Normal', status: 'Pending', createdAt: stamp(), createdByName: 'Demo Staff' }],
    tasks: [{ id: 'task-demo-1', title: 'Check customer router', details: 'Visit and verify router connectivity.', assignedTo: staff[0].id, assignedToName: staff[0].displayName, priority: 'High', dueDate: today(), status: 'Pending', createdAt: stamp(), createdByName: 'Demo Admin' }],
    attendance: [{ id: 'att-demo-1', userId: staff[0].id, displayName: staff[0].displayName, workDate: today(), checkInAt: stamp(), scheduledEndAt: new Date(Date.now() + 3 * 60 * 60 * 1000).toISOString(), shiftEndTime: '19:00', dayType: 'Full day', status: 'Present' }],
    plans: [
      { id: 'plan-demo-1', name: 'Fiber 50 Mbps', provider: 'K&B NET SERVICE', speed: '50 Mbps', data: '1.5 TB', price: 599, note: 'Popular plan', details: 'Unlimited calling not included', connectionType: 'Fiber', featured: true, active: true },
      { id: 'plan-demo-2', name: 'Fiber 100 Mbps', provider: 'K&B NET SERVICE', speed: '100 Mbps', data: '2 TB', price: 799, note: 'High speed', connectionType: 'Fiber', featured: false, active: true },
    ],
    staff,
    'staff-registration-requests': [{ id: 'req-demo-1', userId: 'new-staff', displayName: 'New Staff Demo', phone: '9000000003', reason: 'Joining request', status: 'pending', createdAt: stamp() }],
    inventory: [{ id: 'inv-demo-1', name: 'Dual-band router', category: 'Router', quantity: 8, assignedTo: staff[0].id, assignedToName: staff[0].displayName, updatedAt: stamp() }],
    installations: [{ id: 'ins-demo-1', customerId: customers[0].id, customerName: customers[0].name, assignedTo: staff[0].id, assignedToName: staff[0].displayName, status: 'Scheduled', scheduledAt: stamp(), address: customers[0].address }],
    payroll: [{ id: 'payroll-demo-1', staffUserId: staff[0].id, staffName: staff[0].displayName, amount: 12000, paidAt: today(), month: new Date().toLocaleString('en-IN', { month: 'long', year: 'numeric' }), method: 'UPI', status: 'Paid' }],
    holidays: [{ id: 'holiday-demo-1', userId: staff[0].id, displayName: staff[0].displayName, startDate: today(), endDate: today(), reason: 'Personal work', status: 'pending', createdAt: stamp() }],
    admins: [{ id: 'admin-demo-1', userId: 'demo-admin', displayName: 'Demo Admin', role: 'admin', active: true, canManageAdmins: true, isSuperAdmin: true }],
    notifications: [{ id: 'note-demo-1', title: 'Welcome to Design Lab', message: 'This is sample data. Changes stay on this test device.', createdAt: stamp(), read: false, type: 'info' }],
    'retention/review': [],
    groups: [], messages: [], announcements: [], visits: [], 'workforce-settings': [],
    'location-requests': [], 'saved-locations': [], expenses: [], invoices: [], audit: [],
    'customer-ledger': [], subscriptions: [], 'push-tokens': [],
  };
}

function readDb(): DemoDb {
  try {
    const raw = localStorage.getItem(DB_KEY);
    if (raw) return { ...seed(), ...JSON.parse(raw) };
  } catch { /* Reset a malformed local demo database safely. */ }
  const initial = seed();
  try { localStorage.setItem(DB_KEY, JSON.stringify(initial)); } catch { /* In-memory fallback remains usable. */ }
  return initial;
}
function writeDb(db: DemoDb) {
  try { localStorage.setItem(DB_KEY, JSON.stringify(db)); } catch { /* Keep the current session usable if storage is unavailable. */ }
}
const collectionKey = (path: string) => path.replace(/^\/api\//, '').replace(/\/$/, '');
const asItem = (value: any) => value && typeof value === 'object' ? value : {};

export function demoApiEnabled() {
  return import.meta.env.VITE_DEMO_MODE === 'true';
}
export function demoSignIn(userId: string, password: string, role: DemoRole) {
  const normalized = userId.trim().toLowerCase();
  const expected = normalized === 'demo-admin' ? 'admin' : normalized === 'demo-staff' ? 'staff' : '';
  if (!expected || password !== 'demo12345' || expected !== role) {
    throw new Error('Demo access only: use demo-admin or demo-staff with password demo12345, and choose the matching sign-in type.');
  }
  try { sessionStorage.setItem('kb-demo-role', expected); } catch { /* Session storage is optional in preview mode. */ }
  const user: DemoUser = expected === 'admin'
    ? { id: 'admin-demo-1', userId: 'demo-admin', displayName: 'Demo Admin', role: 'admin', active: true, canManageAdmins: true }
    : { id: 'staff-demo-1', userId: 'demo-staff', displayName: 'Demo Staff', role: 'staff', active: true };
  return { token: 'demo-session-' + expected, expiresAt: Date.now() + 86400000, user };
}

export function demoRequest<T = any>(path: string, method: string, payload: Record<string, unknown> = {}): { data: T } {
  const url = new URL(path, 'https://design-lab.local');
  const cleanPath = url.pathname.replace(/\/$/, '');
  if (cleanPath === '/api/auth/me') {
    const role = sessionStorage.getItem('kb-demo-role') as DemoRole | null;
    const user = role === 'admin' ? demoSignIn('demo-admin', 'demo12345', 'admin').user : demoSignIn('demo-staff', 'demo12345', 'staff').user;
    return { data: { user } as T };
  }
  const rawKey = collectionKey(cleanPath);
  const parts = rawKey.split('/');
  const key = parts.slice(0, 2).join('/');
  const db = readDb();
  if (method === 'GET' && (cleanPath === '/api/_healthcheck')) return { data: { status: 'ok', mode: 'demo' } as T };
  const list = db[key] || db[parts[1]] || [];
  if (method === 'GET') {
    if (parts.length === 2 || (parts.length === 3 && !parts[2])) return { data: { items: list } as T };
    const record = list.find((entry: any) => String(entry.id) === parts[2]);
    if (parts.includes('media')) return { data: { url: '', dataUrl: '', mimeType: 'application/octet-stream' } as T };
    return { data: (record ? { item: record, ...record } : { item: null, items: [] }) as T };
  }
  if (method === 'POST') {
    const entry = { id: id(parts[1] || 'demo'), createdAt: stamp(), ...asItem(payload) };
    if (parts.length >= 3 && parts[2] === 'reset-password') return { data: { success: true } as T };
    if (parts.length >= 3 && parts[2] === 'media') return { data: { success: true, items: [] } as T };
    list.unshift(entry);
    db[key] = list;
    writeDb(db);
    return { data: { item: entry, id: entry.id, trackingCode: 'DEMO-TRACK', status: 'pending', message: 'Saved in local demo data only.' } as T };
  }
  if (method === 'PUT') {
    const recordId = parts[2];
    const index = list.findIndex((entry: any) => String(entry.id) === recordId);
    if (index >= 0) {
      list[index] = { ...list[index], ...asItem(payload), updatedAt: stamp() };
      db[key] = list;
      writeDb(db);
      return { data: { item: list[index], ...list[index] } as T };
    }
    return { data: { success: true } as T };
  }
  if (method === 'DELETE') {
    const recordId = parts[2];
    db[key] = list.filter((entry: any) => String(entry.id) !== recordId);
    writeDb(db);
    return { data: { success: true } as T };
  }
  return { data: { items: [] } as T };
}

export function resetDemoData() {
  const db = seed();
  writeDb(db);
  return db;
}
