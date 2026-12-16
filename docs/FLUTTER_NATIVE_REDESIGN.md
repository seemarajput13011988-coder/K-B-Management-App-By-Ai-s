# K&B Management Nexus — Native redesign

## Design reset (December 16, 2026)
This branch is a design-first rebuild of the K&B Management Nexus Android client. It uses a distinct visual direction rather than recolouring the former dashboard.

### Visual language
- Deep ink and indigo command surfaces with bright violet identity, blue and coral service accents, and a controlled lime highlight.
- Clear typography hierarchy, spacious editorial headings, a purposeful dashboard, compact operational metrics and one attention queue.
- Native Material 3 controls, responsive safe areas, five-destination navigation, searchable feature menu, bottom sheets and animated page transitions.
- Light and dark appearance modes.
- Admin and staff menu visibility is role-aware.

### Preview scope
- Sign-in-first local demo flow.
- Dashboard, quick access, operational attention queue and team pulse.
- Customer, staff, plans, payments, complaints, tasks, installations, attendance, invoices, expenses, subscriptions, visits, inventory, calendar, messages, announcements, notifications and audit sample screens.
- Search, status filters, record detail sheets, feature-search menu, sign-out and theme switch.
- Data Centre and Nexus AI interface concepts.

### Safety and data integrity
- This phase uses illustrative local data only. No Firebase initialization, Render requests, authentication, network reads or data writes are performed.
- The login form is explicitly a design preview and does not authenticate a real K&B account.
- Future live workflows must use the existing authenticated server API and role checks, not direct client-side Firestore access.
- Preserve customer, payment, staff, attendance, finance and audit history. Use stable record IDs and validate relationships before any future write.
- Financial/audit history must use controlled void, reversal or archive flows, not silent deletion.
- Location features must be transparent, consent-based and limited to active shifts. A missed check-in remains pending for review, not automatically Absent.

### Verification required
- Flutter analyzer and widget tests must pass.
- Debug APK build must pass before the first physical-device design review.
- Real Android visual/performance QA and feature/data acceptance testing remain outstanding.
- This branch must not be merged into production before explicit owner review.
