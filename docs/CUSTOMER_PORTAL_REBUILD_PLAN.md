# Customer Nexus integration — implementation and release plan

Target branch: `nexus-design-test`

This document is the engineering checklist for the Customer Nexus work. It is deliberately staged: do not ship a partial integration or change production hosting while a stage is failing.

## Non-negotiable constraints

- Work in this repository and the existing `nexus-design-test` branch. Do not use AppDeploy.
- Keep the active architecture: React/Vite/Capacitor frontend, Render Express API, Firestore through Firebase Admin SDK. Do not introduce a second database or a second backend.
- Never clear, reseed, or overwrite existing customer, payment, invoice, plan, or staff records.
- No customer online payment gateway or payment collection in the booking-request flow.
- A booking request is not a payment. Only an authorised admin may mark payment received.
- Generate an invoice only after an admin confirms the corresponding payment. Make invoice creation idempotent so retries cannot create duplicates.
- Keep customer-facing and admin-facing permissions enforced by the API, not merely by hiding controls.
- Never commit credentials, OTPs, tokens, private service-account JSON, or WhatsApp secrets.

## Stage 0 — baseline and evidence

- Record the branch head and working tree before edits.
- Inspect all portal entry points, authentication flows, API routes, Firestore collections/rules, invoice generation, notification delivery, and plan CRUD.
- Identify the real Firebase Hosting domain and Render service URL from checked-in configuration; do not guess or silently retain AppDeploy URLs.
- Capture baseline build/test results and existing failing tests.
- Back up/reconcile existing Firestore records before any schema migration.

## Stage 1 — customer portal UI and accessibility

- Fix focus/pressed styling so tap targets do not leave permanent text boxes or browser-default focus outlines; retain visible keyboard focus indicators.
- Verify readable contrast in both light and dark themes for text, icons, inputs, placeholders, disabled controls, alerts, and cards.
- Standardise button/icon sizing, typography, spacing, wrapping, card alignment, mobile navigation, safe areas, and scroll behaviour.
- Correct authentication-dependent actions: signed-in customers must not continue to see sign-in CTAs in places where account actions should appear.
- Keep all existing portal capabilities unless explicitly removed by the owner.
- Add About K&B, partner logos, top-connection imagery, awards, office/contact details, and static ad placements only with verified assets and factual copy.
- Do not alter the content of real awards/certificates. Any temporary AI-created awards-wall mockup must be visibly treated as a test-only decorative placeholder, never represented as an authentic award photo.

## Stage 2 — booking request lifecycle

Recommended request record (adapt to existing schema rather than creating a duplicate collection):

- `requestId`: immutable unique reference
- `customerId`, customer name and contact snapshot
- `planId` and plan-name/price snapshot at submission time
- service address and customer notes
- `status`, `createdAt`, `updatedAt`
- status history entries with actor, timestamp, and customer-safe message
- admin assignment/contact notes in admin-only fields

Customer request submission must not create a payment, invoke a payment gateway, or require a payment preference.

Suggested customer-visible statuses:
1. Request submitted
2. Under admin review
3. Contact pending
4. Customer contacted
5. Approved
6. Installation scheduled
7. Technician assigned
8. Installation completed
9. Connection activated

Allow authorised admins to make valid status transitions with server-side validation and audit events. Customer clients must not write their own status, payment state, admin notes, or invoice records.

## Stage 3 — payment confirmation and invoice

- Admin records payment received against the correct customer/request, including amount, date and method according to existing finance validation.
- Use a Firestore transaction or equivalent idempotent server operation to confirm payment and create/link exactly one invoice for the relevant request/payment.
- Store invoice reference, immutable line/plan snapshot, GST/tax calculation source, totals, issue date and payment reference.
- Notify the customer that the invoice is ready only after the invoice record is committed successfully.
- Provide an authenticated in-app invoice view/download. Do not expose public predictable invoice URLs.
- Failed notification delivery must not roll back a confirmed payment or duplicate an invoice; retries must be safe.
- Keep existing monthly invoice and finance workflows compatible.

## Stage 4 — admin-only Customer Portal Control

- Add a dedicated Customer Portal Control workspace in Management Nexus navigation, visible only to authorised admins.
- Enforce admin authorization again on every backend read/write; staff and customers must receive 403 for admin configuration endpoints.
- Provide straightforward plan create/edit/disable/archive actions, with validation and confirmation before destructive actions.
- Show booking requests with search, filters, status, customer details, plan snapshot, contact actions, payment confirmation and invoice state.
- Add a customer-preview/read-only view where possible; never expose admin-only notes or credentials in the customer preview.
- Keep a clear audit trail for plan edits, request status changes, payment confirmation, invoice issue/void, and admin actions.

## Stage 5 — WhatsApp and notifications

- Use the official WhatsApp Business Platform only after the owner supplies/configures the business account, phone-number ID, access token, approved templates and webhook verification.
- Obtain appropriate customer opt-in and honour opt-out.
- Use template-approved transactional messages and separate opt-in marketing messages.
- Queue messages after committed state changes, deduplicate by event/template/customer, retry safely, and log delivery status without storing secrets.
- In-app notifications remain the primary guaranteed record of booking and invoice updates.

## Stage 6 — verification gates

Run and record all of the following before a release:
- TypeScript typecheck and production frontend build.
- Backend unit/integration tests and lint where configured.
- Authentication tests: signed-out, signed-in, expired session, role escalation attempt, admin-only endpoints.
- Booking tests: valid request, invalid plan, unauthenticated submission, duplicate submission, concurrent submission, no payment record created.
- Tracker tests: status transition rules, history order, customer cannot mutate status, staff cannot access admin controls.
- Payment/invoice tests: unpaid request creates no invoice; admin-confirmed payment creates exactly one invoice; retry/concurrent confirmation creates no duplicate; wrong customer/request rejected.
- Notification tests: notification only after committed invoice; retry/deduplication; delivery failure does not duplicate invoice.
- Plan CRUD tests: admin create/edit/disable; staff/customer forbidden; existing plan references remain valid.
- Visual regression checks at narrow Android width, common phone width, and desktop; light and dark themes; long names, long addresses, translated labels, keyboard focus and touch states.
- Verify Firebase and Render staging/production configuration without printing secrets.
- Real-device Android acceptance and a read-only production smoke test after deliberate deployment.

## Release policy

Do not deploy automatically from this branch. Do not claim “bug-free” based only on a successful build. Publish a release only after the relevant gates above pass, the owner approves the staging result, and a rollback point is recorded.


## Owner-approved business profile and presentation content

Use the following owner-provided facts verbatim unless the owner changes them:

- Business name: K&B NET SERVICE.
- Office address: 168/A Pratapnagar, Rameshwar Cross, Meghaninagar, Ahmedabad - 380016, Gujarat.
- Contact email: brajrajsinghchauhan3517@gmail.com.
- Trusted partners: BSNL, One Broadband, RailTel, Tikona.
- Top connections / institutional relationships to showcase by place name only, with Ahmedabad, Gujarat as the shared location: NIOH; EPFO; Railway Station; Bullet Train Project; BOI Bank; Canara Bank; Bank of Baroda (BOB); Union Bank; Airport; UGVCL; IPR Ahmedabad.
- The customer-facing About Us section should explain K&B NET SERVICE's local connectivity experience, service support, plan choice, installation coordination and partner network. Do not invent years in business, coverage counts, uptime percentages, awards, or customer totals.
- Show a train photograph for Railway Station, a suitable bullet-train image for Bullet Train Project, official bank marks for BOI / Canara / BOB / Union Bank, airport imagery for Airport, and appropriate institutional/place imagery for NIOH, EPFO, UGVCL and IPR Ahmedabad. Keep the location label as “Ahmedabad, Gujarat”; do not infer street addresses for these institutions.
- Use authentic partner logos from the partners' official media/brand sources. Do not redraw logos or imply that a partner has approved a specific advertisement.
- Use bright, readable, premium telecom visuals and static image ads (not video ads). Plan prices, speeds, data limits and channel counts must come from the live admin-managed plan catalogue, not hard-coded marketing copy. The historical ₹549 / 30 Mbps / 1.5 TB / 400+ channel offer must be verified as currently active before being advertised.
- The original award photograph is the source of truth. The owner has allowed the generated awards-wall mockup as a temporary testing-only image; it must be clearly treated as a temporary mockup and must never replace or be presented as the authentic certificates. Do not use AI-generated certificate details as evidence of awards.

## Integration gaps that remain before the customer-facing release

The current branch contains Management Nexus and its Render API, but code search and branch inspection did not find the customer-facing Customer Nexus frontend source. The existing Management Nexus Customers page contained an AppDeploy SSO deep link; that link has been removed from the new admin navigation path. Do not call the customer portal integrated until its actual frontend is brought into this repository or a reviewed source location is identified.

The new Portal Control workspace expects Firestore documents in `portal_booking_requests`. The customer-facing booking submission and secure tracking endpoints still need to be implemented against the chosen OTP provider. Do not expose customer requests or invoices through unauthenticated collection reads.

Required owner configuration before live OTP / WhatsApp:
- Choose the OTP provider and configure its server-side credentials and sender/template approval.
- Configure official WhatsApp Business Platform account credentials, phone-number ID, approved templates and webhook verification.
- Confirm the invoice tax calculation and invoice numbering policy for portal bookings, including whether the GST invoice should use the existing invoice maker's line-item/tax model.
- Confirm whether a booking request should automatically create a CRM customer record or remain a prospect until admin approval. Avoid creating duplicate customer records.

The payment confirmation API added in this branch creates payment, invoice, customer notification and audit records in one Firestore transaction using deterministic request-based IDs. This must be validated against staging Firestore and the customer-facing invoice view before release. The API does not itself deliver WhatsApp messages or produce a customer-downloadable PDF; those are separate integration steps.


## Recovered earlier booking and policy requirements

Earlier portal requirements specified these booking fields: full name, phone OTP verification, state, city, PIN code, full address, and an optional requirements/message field. Keep these fields in the customer booking flow. The current owner instruction supersedes the earlier payment design: **do not show online payment or checkout**. A customer submits a request; the admin contacts the customer and handles payment directly.

The owner previously supplied exact wording for four policy sections on 2026-11-10:
- Privacy Policy
- Refund & Cancellation
- Terms of Use
- Data Security

The fact that the exact copy was supplied is confirmed in prior conversation context, but the verbatim paragraphs are not present in this repository. Recover the original wording before embedding it; do not substitute generic or AI-written policy text and label it as owner-approved.

The owner previously specified business WhatsApp number `9879669892`. Use it only through an official, configured WhatsApp Business integration with approved templates and consent. Earlier UPI/payment ideas are superseded by the current instruction that the customer portal must not offer online payment.


## Additional design and admin-workflow updates (2026-12-05)

- Management Nexus language selector now suppresses the native tap/focus rectangle around the selected locale while retaining a keyboard-visible focus ring.
- Added Hindi and Gujarati translations for Customer Portal Control, booking workload summaries, appointment scheduling and mandatory router/modem photo instructions.
- Complaint submission now requires a router/modem photograph for both admin- and staff-created complaints. The form explains that the photo should clearly show the device and, where possible, its front lights and connections. Video remains optional.
- Admin booking cards now include at-a-glance counts for new requests, scheduled visits and unpaid requests.
- Admins can schedule or clear an installation/visit date and time. The Render API stores the appointment, writes an audit event and creates an in-app customer notification when the appointment changes.
- The user-uploaded Discover promo video is available in the conversation as `Discover-KB-Promo-v2.mp4` (29.6 MB). The static offer artwork and original award photograph are also available. These assets have not yet been copied into the missing Customer Nexus frontend because that frontend source is not in this repository. Do not silently substitute the AI-generated award-wall image for the original certificate photo.
- A previous validation run exposed a TypeScript inference issue in the portal request list and a workflow setup issue caused by the absence of a root lockfile. Both were corrected; the current revision must pass a fresh CI run before this work is called validated.

## Still required for the full requested customer experience

- Bring the real Customer Nexus React/Vite source into this repository or identify its exact source repository/branch before applying the public-facing visual redesign, 3D router/product presentation, language-complete customer UI, Discover video, original award photo, partner logos and static advertisements.
- Add and test customer-visible appointment timeline/tracker updates using the portal's authenticated customer identity.
- Implement new-connection request submission and appointment notification on the customer-facing portal; the current work covers the admin-side request record and admin scheduling endpoint only.
- Run a complete language audit: all visible text, dynamic messages, validation errors, form labels, accessibility labels, notifications, empty states and date/number formatting must be translated in English, Hindi and Gujarati. The existing Management Nexus translation dictionaries are currently partial.


## Admin efficiency and appointment safety follow-up (2026-12-05)

- Added admin request filters for items needing follow-up (open contact/review states older than 24 hours) and upcoming appointments.
- Added CSV export of the currently visible/filtered booking requests, including customer contact details, address, plan snapshot, amount, request status, payment state, appointment, invoice reference and submission date. The export runs locally in the signed-in admin workspace and does not add a new public endpoint.
- Added defensive date formatting so malformed dates display as an em dash instead of "Invalid Date".
- Appointment API now rejects past dates server-side; clearing an appointment remains supported. The client-side minimum date is a usability aid, not the security boundary.
- Added Hindi and Gujarati translations for the new admin filters and export action.

## Work sequence carried forward

1. Complete Customer Nexus public frontend source identification/integration without using AppDeploy or changing production.
2. Build the customer-facing booking request flow with OTP, full address fields, no checkout/payment option, request reference and authenticated request tracker.
3. Connect request submission and tracking securely to the existing Firebase/Render backend; prevent customer writes to status/payment/admin-only data.
4. Complete admin appointment lifecycle, follow-up queue, request filters, CSV export, plan CRUD, admin audit, payment confirmation and exactly-once invoice generation.
5. Finish customer-facing invoice view/download and in-app notification after admin confirms payment.
6. Apply the complete premium public visual redesign with the owner's original media, real partner marks, static ad creatives, responsive 3D-inspired visuals and no duplicate sections.
7. Finish English/Hindi/Gujarati translations, accessibility, light/dark contrast, auth CTA state, and touch/focus fixes.
8. Recover the owner's exact previously supplied Privacy, Refund & Cancellation, Terms of Use and Data Security wording before publication.
9. Integrate official WhatsApp Business notifications only after approved templates, credentials, webhook verification and customer opt-in are configured; no unofficial automation.
10. Run the full security, data-integrity, mobile, browser, accessibility and staging acceptance gates before owner approval. Do not claim complete or bug-free solely from CI success.


## New owner requirement: K&B AI for both customer and admin (2026-12-05)

Build a branded K&B AI assistant as a shared capability for Customer Nexus and Management Nexus. This means our own K&B assistant experience, system instructions, knowledge base, access controls, and workflows—not a claim that we are training a foundation model from scratch.

### Customer AI
- Explain available K&B plans using only the current published plan catalogue; compare speed, data, price and connection type.
- Guide new-connection requests, explain required details and router/modem complaint-photo requirements, and explain request-tracker states.
- Answer service FAQs and approved policy questions using owner-approved content only.
- English, Hindi and Gujarati; clear handoff to the office when uncertain.
- No payment collection, invented coverage/availability, installation-date promises, or access to another customer's records, invoices or request status.
- Use OTP-authenticated customer identity for future account-specific answers; unauthenticated AI remains general-information only.

### Admin AI
- Admin-only assistant inside Management Nexus and Customer Portal Control.
- Summarise request workload, overdue follow-ups and upcoming appointments; explain statuses and suggest next steps.
- Help draft customer replies and explain plans/policies from approved K&B sources.
- Read-only by default. Changes, appointments, payment confirmation, invoices, plan edits and customer messaging require explicit admin action and existing audited API permission checks.
- Never expose passwords, OTPs, session tokens, payment credentials or unnecessary personal data to the model.

### Architecture, privacy and rollout
- Shared server-side K&B AI gateway; provider keys only in Render secrets, never in either frontend.
- Configurable model/provider, request limits, timeout, per-IP/user rate limits, output validation and logs that do not store chat contents by default.
- Separate customer/admin instructions and server-side role enforcement.
- Ground answers in active plans and owner-approved FAQs/policies; say when information is unavailable.
- K&B owns the assistant layer, prompts, retrieval corpus, tools, UI and governance; this is not a claim of training a foundation model from scratch.
- Evaluate accuracy, privacy leakage, prompt injection, multilingual quality, latency and cost before release.
- Customer UI integration is blocked until its actual source repository/branch is identified; do not use AppDeploy.
- Add enable/disable, usage/cost visibility and admin-managed knowledge sources.
- Obtain owner approval for provider, data processing terms and any external inference involving customer data.

### Delivery order
1. Identify Customer Nexus source and inspect the existing plan-advisor implementation.
2. Build server-side K&B AI gateway with general customer and authenticated admin modes.
3. Add admin assistant UI to Management Nexus.
4. Add customer assistant UI after Customer Nexus source recovery.
5. Add grounded retrieval, three-language responses, approved policies and safe handoff.
6. Complete security/privacy and quality evaluations; staging only until owner sign-off.


## Source audit findings (2026-12-05)

- Confirmed the actual Render staging customer portal source: `seemarajput13011988-coder/K-B-Management-App-By-Ai-s/customer-portal` on branch `full-render-migration-2026-11-24`. Render builds this folder with `npm install`, `npm run typecheck`, and `npm run build`. The separate `NEW-Web-Page-K-B` repository is an older standalone site and is not the configured Render staging target; do not use it for current portal work.
- The configured customer portal already submits new connection requests to `POST /api/portal/connection-requests`, which writes to the shared Firestore `portal_connection_requests` collection with a phone-based duplicate lock. The customer request form does not yet perform live OTP verification; it clearly tells customers the office will verify their number before activation.
- The Management Nexus admin workspace branch previously used a separate `portal_booking_requests` collection. The Render API branch has now been extended to map the admin workspace endpoints to the canonical `portal_connection_requests` collection, including admin status/appointment updates, audit entries, notifications, and idempotent payment-confirmation invoice creation.
- K&B AI is integrated in the customer and admin frontends against `/api/ai/assist`; the Render API branch now contains the shared gateway with separate customer/admin prompts and server-side admin authentication. Live answers still require the private Render `OPENAI_API_KEY`; do not expose it in frontend code.
- Customer portal UI work on the configured Render branch removes checkout choices and fake invoices, centralises the account-verification entry, corrects the booking-policy disclaimer, and removes the duplicate language-selection focus box while preserving a keyboard focus indicator.
- Management Nexus branch validation passed after fixing the duplicate Hindi/Gujarati dictionary keys and malformed CSV line-ending literal. Backend typecheck and three repeated unit-test passes passed; frontend TypeScript check and production build passed.
- The isolated design-test OTA workflow completed successfully and published to the design-test release only; it did not mark the production release latest.
- PR #63 remains open and reports non-mergeable; keep production unchanged until its base conflict is understood and the owner approves the merge.

## Immediate integration gates
1. Implement a public customer-request creation endpoint with server-side validation, anti-abuse controls, verified email/Turnstile contract, idempotency and safe plan snapshots; preserve admin-only read/mutation routes.
2. Add a server-to-server bridge from the standalone site's existing OTP/Turnstile service into the shared Management Nexus API. Never embed bridge secrets in browser JavaScript.
3. Verify request creation end-to-end in staging and confirm requests appear in Customer Portal Control with correct status history.
4. Configure the AI provider secret in Render and smoke-test customer and admin modes without exposing personal data.
5. Add a repeatable CI syntax/build check for the standalone customer site before changing its design or booking flow.


## Current verified checkpoint (2026-12-05)

- Render customer staging URL: `https://kb-customer-nexus-migration-staging.onrender.com`. The configured static site is live from `customer-portal/` on `full-render-migration-2026-11-24`, latest verified live commit `427baf714cde51beca59cc669cfe78806c798469`.
- Customer portal CI run #4 passed: root dependency audit, customer dependency audit, TypeScript, and Vite production build. The transitive `tar` high-severity advisory was fixed with a root npm override to `^8.0.2`; both root and customer-portal installs reported zero vulnerabilities in the successful Render build.
- Render backend branch `render-backend-migration` now contains the shared K&B AI gateway and admin customer-request routes mapped to `portal_connection_requests`. Its dedicated backend validation workflow passed type-check, three test passes, and route-contract checks.
- The Render API service is configured with automatic deploy disabled and still runs an earlier deployed commit. Do not claim the new API routes are live until a deliberate deployment is approved and Render confirms it.
- The backend service's direct environment-variable list contains Firebase service-account configuration but no `OPENAI_API_KEY`; the customer static site has no Firebase client configuration variables. Linked Render environment groups are not included in direct key listings. Live AI inference and real customer OTP therefore remain configuration-gated.
- The current customer login remains explicitly demo-only: no real SMS/WhatsApp OTP is sent and no customer account is created. Do not represent the demo flow as authenticated or expose invoice/request details without verified customer identity.
- Payment checkout and fabricated demo invoices have been removed from the customer portal. The admin payment-confirmation API creates the invoice and notification idempotently, but secure customer invoice retrieval/download and notification inbox still need OTP-backed account access.
- Original media files have been recovered from the user's conversation attachments: `3-C3A4_uZ9.zip`, the untouched original award-wall photo `IMG_20230519_174041_942.webp`, and `Discover-KB-Promo-v2.mp4` (48 seconds, 1920×1080). The ZIP contains the supplied BSNL/One Broadband/RailTel/Tikona marks and connection/partner photos. Do not use generated award-wall images or redraw certificate text. These original binaries still need to be placed in the configured repository's public assets before the final media sections can be called complete.
- The legacy `NEW-Web-Page-K-B` repository was not the configured Render staging source; its temporary AI edit was reverted. Continue only in the configured repository branches listed above.

## Remaining release gates — do not mark complete until verified

1. Configure an approved SMS OTP provider or Firebase Phone Auth for the customer portal, including authorized domains, anti-abuse verification and server-side ID-token validation.
2. Add customer-authenticated request tracking and notification retrieval; do not expose records by request ID or phone number alone.
3. Add customer-authenticated invoice list/detail/PDF download, only after an admin-confirmed payment; verify invoice generation is idempotent.
4. Add the owner-approved AI provider secret in Render, confirm model/provider and data-processing approval, then smoke-test customer and admin modes.
5. Deploy the backend changes only after owner approval; the current API service is not an isolated staging API.
6. Integrate the original award photo, supplied partner logos/photos and Discover promo video into `customer-portal/public`; keep award pixels/certificate wording unchanged.
7. Implement official WhatsApp Business API notifications with approved templates, opt-in and webhook verification; do not use unofficial browser automation.
8. Recover and verify any additional owner-supplied policy wording before publication; retain the current policy text only as the source already present in the repository.
9. Complete end-to-end browser/mobile testing for booking creation, admin visibility, appointment/status notifications, payment confirmation, invoice delivery, OTP, request tracking, all languages, both themes and keyboard/touch focus.
10. Resolve PR #63's non-mergeable base conflict and obtain owner approval before production merge.


## Netlify Design Lab source-of-truth correction — 2026-12-05

- The user's intended site is `https://kb-nexus-design-test-rl0d.netlify.app`, Netlify project `kb-nexus-design-test-rl0d` (site ID `4bf34b65-0d9a-4885-a6ad-7288aeafb495`).
- Netlify confirms its published deploy is from GitHub branch `nexus-design-test`, commit `30ac045048fe25432ea920af5482f9f5da001929`. Use this branch for the Design Lab work. Do not use the similarly named `nexus-design-lab-ci-check`, `nexus-bright-premium-redesign`, or the unrelated AppDeploy/Render static portal URL.
- The actual customer-facing Design Lab entry point is `src/main.tsx` -> `src/CustomerNexusDesignLab.tsx`, with styling in `src/customer-nexus-lab.css`, `src/discover-film.css`, `src/design-lab.css`, and `src/nexus-2026.css`. Do not confuse it with the management app's `src/App.tsx`.
- The current `CustomerNexusDesignLab.tsx` is explicitly a local prototype: no API or fetch calls; OTP is hard-coded to `246810`; booking requests are held in React state only; complaint submission only shows a preview toast; account and invoice sections are preview placeholders. Do not describe these as live Firebase/Render features.
- Root `netlify.toml` currently sets `VITE_DEMO_MODE=true` and `VITE_API_BASE_URL=https://design-test-api.invalid`. This is intentionally a Design Lab demo configuration and must not be silently flipped to production API until customer OTP, public request creation, identity-bound tracking/invoice access, and the matching backend contracts are implemented and tested.
- The Render API service `kandb-management-nexus-api-zv7f` is on branch `render-backend-migration`, with automatic deploy disabled; its last live deploy is commit `22d6925f4b9310b7ddd12faab0de6f922e7fcd49`. API deploys must be reviewed separately; editing the Netlify branch does not deploy backend code.
- Added `.github/workflows/customer-nexus-design-lab-validation.yml` on `nexus-design-test` to run TypeScript validation and a production Vite build for changes to the actual Netlify site source.

### Next implementation gates for this exact site

1. Replace the hard-coded OTP preview with a real provider-backed customer verification flow; do not allow demo OTPs in a live customer experience.
2. Implement public, abuse-protected booking-request creation in the Render API, storing into the same Firestore collection consumed by the admin Customer Portal Control workspace.
3. Add customer-bound request tracking and notifications; never expose another customer's request by an unguessable-looking ID alone.
4. Add authenticated invoice list/PDF retrieval, and only show an invoice after an admin confirms payment.
5. Implement complaint submission with required router/modem photo upload and server-side validation.
6. Load active plans from the admin-managed catalogue rather than the hard-coded local array.
7. Keep no online checkout; booking requests are followed up by K&B staff directly.
8. Complete visual and responsive checks for language selection, light/dark/mixed themes, focus/tap states, mobile nav, Discover video, and supplied media.
9. Do not claim the site is fully integrated until end-to-end requests are visible in the management app and invoice/notification flows are verified.
