# AI-Powered Government Scheme Fulfillment Engine - Flutter Frontend

Production-oriented Flutter citizen portal for authentication, citizen profile,
mock DigiLocker, land records, documents, scheme discovery, eligibility, and
configured application preparation.

## Backend Endpoints Used

- `GET /health`
- `GET /version`
- `GET /info`
- `POST /auth/register`
- `POST /auth/login`
- `POST /auth/refresh`
- `GET /auth/me`
- `PUT /auth/profile`
- `PUT /auth/change-password`
- `POST /auth/logout`
- `GET /citizen/dashboard`
- `GET /citizen/profile`
- `GET /citizen/profile/details`
- `PUT /citizen/profile`
- `GET /citizen/income`
- `GET /citizen/caste`
- `GET /citizen/land-records`
- `GET /citizen/documents`
- `GET /api/applications/schemes/{scheme_id}/form`
- `GET /api/applications/draft/{scheme_id}`
- `POST /api/applications/drafts`
- `PUT /api/applications/{application_id}`
- `GET /api/applications/my-applications`
- `POST /api/applications/{application_id}/validate`
- `POST /api/applications/{application_id}/generate-pdf`
- `GET /api/applications/{application_id}/download`
- `GET /digilocker/status`
- `POST /digilocker/sync`
- `GET /digilocker/documents`
- `GET /digilocker/documents/{document_id}`

## Tech Stack

- Flutter with Material 3
- Provider for state management
- Dio with JWT and refresh-token interceptors
- SharedPreferences for token/profile persistence
- Responsive layouts with light and dark themes

## Project Structure

- `lib/core/constants/` - API paths and backend URL selection
- `lib/core/network/` - Dio API service and exception mapping
- `lib/core/services/` - local storage service
- `lib/core/theme/` - Material 3 theme definitions
- `lib/core/widgets/` - buttons, fields, cards, loading/error/empty states
- `lib/models/` - auth, system, citizen, document, land, DigiLocker models
- `lib/repositories/` - backend-facing data access classes
- `lib/providers/` - Auth, App, Dashboard, Citizen, DigiLocker state
- `lib/screens/` - splash, auth, dashboard, profile, documents, DigiLocker, settings
- `lib/routes/` - named route table and protected route wrapper

## Configure Backend URL

By default, Android tries `http://10.80.26.147:8000`, then emulator/local fallbacks. Desktop and web use `http://localhost:8000`.

Override the backend URL at launch:

```bash
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000
```

For a physical Android device, either run:

```bash
adb reverse tcp:8000 tcp:8000
flutter run -d <device-id>
```

or pass your machine LAN URL:

```bash
flutter run --dart-define=API_BASE_URL=http://<host-lan-ip>:8000
```

## Run

```bash
flutter pub get
flutter run
```

## Included Flows

- Scheme details lead to dynamically rendered application-assist worksheets (text, textarea, date, number, and select fields). Profile-backed values are prefilled; required documents, application channel, official page, and the non-official worksheet disclaimer are shown. Automatic entitlements show that no application is needed, while unmatched schemes show an availability explanation instead of an invented form.
- Citizens can review prefilled data, resolve genuine conflicts, and save/resume incomplete drafts. Required-field and conflict blockers are explained before PDF generation. The app previews the reviewed values before requesting a paginated PDF, then previews, saves through the platform file picker, and shares it. The PDF is a preparation document and must be submitted through the official scheme channel.
- **My applications** is available from the schemes page and application screen. It lists drafts and generated PDFs; selecting an item resumes that application rather than creating a duplicate.

- Splash screen checks `GET /health`, then routes by token state.
- Login and registration store access and refresh tokens.
- Dio attaches `Authorization: Bearer <access_token>` automatically.
- A `401` response triggers `POST /auth/refresh` and retries the request.
- Dashboard displays profile completion, DigiLocker state, documents, land area, income, community, and farmer status.
- Profile, income, caste/community, land records, documents, DigiLocker status/sync, settings, logout, and password change are implemented.

## Verification

Run:

```bash
flutter analyze
flutter test
```
