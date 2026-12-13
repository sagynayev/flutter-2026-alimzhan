# Meal Week

Find recipes for ingredients you have at home, plan the week, and see what to buy.

| Recipes | Recipe detail | Weekly plan | Shopping |
|---|---|---|---|
| ![Recipe search](docs/screenshot_recipes.png) | ![Recipe and ingredients](docs/screenshot_recipe.png) | ![Planned meal](docs/screenshot_plan.png) | ![Ingredient checklist](docs/screenshot_shopping.png) |

[Watch the browser demo](docs/demo_web.mp4).

## Offline demo

    flutter pub get
    flutter run --dart-define=USE_FAKES=true

For a browser demo on the same machine:

    flutter run -d web-server --web-port=8020 --dart-define=USE_FAKES=true

Open http://localhost:8020. Sign in with `demo@example.com` and `Demo1234`. Use Chicken breast, Tomato or Rice to search the bundled recipes. The camera is available on mobile and the web demo accepts an existing photo.

## Live sources

    cd server
    cp -n db.example.json db.json
    npm ci
    npm start

In another terminal at the app root:

    flutter run -d web-server --web-port=8021 --dart-define-from-file=env/local.json
    # Or, for an Android emulator:
    flutter run --dart-define-from-file=env/android-emulator.json

TheMealDB provides recipes. json-server provides `GET /plans`, `GET /plans/{id}`, `POST /plans`, `PUT /plans/{id}` and `DELETE /plans/{id}`. Use your team’s HTTPS mock host for real-device mobile data by setting `PLAN_BASE` to its base URL including a trailing slash and `USE_FAKES=false`.

## Architecture

1. `main.dart` selects live or fake repositories and wires them through Provider.
2. ChangeNotifiers expose state and actions. UI watches state and sends user actions to the models.
3. The repositories map protocol data into immutable recipe and plan models through one API client.
4. Tokens are stored securely. Settings use preferences. Mobile cache and photos use the app documents directory.
5. The shopping list groups uncooked recipes by ingredient for the displayed week; it keeps the measures from the recipes.

See [Team](TEAM.md), [Decisions](docs/decisions.md) and [Defence walkthrough](docs/DEFENCE.md).

## Verification

The local check passed 19 tests. Flutter analyze reported no issues. The layer script completed without output. Both web builds and the iOS Simulator build succeeded. A browser walkthrough exercised the fake and live flows. [API verification](docs/api.md) and [package review](docs/packages.md) are recorded separately.

    dart format --output=none --set-exit-if-changed lib test
    flutter analyze
    flutter test --dart-define=USE_FAKES=true
    sh tool/check_layers.sh

## Android release checklist

- [x] Application ID set to `kz.sagynayev.meal_week`.
- [x] Version set to `1.1.0+2` in pubspec.
- [ ] Generate the team's upload key and configure signing.
- [x] Git ignores `android/key.properties` and keystores.
- [ ] Configure the hosted production HTTPS collection URL.
- [x] Offline exam mode available via `USE_FAKES=true`.
- [x] Android application label set to Meal Week.
- [x] Android adaptive icon configured.
- [x] Android 12 splash configured.
- [x] Android release manifest declares internet access.
- [x] Local test, analyzer and layer checks are recorded above.
- [ ] Build the obfuscated arm64 APK and save its matching symbols.
- [ ] Install the release APK on a physical Android phone and verify over mobile data.
- [ ] Back up the signing key outside the repository.

Use [Flutter's signing instructions](https://docs.flutter.dev/deployment/android#sign-the-app) to create an upload key, then fill in a local `android/key.properties` using `android/key.properties.example`. The bundled `env/prod.json` is the offline defence configuration. Build with:

    sh tool/build_android_release.sh

Post the milestone and final APKs to two GitHub Releases after the team's PR reviews. Keep the matching Dart symbols with the corresponding release and add the real Android release About screenshot.
