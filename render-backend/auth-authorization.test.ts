import test from 'node:test';
import assert from 'node:assert/strict';
import { canStaffAccessComplaint, hasAdminManagementAccess, staffComplaintSummary, staffVisitSummary } from './route-path.js';

test('primary owner legacy super-admin flag retains admin-management access', () => {
  assert.equal(hasAdminManagementAccess({ role: 'admin', isSuperAdmin: true }), true);
});

test('primary owner current capability retains admin-management access', () => {
  assert.equal(hasAdminManagementAccess({ role: 'admin', canManageAdmins: true }), true);
});

test('ordinary admins cannot manage administrator accounts', () => {
  assert.equal(hasAdminManagementAccess({ role: 'admin' }), false);
  assert.equal(hasAdminManagementAccess({ role: 'admin', canManageAdmins: false }), false);
});

test('staff cannot gain administrator management access through flags', () => {
  assert.equal(hasAdminManagementAccess({ role: 'staff', canManageAdmins: true, isSuperAdmin: true }), false);
});

test('staff complaint access is limited to explicitly assigned or self-raised cases', () => {
  assert.equal(canStaffAccessComplaint({ assignedTo: 'staff-a' }, 'staff-a'), true);
  assert.equal(canStaffAccessComplaint({ staffId: 'staff-a' }, 'staff-a'), true);
  assert.equal(canStaffAccessComplaint({ createdBy: 'staff-a' }, 'staff-a'), true);
  assert.equal(canStaffAccessComplaint({ assignedTo: 'staff-b', customerId: 'customer-a' }, 'staff-a'), false);
  assert.equal(canStaffAccessComplaint({ assignedTo: 'staff-a' }, 'staff-b'), false);
});

test('staff complaint response omits customer identity, locations, finances and colleague metadata', () => {
  const safe = staffComplaintSummary({
    id: 'ticket-a', subject: 'Router offline', details: 'Connection drops',
    priority: 'High', status: 'Assigned', createdAt: '2026-12-23T10:00:00.000Z',
    customerId: 'customer-a', customerName: 'Customer Name', phone: '9999999999', address: 'Private address',
    locationText: 'Private location', latitude: 1, longitude: 2, assignedTo: 'staff-a',
    assignedToName: 'Worker A', createdBy: 'admin-a', createdByName: 'Admin A',
    resolvedByName: 'Worker B', amount: 999, monthlyFee: 549,
    attachments: [{ mediaId: 'media-a', mimeType: 'image/jpeg', fileName: 'customer-name.jpg', size: 100, createdAt: 'now' }],
  });
  assert.deepEqual(Object.keys(safe).sort(), ['attachments','createdAt','details','id','priority','status','subject']);
  assert.deepEqual(safe.attachments, [{ mediaId: 'media-a', mimeType: 'image/jpeg', size: 100, createdAt: 'now' }]);
});

test('staff visit history omits customer identity, contact details, staff metadata and precise location', () => {
  const safe = staffVisitSummary({
    id: 'visit-a', customerId: 'customer-a', customerName: 'Private Customer',
    phone: '9999999999', address: 'Private address', latitude: 1, longitude: 2,
    staffId: 'staff-a', staffName: 'Worker A',
    purpose: 'Router check', notes: 'Checked the assigned service issue',
    visitedAt: '2026-12-24T10:00:00.000Z',
  });
  assert.deepEqual(Object.keys(safe).sort(), ['id', 'notes', 'purpose', 'visitedAt']);
  assert.equal(safe.customerName, undefined);
  assert.equal(safe.phone, undefined);
  assert.equal(safe.address, undefined);
  assert.equal(safe.latitude, undefined);
});
