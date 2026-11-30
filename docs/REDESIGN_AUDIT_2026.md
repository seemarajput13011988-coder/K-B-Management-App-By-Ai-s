# K&B Management Nexus — 2026 Interface Redesign & Code Audit

Branch: `nexus-design-test`
Repository: `seemarajput13011988-coder/K-B-Management-App-By-Ai-s`
Status: initial source inspection started; implementation and verification are pending.

## Non-negotiable scope

This is a full interface and interaction redesign, not a palette replacement. Rebuild the information architecture, screen composition, navigation, visual identity, component system, responsive behavior, interaction feedback, motion, and loading experience. Preserve the existing API contracts, Firestore data, authentication, role permissions, and working business features. Do not deploy to production, change the `main` branch, or modify production data from this design branch.

## Confirmed source baseline

- React 19, TypeScript, Vite 6, Capacitor 7 and Capgo Capacitor Updater.
- `src/App.tsx`: 174,139 characters, 2,623 lines; contains the main workspace, page routing/state, login, notifications, navigation and many modal/components.
- `src/index.css`: 123,877 characters, 2,517 lines; 65 `!important` declarations, 63 media-query blocks, 18 keyframe declarations and 9 transition declarations. Multiple high-level selectors (including `.sidebar`, `.main`, `.topbar`, `.content`, `.stats-grid`, `.panel`) are repeated.
- `src/design-lab.css`: 9,633 characters, 189 lines; repeats/overrides many existing structural selectors and uses 21 `!important` declarations. This is an override layer on top of the old layout, not a new component/IA architecture.
- `src/main.tsx`: 116 lines; OTA gate and React mounting. The update-required screen is assembled with imperative DOM and hardcoded inline styles.
- The current workspace still uses a left sidebar, grouped text navigation, top utility bar and the old page-content hierarchy.
- `index.html` contains an older inline loading placeholder with system-font styling.
- Current project documentation identifies Render API + Firestore as the active production data path. Legacy `functions/` and preserved `backend/` must not be mistaken for the active backend.

## Initial findings to investigate and resolve

1. **Architecture / navigation:** The Design Lab stylesheet changes the appearance of the old `.sidebar`, `.main`, `.topbar`, `.content` and card classes. Replace this dependency with a deliberate new navigation and screen architecture; do not just rename or recolor old classes.
2. **CSS cascade debt:** The main stylesheet contains repeated selectors and many responsive overrides. Build a tokenized, component-scoped system and remove obsolete rules only after checking every workspace that depends on them.
3. **Mobile behavior:** Existing code locks document scrolling while the mobile sidebar is open. Verify menu close paths, scroll restoration, safe-area insets, overlay stacking, keyboard behavior, and Android WebView behavior on small screens.
4. **Touch and placement:** Audit every fixed/sticky/absolute element, bottom action, modal, dropdown, toast, notification popover and floating control against viewport and safe-area constraints.
5. **Accessibility:** Audit icon-only controls, focus visibility, labels, semantic buttons, dialog roles, keyboard navigation, contrast, and reduced-motion behavior.
6. **Motion:** Existing keyframes/transitions are not evidence of a coherent motion system. Define timing/easing/distance tokens, page transitions, menu choreography, button feedback, loading/skeleton states, and reduced-motion fallbacks.
7. **OTA experience:** Rework the update-required/loading presentation without weakening the OTA safety gate or falsely acknowledging a bundle as healthy.
8. **Maintainability:** Break the monolithic workspace presentation into reusable layout, navigation, design-system and screen components while keeping business logic/API behavior stable.

## Audit checklist

### A. Visual system
- Brand mark/logo treatment and application identity
- Typography scale, weights, line heights and truncation
- Color roles and contrast in light/dark modes
- Surface hierarchy, backgrounds, textures, borders and shadows
- Radius, spacing, grid and icon consistency
- Empty, loading, error, success, disabled and selected states

### B. Navigation and information architecture
- Admin and staff navigation maps
- Mobile navigation and desktop navigation
- Grouping, labels, active state, badges and back behavior
- Deep navigation into records and return paths
- Search, quick actions, profile, settings and notifications

### C. Screen-by-screen placement
- Overview/dashboard
- Customers and customer details
- Plans and subscriptions
- Payments and payment history
- Complaints and complaint details
- Tasks / My Work
- Staff, admins and registration approvals
- Attendance, shifts, holidays and GPS
- Calendar, inventory and installations
- Invoices, finance, payroll and reports
- Notifications, account settings and login

For each screen: inspect hierarchy, density, alignment, responsive breakpoints, scrolling, action placement, form validation, empty/loading/error states and role-specific visibility.

### D. Source and behavior audit
- Review JSX/HTML semantics and component boundaries
- Review CSS selector ownership, specificity, cascade and media queries
- Review TypeScript state, effects, event handlers and cleanup
- Review network loading/error handling and stale-request protection
- Verify role gates and existing API request/response contracts
- Verify modal/menu focus, escape and outside-click behavior
- Verify no destructive data/API changes are introduced by UI work

### E. Verification gates
- TypeScript check and production Vite build
- Existing automated tests
- Responsive viewport checks (small Android, standard Android, tablet, desktop)
- Keyboard and reduced-motion checks
- Admin/staff demo flows and regression checks for every workspace
- OTA install/restart/rollback/readiness verification
- Real-device acceptance before any production release

## Change discipline

- Work only on `nexus-design-test`.
- Preserve production API, database, authentication and business rules.
- Do not delete or overwrite records.
- Do not remove features to make the redesign easier.
- Do not claim a bug is fixed without a reproducible check.
- Record each issue with file/line, severity, reproduction or reasoning, fix, and verification result.
- Deploy only to the isolated test target after the build and regression checks pass.
