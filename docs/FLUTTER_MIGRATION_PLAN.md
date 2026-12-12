# K&B Management Nexus — Flutter Migration

## Goal
Replace the existing React + Capacitor Android client with a native Flutter/Dart Android client while preserving the current Firebase/Cloud Functions backend, user identities, business records, authorization rules, and K&B Customer Nexus integration.

## Branch safety
- Migration branch: `flutter-migration`, created from `firebase-migration`.
- `main` remains untouched.
- `firebase-migration` remains untouched.
- Do not deploy this branch to Firebase Hosting or production while the Flutter client is incomplete.
- Keep the current working Android app available until the Flutter app passes the acceptance checklist.

## Existing system verified from source
- Current client: React 19 + TypeScript + Vite + Capacitor 7.
- Firebase project ID: `kandb-net-sevice`.
- Existing API: Firebase Cloud Functions HTTP API in Asia South; current API base is `https://asia-south1-kandb-net-sevice.cloudfunctions.net/api`.
- Data layer: Cloud Firestore accessed through authenticated Cloud Functions; browser Firestore access is deny-by-default.
- Authentication: Firebase Authentication Email/Password; admins use their complete email; staff usernames map to `@accounts.kandbnetservice.in`.
- Android package identity to preserve: `kandbnet.service2010`.
- Existing role checks, active-account checks, record scoping, validation and audit writes are enforced server-side and must remain authoritative.
- Existing backend API inventory: `docs/API_INVENTORY.md` (59 route declarations).

## Migration architecture
- Flutter/Dart Android client.
- Firebase Authentication for sign-in and persistent identity.
- Authenticated HTTP client that sends Firebase ID tokens to the existing Cloud Functions API.
- Keep Cloud Functions and Firestore as the source of truth; do not create a parallel database or copy live records into a new schema.
- Native Android location foreground service with persistent notification and explicit consent, ported and tested before enabling GPS in Flutter.
- Firebase Messaging / local notifications only after the Android Firebase app configuration is supplied and delivery is tested.
- Preserve existing API request/response contracts wherever possible. Any necessary contract change must be backward compatible with the current app and customer portal.

## Feature parity inventory
The Flutter client must cover all existing user-facing modules, including:
- Login, session restore, logout, password change/recovery, staff registration request/status, profile and role-aware navigation.
- Admin/staff accounts, activation, deactivation, admin creation controls, protected primary owner and role permissions.
- Dashboard and date/time welcome card.
- Customers, plans, payments and customer assignments.
- Complaints, tasks, announcements, direct messages, group chat and field visits.
- Attendance check-in/check-out, full-day/half-day selection, admin corrections with reasons and audit history.
- Shift-scoped GPS sharing, consent, permission-denied/GPS-off/network-loss states, last-update time and admin live staff map.
- Finance, expenses, invoices, exports and audit history.
- Preferences, English/Hindi/Gujarati language support, light/dark theme and device/session preferences.
- Customer Nexus shared backend/API workflows.

## Non-negotiable business rules
- Never automatically mark a staff member Absent just because the scheduled shift start time passes without check-in.
- Admin creation/promotion/revocation remains restricted to the primary Super Admin's existing server-authorized workflow.
- Do not trust role or user IDs supplied by the client; rely on verified Firebase ID tokens and server-side authorization.
- GPS remains shift-scoped and consent-gated. Never claim continuous tracking when Android restrictions, force-stop, permission changes, battery settings or network loss can interrupt it.
- Do not modify production Firebase data, rules, Functions, Hosting, or the current app as part of the client migration.
- Do not commit service-account keys, private signing keys, customer exports, passwords, recovery codes or other secrets.

## Delivery phases
1. **Baseline and contract audit:** map all current screens, actions, API calls, permissions, data models and platform capabilities from the existing client.
2. **Flutter foundation:** create Flutter project, app identity, navigation, theme, localization, Firebase initialization and authenticated API client.
3. **Core parity:** port login/session, dashboard, staff/admin management, customers, plans, complaints, tasks and payments.
4. **Operations parity:** port attendance, shifts, GPS foreground service, notifications, chat, visits and admin map.
5. **Finance and settings:** port invoices, expenses, exports, audit, language and theme preferences.
6. **Verification:** static analysis, unit/widget tests, API contract tests, Android build, role-based acceptance tests and real-device tests.
7. **Controlled rollout:** produce a test APK first; compare old and new app data/actions; release only after owner approval. Keep rollback to the existing app available.

## Known prerequisites / unresolved items
- A registered Firebase Android app configuration for package `kandbnet.service2010` is required (Google Services JSON / FlutterFire options). The previous Capacitor workflow reported that the Android FCM configuration secret was missing; do not assume it is available.
- Firebase Email/Password provider, Functions secrets and production deployment status must be checked independently; a successful Flutter build does not prove backend readiness.
- Existing documentation states that no legacy AppDeploy business records have been imported into Firebase. Do not assume customer, payment, staff, attendance or finance data is already migrated.
- Existing GPS, notification, realtime chat and full role/edge-case testing have outstanding verification items. Flutter parity must not silently claim these are complete.
- Stable release signing must be configured through a secure process; never commit signing material.

## Acceptance gates
- All required screens and actions have an explicit parity checklist against the existing client.
- Admin and staff see only the data/actions allowed by the existing server-side rules.
- Existing Firebase Auth accounts continue to sign in; no password reset or account recreation is forced merely because the UI changed.
- Existing Firestore document IDs, relationships and records are unchanged.
- Customer Nexus continues using the same backend contracts and data.
- Attendance never auto-marks Absent on missed shift start.
- GPS consent, visible foreground notification, background behavior and failure states pass physical-device tests.
- Android APK installs and updates safely under the existing package identity; release signing and upgrade path are verified.
- Owner explicitly approves production rollout.
