# Users — a signed Flutter REST client

A multi-screen users client demonstrating typed JSON, Provider state, secure login, persistent settings, an offline file cache, camera permissions and a signed Android release.

| Offline cache | Permission recovery |
|---|---|
| ![Offline list](screenshot_offline_banner.png) | ![Permission dialog](screenshot_permission_dialog.png) |

## Run it

    flutter pub get
    flutter run
    flutter run --dart-define=USE_FAKES=true
    flutter run --dart-define-from-file=env/local.json
    flutter build apk --release --dart-define-from-file=env/prod.json

## Architecture

- features/users owns its model, interface, HTTP/fake repositories, state and screens.
- core/api owns http.Client, the 10-second timeout and sealed ApiException mapping.
- Models receive dependencies through constructors; main.dart is the composition root.
- Settings use shared_preferences, the token uses secure storage, and cached JSON uses Documents.
- Unit and widget tests run offline; tool/check_layers.sh guards dependency direction.

## Release build

    flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
    flutter build appbundle --release --dart-define-from-file=env/prod.json

## Fourteen-box pre-release checklist

- [x] Identity — kz.sagynayev.users
- [x] Version — 1.0.1+2 from pubspec
- [x] Upload signing — non-debug certificate, key outside repository
- [x] Secrets ignored — .gitignore and clean history check
- [x] Production environment — env/prod.json
- [x] Offline demo — USE_FAKES=true
- [x] App name — Users
- [x] Adaptive launcher icon — generated platform assets
- [x] Android 12 splash — flutter_native_splash
- [x] Release INTERNET permission — main manifest
- [x] Quality gates — format, analyze, tests and layer script
- [x] Obfuscated split APK — arm64 artifact with symbols
- [ ] Physical phone/mobile data — requires a connected Android phone
- [ ] External keystore backup — copy the two local key files to encrypted external storage

## Verification

- dart format . — no changes
- flutter analyze — 0 issues
- flutter test — 11 tests pass
- tool/check_layers.sh — no output
- apksigner — valid v2 signature from the non-debug Alimzhan Sagynayev certificate

The generated release files and exact certificate output are documented in NOTES.md.
