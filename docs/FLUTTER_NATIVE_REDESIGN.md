# K&B Management Nexus — Native Flutter Redesign

## Isolation and safety
- This work lives only on `flutter-native-redesign-2026-12-16`.
- The existing production/web application, Firebase project data, Render services, and customer-facing Nexus are not changed by this branch.
- Do not merge this branch into a production branch until the owner has reviewed the APK and the feature/data acceptance checklist.

## Native target
- Flutter / Dart Android application.
- Android application ID: `kandbnet.service2010`.
- Firebase project: `kandb-net-sevice`.
- Authentication: existing Firebase Authentication.
- Business data: existing authenticated Cloud Functions API; Firestore remains server-side.
- Do not replace the API with direct client-side Firestore access.

## Design direction
- Build a distinct Android product experience, not a website inside a WebView.
- Use Material 3 foundations with a custom K&B visual language.
- Bright violet, cyan, coral and lime accents; no dark-green visual direction.
- Editorial layouts, purposeful hierarchy, expressive typography, meaningful illustration and motion; avoid repetitive dashboard tile grids.
- Native navigation, touch targets, safe areas, Android back behavior, bottom sheets and keyboard handling.
- Light and dark appearance modes.
- Keep the dashboard useful at a glance: date/time greeting, business pulse, shortcuts and recent activity.
- Admin and staff navigation must be role-aware.

## Business capabilities to port and verify
Authentication and role permissions; admin and staff accounts; customer records and search; plans; payments and collections; invoices and finance; complaints; tasks; attendance and admin corrections; consent-based shift GPS; staff operations; announcements and notifications; direct and group messaging; field visits; inventory and installations; calendar; exports; language and appearance preferences; audit history.

## Data and safety invariants
- Preserve existing customer, payment, staff, attendance, finance and audit records.
- Use the authenticated API and server-side role checks for every protected operation.
- Never ship service-account credentials or private keys in the APK or repository.
- GPS must be transparent, consent-based and limited to the active shift.
- Never automatically mark a staff member Absent solely because a shift start time passed without check-in.
- Do not silently remove existing features or change production data during the redesign.

## Current phase: design-only prototype

- The Flutter app entry point launches `lib/nexus_preview.dart`, a standalone visual prototype.
- It uses local sample data only; no Firebase initialization, authentication, Render API calls, network requests, or data writes are made by this prototype.
- Preview navigation includes Overview, Customers, Team, Attendance, and Finance.
- The top-right preview control switches Admin/Staff presentation and light/dark appearance.
- This is a visual review build, not a production-ready management app. Sample names, counts, balances and activity are illustrative.
- Do not connect services or merge the original authenticated app flow during this phase.

## Current branch progress
- [x] Create an isolated Flutter redesign branch.
- [x] Add a custom light/dark Material 3 theme.
- [x] Add a role-aware native navigation shell.
- [x] Build an isolated, sample-data-only native preview with an animated business-pulse dashboard.
- [x] Add distinct customer search/filter, team, attendance timeline, finance and AI-assistant concept screens.
- [x] Add animated page transitions, custom orbit/sparkline graphics, dark/light themes and admin/staff preview switching.
- [x] Add widget tests for overview rendering, customer filters and role switching.
- [x] Add a light/dark appearance control.
- [x] Add a Flutter Android QA workflow and initial theme tests.
- [ ] Run Flutter analyzer, tests and Android APK build successfully for the design-only prototype (latest workflow is in progress after fixing XML escaping in the generated app label).
- [ ] Complete visual QA on a real Android phone and correct layout/performance issues.
- [ ] Port create/edit/delete workflows and every existing business module.
- [ ] Verify Firebase Android app configuration and notification/GPS permissions.
- [ ] Complete admin/staff acceptance testing before any production cutover.

## Important implementation note
The AI assistant screen is currently a UI foundation only. No AI response endpoint is claimed as connected. Likewise, the first native workspace pass includes API-backed read views; write workflows must be ported and tested before this app can replace the existing management app.
