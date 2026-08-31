# Identity and device-trust contract

**Status:** Phase 1 contract

## Owner authentication

The web application uses Auth0 Universal Login on one dedicated product authentication domain.
The long-lived relying-party ID is the product's apex domain; changing it is a credential migration,
not a configuration cleanup. Production, preview, and local environments use separate Auth0
applications and callback/logout allowlists.

One database connection provides:

- passkeys as the primary sign-in method;
- email OTP as the required fallback; and
- a second independently stored passkey where the platform permits it.

Passwords, social login, SMS recovery, and embedded credential forms are disabled. The owner tests
email fallback and a second passkey before the fitness-workspace cutover. Losing all passkeys and
email access is accepted as an unrecoverable identity-provider boundary rather than bypassed with a
product backdoor.

The Core record binds exactly one Auth0 subject to the Athlete. Application authorization checks a
named product capability after authentication; modules do not interpret raw Auth0 claims.

## Caliper pairing

1. The authenticated Athlete opens **Settings → Devices → Pair Caliper**.
2. The backend creates a random, single-use pairing grant with a five-minute expiry and displays it
   as a QR deep link plus a short fallback code.
3. Caliper submits the grant with an installation-generated public key and device metadata over
   authenticated HTTPS.
4. The backend consumes the grant atomically, creates a device record, and returns a short-lived
   Vercel-KMS-signed access JWT plus a rotating 90-day refresh credential.
5. Caliper stores its private key and refresh credential in the iOS Keychain and begins sync.

Access tokens contain only device identity, audience, issuer, expiry, token ID, and the
`caliper:ingest` capability. They contain no health data. Every ingest verifies token signature,
audience, expiry, device status, and proof of possession using the installation key.

## Rotation and revocation

Refresh rotates the refresh credential atomically; replay revokes that device. Pairing again creates
a new device identity rather than restoring a revoked credential. The Athlete can name, inspect,
and revoke devices in Settings.

Revocation marks the device disabled and rejects every later access or refresh token by checking
the device row and token generation. It does not delete already imported observations; deletion is
a separate confirmed action. Caliper surfaces **re-pair required** and retains bounded pending
uploads until the Athlete re-pairs or deletes them.

## Environment and recovery verification

- Preview and local applications cannot redirect through or mint credentials in the production
  Auth0 tenant/application.
- Pairing grants are one-use, expire after five minutes, and are rate-limited per Athlete/IP.
- Device tokens cannot call owner-facing or non-ingest APIs.
- Release verification covers second-passkey sign-in, email OTP fallback, lost-device revocation,
  refresh replay, expired pairing grants, and a re-pair.

Auth0 and passkey behavior must be rechecked against first-party terms before implementation because
custom-domain and native-passkey contracts are volatile.
