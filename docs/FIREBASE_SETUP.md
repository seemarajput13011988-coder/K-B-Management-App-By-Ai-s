# Firebase data platform and K&B sign-in setup

Target Firebase project: `kandb-net-sevice`.

## Architecture

- **Management sign-in:** K&B username/password credentials (admin and staff IDs) verified by Cloud Functions.
- **Customer sign-in:** Firebase Phone Authentication (SMS OTP + reCAPTCHA) for the separate Customer Nexus portal only.
- **Sessions:** random, opaque 256-bit tokens; only SHA-256 token hashes and expiry metadata are stored in Firestore.
- **Data:** Cloud Firestore stores users, password salt/hash, sessions, customers, payments, attendance, tasks, inventory, finance, messages and other app records.
- **Backend:** Firebase Cloud Functions uses Firebase Admin SDK to access Firestore and enforces role and staff-record permissions on the server.
- **Firebase Authentication:** used only for Customer Nexus phone verification. It does not replace or alter K&B admin/staff username-password login. Customer ID tokens are verified server-side by Firebase Admin before private customer request, complaint, invoice and notification access.
- **Firestore rules:** direct client reads/writes are denied. App data access goes through Cloud Functions.

## 1. Firebase Console

1. Confirm the project ID is exactly `kandb-net-sevice`.
2. Confirm Cloud Firestore exists before creating or changing a database. Preserve existing collections.
3. Keep the existing K&B admin/staff authentication unchanged. For Customer Nexus only, enable the **Phone** sign-in provider under Authentication → Sign-in method.
4. Add `kb-customer-nexus-migration-staging.onrender.com` to Authentication → Settings → Authorized domains. Add the approved production customer-portal domain there before cutover.
5. In the Phone provider's SMS region policy, allow India (+91). Review Firebase SMS quota, abuse controls and billing requirements before sending real SMS. Use Firebase test phone numbers for controlled testing where available.
6. The customer portal renders Firebase's reCAPTCHA verifier before sending SMS. Do not remove this anti-abuse step or bypass it.
4. Never commit service-account private keys, Admin SDK credentials, passwords, or recovery/setup secrets.

## 2. Initial administrator

The initial owner account uses the K&B login ID `Brajraj`. Initialize it once through the protected `POST /api/auth/bootstrap-admin` endpoint after configuring the Functions secret `ADMIN_BOOTSTRAP_SECRET`. The endpoint stores a salted scrypt password hash in Firestore under the primary admin profile and refuses to initialize if an admin already exists.

Configure `ADMIN_RECOVERY_CODE` separately for the protected owner password-recovery endpoint. Never put either secret in the browser app or commit them to Git.

## 3. Customer phone authentication

- The customer portal initializes the existing Firebase web app using public web-app configuration; the web API key is not a service-account secret.
- SMS codes are sent with Firebase `signInWithPhoneNumber` after reCAPTCHA. The portal persists the Firebase customer session in browser-local persistence and exposes a sign-out action.
- On the backend, Firebase Admin `verifyIdToken` checks the customer ID token and the verified `phone_number` claim must match the phone number on the request. Private request tracking, complaint tracking/submission, plan changes, invoice lookup and notification lookup reject requests without that verified identity.
- Customer data remains server-mediated. Do not loosen Firestore rules or let the customer portal write directly to management collections.
- Firebase Console provider/domain/India SMS-region settings are owner-controlled prerequisites; a successful web build does not prove that SMS is enabled. Test a controlled Firebase test number and then perform one real SMS test after the owner approves.

## 4. Staff accounts and existing credentials

- Staff sign in with their existing K&B staff ID and password.
- Passwords are verified server-side using scrypt; plaintext passwords are never stored.
- New staff passwords are salted and hashed before being written to Firestore.
- Old AppDeploy scrypt hashes can be retained only if the complete user record (including its original salt and password hash) is exported securely and imported into the matching Firestore user document. Do not assume records were imported merely because profile data exists.
- Any profile without a valid `salt` and `passwordHash` must receive an administrator-managed password reset before the account can sign in.
- Do not put password hashes or user exports in GitHub issues, PR comments, or chat.

## 5. Backend configuration and deployment

- `VITE_FIREBASE_FUNCTIONS_URL`: HTTPS URL of the deployed K&B API Cloud Function.
- GitHub repository secret `FIREBASE_SERVICE_ACCOUNT_KANDB_NET_SEVICE`: service-account JSON with minimum Firebase deployment permissions. Keep it in GitHub Actions repository secrets only.
- `ADMIN_BOOTSTRAP_SECRET` and `ADMIN_RECOVERY_CODE`: Firebase Functions secrets set through a trusted owner-controlled Firebase CLI session.
- Cloud Functions region: `asia-south1`.
- Firestore rules deny direct browser reads/writes; do not loosen these rules to fix API errors.

## 6. Safe migration and backup

1. Export and back up AppDeploy users and all business collections.
2. Preserve the original AppDeploy system and data during staged migration.
3. Import user IDs, roles, active states, display names and the original scrypt salt/hash only through an owner-controlled secure migration process.
4. Reconcile document IDs and all staff references (assignments, attendance, visits, tasks, payments and audit entries) before cutover.
5. Verify admin/staff login, session expiry/revocation, role checks and staff-only data access against sample data.
6. Keep a recoverable backup until the owner approves cutover.

No six-month automatic deletion is permitted. The dashboard only flags old records for admin review; deletion requires an explicit admin confirmation for each record. Customer, payment, invoice, accounting and other business records must never be automatically removed.

## 7. Android APK

Build the APK through the repository's Android GitHub Actions workflow. Management Nexus Android admin/staff sign-in remains on the existing K&B session system. Customer Nexus browser OTP uses Firebase Phone Authentication as described above. Keep Android signing credentials and any service-account files out of source control.
