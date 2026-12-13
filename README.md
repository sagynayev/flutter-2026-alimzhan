# Meal Week

Find recipes for ingredients you have at home, plan the week, and see what to buy.

| Recipes | Recipe detail | Weekly plan | Shopping |
|---|---|---|---|
| ![Recipe search](docs/screenshot_recipes.png) | ![Recipe and ingredients](docs/screenshot_recipe.png) | ![Planned meal](docs/screenshot_plan.png) | ![Ingredient checklist](docs/screenshot_shopping.png) |

[Watch the recorded walkthrough](docs/demo_web.mp4).

## Run on Android

    flutter devices
    flutter pub get
    flutter run -d <android-device-id> --dart-define=USE_FAKES=true

Sign in with `demo@example.com` and `Demo1234`. Use Chicken breast, Tomato or Rice to search the bundled recipes.

Enable USB debugging on the Android device, connect it and install the signed ARM64 build.

    adb install -r build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
    adb shell am start -n kz.sagynayev.meal_week/.MainActivity

## Live sources

    cd server
    cp -n db.example.json db.json
    npm ci
    npm start

Run the live build from the app root in a second terminal.

    flutter run -d <android-emulator-id> --dart-define-from-file=env/android-emulator.json

TheMealDB provides recipes. json-server provides `GET /plans`, `GET /plans/{id}`, `POST /plans`, `PUT /plans/{id}` and `DELETE /plans/{id}`. Use your team’s HTTPS mock host for real-device mobile data by setting `PLAN_BASE` to its base URL including a trailing slash and `USE_FAKES=false`.

## Architecture

1. `main.dart` selects live or fake repositories and wires them through Provider.
2. ChangeNotifiers expose state and actions. UI watches state and sends user actions to the models.
3. The repositories map protocol data into immutable recipe and plan models through one API client.
4. Tokens are stored securely. Settings use preferences. Mobile cache and photos use the app documents directory.
5. The shopping list groups uncooked recipes by ingredient for the displayed week; it keeps the measures from the recipes.

See [Team](TEAM.md), [Decisions](docs/decisions.md) and [Defence walkthrough](docs/DEFENCE.md).

## Verification

All 19 offline tests passed. The test command took 14.4 seconds. Flutter analyze reported no issues and the layer script completed without output. On the Android 15 emulator, the live build fetched recipes and details from TheMealDB, then created, edited and deleted a meal against the local API. The signed APK ran the same flow in airplane mode, updated shopping after marking a meal cooked, restored sign-in after restarting and displayed release information in About. [API verification](docs/api.md) and [package review](docs/packages.md) are recorded separately.

    dart format --output=none --set-exit-if-changed lib test
    flutter analyze
    flutter test --dart-define=USE_FAKES=true
    sh tool/check_layers.sh

## Android release checklist

- [x] Application ID set to `kz.sagynayev.meal_week`.
- [x] Version set to `1.1.0+2` in pubspec.
- [x] Generate the team's upload key and configure signing.
- [x] Git ignores `android/key.properties` and keystores.
- [ ] Configure the hosted production HTTPS collection URL.
- [x] Offline exam mode available via `USE_FAKES=true`.
- [x] Android application label set to Meal Week.
- [x] Android adaptive icon configured.
- [x] Android 12 splash configured.
- [x] Android release manifest declares internet access.
- [x] Local test, analyzer and layer checks are recorded above.
- [x] Build the obfuscated arm64 APK and save its matching symbols.
- [ ] Install the release APK on a physical Android phone and verify over mobile data.
- [ ] Back up the signing key outside the repository.

Use the team's upload key and fill in a local `android/key.properties` using `android/key.properties.example`. The bundled `env/prod.json` enables offline defence mode. Run the release build from the app root.

    sh tool/build_android_release.sh

The ARM64 APK is written to `build/app/outputs/flutter-apk/app-arm64-v8a-release.apk` and the versioned symbols to `build/symbols/1.1.0+2/`. Android SDK `apksigner` verified the release APK with APK Signature Scheme v2 and the Meal Week certificate.

Post the milestone and final APKs to two GitHub Releases after the team's PR reviews. Keep the matching Dart symbols with the corresponding release and add the real Android release About screenshot.
