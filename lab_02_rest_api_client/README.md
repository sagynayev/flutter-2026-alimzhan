# Lab 02 — People Hub REST API Client

**Student:** Alimzhan Sagynayev · Thursday 16:00–17:00

People Hub has two related data sets:

- Public catalogue: users from JSONPlaceholder (`GET /users`) with list/detail/create demonstration and cached offline fallback.
- Own collection: contacts with name, email, phone, company, city and notes; full list/create/update/delete through local JSON Server or deterministic fake.

## Start

Offline defence mode:

    flutter pub get
    flutter run --dart-define=USE_FAKES=true

Real REST mode:

    cd server
    npm install
    npm start
    cd ..
    flutter run --dart-define-from-file=env/local.json

Android Emulator reaches the computer as `10.0.2.2`; a physical phone must use the laptop's LAN IP. Login accepts a valid-looking email and a password of at least six characters, then stores only the demo token in secure storage.

## Screens

1. Login.
2. Public users list with loading/error/cache/empty behavior.
3. Public user detail.
4. New public user form.
5. Own contacts list.
6. Contact detail with confirmed delete.
7. Shared create/edit contact form.
8. Profile with camera/gallery permission handling.
9. Settings and About.

## Architecture

Feature-first folders keep UI, model and repositories together. `main.dart` is the composition root. UI depends on `UserRepository`/`ContactRepository` interfaces; production uses HTTP, tests and offline demos use fakes. `ApiClient` owns headers, ten-second timeout, cancellation, status mapping and debug-only request logging.

## Quality gates

    dart format .
    flutter analyze
    flutter test
    bash tool/check_layers.sh

The test suite covers parsing, repository error mapping, state transitions, CRUD and two list/widget flows. See `DEFENCE.md` for requirement mapping and oral questions.
