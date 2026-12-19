# K&B Management Nexus — Precision Luxury Native Redesign

## Design direction (December 19, 2026)

This isolated branch introduces a new visual architecture for the native Flutter client. It is not a recolour of the former violet dashboard.

### Visual identity
- Precision-luxury / signal-architecture direction: warm porcelain canvas, graphite command surfaces, electric cobalt, aqua, citrus-lime and vivid coral.
- Editorial typography and deliberate spacing; structured information hierarchy instead of repeated rounded card grids.
- Graphite network command panel with custom signal-line artwork and horizontal service-health meter rather than a circular progress gauge.
- Flat operational rows, fine separators, clear status markers and compact metric strips.
- Custom geometric K&B mark, native Material 3 controls, responsive safe areas, animated navigation transitions and restrained interaction motion.
- Coordinated light and dark appearances; no purple/violet visual identity.
- Role-aware five-destination navigation with a grouped, searchable feature directory.

### Native preview scope
- lib/main.dart launches NexusPrecisionApp.
- Sign-in-first local preview with administrator and staff entry modes.
- New command-style dashboard, priority queue, collection visualization, team pulse and Nexus Intelligence entry panel.
- Existing module screens remain reachable through NexusModulePage: customers, staff, plans, payments, complaints, tasks, installations, attendance, invoices, expenses, subscriptions, visits, inventory, calendar, messages, announcements, notifications, audit and customer-portal controls.
- Search, status filters, record details, feature directory, appearance toggle, sign-out and animated transitions.
- Existing module presentation is aligned to the precision palette with a graphite module summary and editorial record rows.

### Data safety and scope
- This phase is a visual preview only and uses illustrative local sample data. It does not initialize Firebase, call Render, authenticate real accounts, fetch live records or write business data.
- Preview figures and record examples must not be interpreted as K&B production figures.
- No production branch, production deployment, Firebase configuration, Render service or customer data is modified by this design phase.
- The existing authenticated server API, server-side role checks and data model remain the required integration path for future functional parity.
- Preserve customer, payment, staff, attendance, finance and audit history. Financial history must use controlled void/reversal/archive flows rather than silent deletion.
- Location sharing must remain transparent, consent-based and limited to active shifts. A missed check-in stays pending review; it must not automatically mark staff Absent.

### Verification before rollout
- Flutter analyzer and widget tests must pass.
- Build a debug APK on this branch before physical-device review.
- Check layout at the target phone size, text wrapping, safe areas, scrolling, dark mode, transitions and tap targets.
- Test every module entry and role visibility. Real API integration and feature/data acceptance remain separate work.
- Do not merge into production until the owner approves the visual direction and functional parity is verified.
