# Mobile Application

Mobile-first Flutter client for the Laravel client API. The app uses Riverpod
for composition/state, Dio for HTTP, `go_router` for navigation, and platform
secure storage for OAuth tokens. It is a feature-oriented template; it is not
release-ready until the application identifiers, signing, backend CORS/origins,
privacy policy, and store metadata are replaced with product values.

## Requirements

- Flutter 3.50.1 (Dart 3.14)
- A compatible Laravel client API
- For mobile builds: a configured Android SDK and/or Xcode

## Setup

```powershell
Copy-Item .env.example .env
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter run
```

`.env` is local and ignored. `AppConfig` is generated at build time; obfuscation
discourages casual inspection but does not make an embedded value secret.

## Environments

`API_BASE_URL` must contain only an HTTP(S) **origin**, for example:

```dotenv
API_BASE_URL=http://127.0.0.1:8080
```

Do not include `/api/v1`; versioned API paths are centralized in
`lib/core/config/api_endpoints.dart`. Release mode rejects non-HTTPS origins at
startup. Debug HTTP is supported only for local development.

Typical development origins:

| Target | API origin |
| --- | --- |
| iOS simulator / Windows / Linux / macOS | `http://127.0.0.1:8080` |
| Android emulator | `http://10.0.2.2:8080` |
| Physical device | `http://<development-machine-LAN-IP>:8080` |

For each changed environment value, regenerate code:

```powershell
dart run build_runner build --delete-conflicting-outputs
```

Never put an OAuth client secret, private key, signing password, or other secret
in `.env`, `--dart-define`, or client source. The Laravel BFF owns confidential
OAuth credentials.

## Architecture

Features are under `lib/features/<feature>`:

- `domain`: entities, repository interfaces, and use cases
- `data`: API data sources, models, and repository implementations
- `presentation`: Riverpod providers/controllers, screens, and widgets

Shared infrastructure is under `lib/core`:

- `config`: build-time configuration and endpoint contract
- `data`: Dio, token persistence, and refresh interceptor
- `errors`: privacy-safe API error mapping
- `routing`: authorization-aware route composition
- `presentation`: responsive and shared UI components

Riverpod provider overrides and the `TokenStorage` interface allow data/network
behavior to be replaced in tests. Keep widgets independent of concrete Dio and
secure-storage implementations.

## Authentication and networking

- Access and refresh tokens are stored with `flutter_secure_storage`, not
  `SharedPreferences`.
- Tokens are kept out of domain state, URLs, and normal application logging.
- Protected requests receive a bearer token immediately before transport.
- Login, signup, refresh, client-info, and 2FA verification endpoints do not
  receive an access token.
- A `401` starts at most one in-progress refresh and retries the original
  request once. Late `401` responses can use an already-rotated token instead
  of refreshing twice.
- Invalid, `401`, or `403` refresh results clear credentials. Transient refresh
  failures preserve credentials and leave the original request failed.
- Refresh responses must contain both a new access token and a rotated refresh
  token.
- Dio has connect, send, and receive timeouts. The server remains responsible
  for token expiry, replay detection, and revocation.
- Error messages deliberately hide exception internals and server details for
  5xx responses.

The backend must still validate CORS, TLS, token audiences/expiry, rate limits,
and authorization on every protected endpoint. Client route visibility and
permission checks improve UX; they are not a security boundary.

## Accessibility and responsive UI

Interactive icons have tooltips, form fields use autofill semantics, 2FA entry
supports one-time-code autofill, and layouts reflow for compact or wide
screens. Keep tap targets and semantic labels valid when adding templates, and
test with large text, keyboard navigation, screen readers, and narrow viewports.

## Testing and quality

```powershell
dart format --output=none --set-exit-if-changed lib test bin tool
flutter analyze
flutter test
flutter test --coverage
```

Focused networking/auth tests cover configuration policy, timeout-safe error
mapping, public endpoints, token rotation, retry limits, and invalid refresh
responses. Add repository/widget tests when changing a feature; do not couple
tests to real secure storage or a live API.

`.github/workflows/ci.yml` runs formatting, analysis, tests with coverage, and a
debug Android build from a clean checkout. Dependabot checks Pub and GitHub
Actions dependencies weekly.

## Release

Before a store build:

1. Replace the placeholder Android application ID, iOS bundle ID, app name,
   icons, package name, and privacy/support URLs.
2. Set an HTTPS production origin and regenerate `app_config.g.dart`.
3. Configure production signing outside source control. Put Android release
   values in `android/key.properties` (store file, passwords, and key alias);
   the template no longer signs release artifacts with debug keys.
4. Validate release build behavior on representative physical devices.
5. Confirm backend CORS, certificate chain, crash/telemetry policy, data
   retention, and privacy declarations.
6. Build and review the signed artifacts:

```powershell
flutter build appbundle --release --obfuscate --split-debug-info=build/symbols
flutter build ipa --release --obfuscate --split-debug-info=build/symbols
```

Upload mapping/symbol files to the chosen crash service, then archive them
securely. Never commit keystores, signing passwords, iOS provisioning material,
or symbolized privacy-sensitive data.

Android release networking blocks cleartext traffic and disables app backup.
Debug manifests override cleartext permission only for local development.

## Troubleshooting

- **`part of` or generated config is missing:** copy `.env.example` to `.env`,
  then run the `build_runner` command above.
- **Release startup fails with an HTTPS error:** use an HTTPS origin and verify
  that the value has no API path, query, fragment, or embedded credentials.
- **Android emulator cannot reach localhost:** use `10.0.2.2`; `127.0.0.1`
  refers to the emulator itself.
- **401 after update:** stale or malformed local credentials may have been
  cleared; sign in again and inspect backend refresh/replay logs without
  recording token values.
- **Desktop/mobile secure storage fails during tests:** override
  `tokenStorageProvider` with an in-memory `TokenStorage`; do not disable secure
  storage in production code.
- **Certificate or timeout failure:** verify the production certificate chain,
  DNS, proxy, VPN, and reachability. Do not solve certificate failures by
  accepting bad certificates.
