# K&B Management Nexus — QA release matrix

## Test environment

- App source: fix/approved-design-login-native-api-focus-2026-12-20 (isolated QA branch).
- Android QA package: kandbnet.service2010.preview; it does not replace the installed production app.
- QA build: OTA download is deliberately disabled with VITE_ENABLE_OTA=false, so it cannot pull a production release.
- Data/API under test: the deployed Render API kandb-management-nexus-api-zv7f.onrender.com, backed by Firebase Admin / Firestore project kandb-net-sevice.
- The preview APK sends the explicit `X-KB-Data-Namespace: preview` request header. Render maps every Firestore collection to a `qa__`-prefixed collection and every Storage upload to `qa-preview/`. Requests without this header continue using the original production collections.
- On the first valid preview admin login, the API copies only that administrator's minimal identity/password-hash record into `qa__users` after verifying the entered password against the production hash. It does not copy customers, payments, staff records, attendance, invoices, GPS history, or other business data.
- Scheduled attendance/GPS/reminder/push jobs run separately for the production and preview namespaces. Preview device tokens and notifications stay under QA collections.
- This is a logically isolated namespace inside the same Firebase project and Render service, not a separately billed Firebase project. The preview banner identifies the sandbox; keep test data out of production.
- The Render service must have `ENABLE_QA_NAMESPACE=true`; without it preview requests fail closed with HTTP 503. The live backend readiness check is read-only. CI route/auth probes never create or delete live business records.
- Render backend code is tested from its actual deployed branch, render-backend-migration, not by silently replacing the production service.

## Sandbox activation gate

The QA APK is not for live business operations. Its network client is compiled with `VITE_QA_MODE=true`, it uses the preview-only Android package ID, and OTA is deliberately disabled. The Render namespace switch must be enabled and the backend deployment must be healthy before installing the QA APK. Any test records created in the app should be disposable and must never be treated as production customer or finance records.

## Feature inventory

| Area | Implementation source | Automated coverage |
|---|---|---|
| Admin/staff login, role checks, session restore/logout | src/lib/api.ts, src/App.tsx, Render api-handler.ts and legacy-routes.ts | Type-check, backend auth tests, live health/readiness, unauthenticated protected-profile check |
| Dashboard and navigation | src/App.tsx | Build + required-module audit |
| Customers, plans, payments, complaints, tasks, staff/admin accounts | src/App.tsx, Render API handlers | Build + API-contract audit; backend tests |
| Staff shifts, attendance, GPS-loss handling, location requests, live locations, saved locations and map | src/StaffOperations.tsx, src/LiveStaffMap.tsx, Render legacy routes | Build + route-contract audit; backend unit tests; device acceptance still required |
| Messages, groups, announcements, notifications and push-token registration | src/StaffOperations.tsx, src/App.tsx, Render API | Build + API-contract audit; device push delivery still required |
| Holidays, approvals and customer visits | src/StaffOperations.tsx, Render API | Build + API-contract audit |
| Finance, expenses, invoices, customer ledger, payroll and PDF export | src/FinanceWorkspace.tsx, Render API | Type-check/build + route-contract audit; real PDF/download acceptance still required |
| Inventory and movements | src/InventoryWorkspace.tsx, Render API | Type-check/build + route-contract audit |
| Installation jobs | src/InstallationsWorkspace.tsx, Render API | Type-check/build + route-contract audit |
| Subscriptions and renewals | src/SubscriptionWorkspace.tsx, Render API | Type-check/build + route-contract audit |
| Calendar | src/CalendarWorkspace.tsx | Type-check/build + module audit |
| English/Hindi/Gujarati, light/dark preferences | src/appPreferences.ts | Module audit; visual device check still required |
| Ganapati launch animation and local image asset | src/App.tsx, src/approved-design.css, scripts/verify-ganesh-build.mjs | Asset integrity and preview bundle verification |
| OTA web-bundle updates | src/lib/ota.ts, capacitor.config.ts, Render OTA endpoints, render-backend/ota.ts | OTA manifest and immutable bundle checksum are checked; QA preview has OTA off; production signed-APK activation/rollback exercise still required |

## Release gates

1. npm run build and TypeScript checks must pass.
2. Firebase Functions tests must pass (these validate that source package, not the Render session API).
3. Render backend branch type-check and unit/OTA contract tests must pass.
4. Render /api/_healthcheck and /api/_readycheck must return success; /api/auth/me without a session must return 401.
5. Feature source/API contract audit must pass.
6. Android APK must build, contain the expected React assets and carry the preview-only package ID.
7. Before any production release, test on Android hardware: both admin/staff login, remember-device toggle, role authorization, day/night and all languages, shift start/end, background GPS while screen is off, GPS loss/recovery grace-period behavior, map freshness, holidays/approvals, camera/media, push notifications, PDF save/share, payments/expenses/invoices, and OTA download/activate/rollback.
8. Do not use real financial or staff-mutating workflows for unauthenticated smoke tests; test CRUD workflows only with dedicated QA records/accounts and owner-approved test data.

## Important limits

A passing build, route contract and unauthenticated smoke test do not prove every end-to-end user flow. In particular, GPS/background service behavior, push notifications, Android permission prompts, PDF file picker behavior, and updater rollback need a real device and a controlled QA account. The CI suite must not claim these are passed just because the APK compiles.
