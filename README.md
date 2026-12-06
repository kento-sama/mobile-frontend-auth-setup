# Mobile Application

Mobile-first Flutter client for the Laravel API in
`api`. It uses Riverpod 3, Dio, secure platform token storage,
and feature-oriented clean architecture.

The app never stores OAuth client credentials. It calls only the Laravel BFF,
where the confidential `OAUTH_CLIENT_ID` and `OAUTH_CLIENT_SECRET` remain on
the server.

## Features

- Signup, login, logout, and profile
- Automatic rotating refresh-token handling
- Email and authenticator 2FA with recovery-code display
- User status management
- Spatie role assignment and role/permission CRUD when authorized
- Responsive mobile navigation and tablet navigation rail

## Run

Requirements: Flutter 3.50+ and a running Laravel BFF on port 8080.

Copy the example environment file and adjust values for your environment:

```powershell
Copy-Item .env.example .env
dart run build_runner build --delete-conflicting-outputs
```

Keep `.env` out of source control. Generated values are defined in
`lib/src/core/config/app_config.g.dart`.

Android emulator:

```powershell
flutter pub get
flutter run
```

iOS simulator:

Set the `API_BASE_URL` in `.env` to `http://127.0.0.1:8080/api/v1`, then:

```powershell
dart run build_runner build --delete-conflicting-outputs
flutter run
```

Physical devices must use a network-reachable server URL. Production builds
must use HTTPS. Set
`API_BASE_URL=https://client-api.example.com/api/v1` in `.env`, then:

```powershell
dart run build_runner build --delete-conflicting-outputs
flutter build appbundle --release
flutter build ipa --release
```

## Architecture

Each feature has these layers:

- `domain`: entities and repository contracts
- `data`: Dio-backed repository implementations and mapping
- `presentation`: Riverpod providers/controllers and UI

Shared infrastructure is under `lib/src/core`.

## Security

- Access and refresh tokens use `flutter_secure_storage`:
  - `oauth.access_token`
  - `oauth.refresh_token`
- Tokens are never placed in URLs or logs.
- The Dio interceptor refreshes an expired access token as follows:
  1. A protected API request automatically receives the stored access token as
     a `Bearer` token.
  2. If the request returns `401 Unauthorized`, the interceptor reads the stored
     refresh token.
  3. It calls `POST /api/v1/oauth/token/refresh` with the refresh token.
  4. On success, it stores the returned access and refresh tokens and retries
     the original request once.
  5. Concurrent requests share one in-progress refresh operation.
- Refresh response errors are treated conservatively:
  - `401` or `403` responses clear the stored credentials.
  - Missing, malformed, or unexpected refresh results clear the stored
    credentials.
  - A retry marker prevents a refreshed request from entering a refresh loop.
- A successful refresh rotates the refresh token. The client must discard the
  previous refresh token and persist the returned replacement.
- The Laravel API, not this app, validates refresh-token expiry and reuse.
  Reusing a consumed refresh token can revoke the entire server-side token family.
- Release networking should use HTTPS and certificate validation.
- OAuth client secrets must never be added through `--dart-define`.

## Verification

```powershell
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
```
