# Practice 12 — Sagynayev Alimzhan

Group: Thursday 16:00–17:00.

## Package review before pub add (26 November 2026)

Verified publisher IDs, versions and scores come from pub.dev API; repository activity is from GitHub API. Open counts include pull requests and are repository-wide, not confirmed defects in this particular package. All six packages have 160 pub points.

- shared_preferences 2.5.6: verified flutter.dev; October 2026; Android/iOS/Linux/macOS/web/Windows; 160 points; flutter/packages has 318 open items and last commit 25 November 2026; Flutter and federated platform implementations; BSD-3-Clause; accept for non-secret preferences.
- flutter_secure_storage 11.2.0: verified steenbakker.dev; September 2026; Android/iOS/Linux/macOS/web/Windows; 160 points; mogol/flutter_secure_storage has 27 open items and last commit 1 November 2026; Flutter, meta and platform storage implementations; BSD-3-Clause; accept for tokens, check native backup/key configuration.
- path_provider 2.1.6: verified flutter.dev; June 2026; Android/iOS/Linux/macOS/Windows (no web); 160 points; flutter/packages has 318 open items and last commit 25 November; Flutter and platform implementations; BSD-3-Clause; accept for application document paths.
- image_picker 1.2.4: verified flutter.dev; October 2026; Android/iOS/Linux/macOS/web/Windows, desktop camera needs a delegate; 160 points; flutter/packages has 318 open items and last commit 25 November; Flutter and platform implementations; BSD-3-Clause; accept for mobile gallery/camera with cancellation and lost-data handling.
- permission_handler 13.0.2: verified baseflow.com; September 2026; Android/iOS/web/Windows, individual permissions vary by OS; 160 points; Baseflow/flutter-permission-handler has 158 open items and last commit 6 November; Flutter, meta and platform implementations; MIT; accept for camera request at point of use.
- url_launcher 6.3.3: verified flutter.dev; October 2026; Android/iOS/Linux/macOS/web/Windows; 160 points; flutter/packages has 318 open items and last commit 25 November; Flutter and platform implementations; BSD-3-Clause; accept with explicit Uri schemes and launch failure feedback.

Sources: https://pub.dev/packages/shared_preferences, https://pub.dev/packages/flutter_secure_storage, https://pub.dev/packages/path_provider, https://pub.dev/packages/image_picker, https://pub.dev/packages/permission_handler, https://pub.dev/packages/url_launcher.

## Dependency versions

`^1.2.0` means `>=1.2.0 <2.0.0`: neither 1.1.9 nor 2.0.0 is allowed. pubspec.yaml declares allowed ranges; pubspec.lock records exact resolved versions and is committed because this is an app.

The app resolves http 1.6.0. In a separate dependency experiment, pinning `http: 1.2.0` and running pub get resolved exactly 1.2.0; outdated showed Current/Upgradable 1.2.0 but Resolvable/Latest 1.6.0. Restoring `^1.2.0` and running pub upgrade resolved 1.6.0. The application's request cancellation uses AbortableRequest from the newer http API, so the app keeps ^1.6.0.

flutter pub outdated reported cupertino_icons 1.0.9 versus latest 2.0.0; the template's ^1.0.8 excludes the next major version, so it was not upgraded. Package examples were inspected for nullable picker results, storage read/write, directory futures, permissions and checking launchUrl results. The current iOS project uses Swift Package Manager; permission_handler enables camera/photos from the usage keys in Info.plist.

## Storage and platform reasoning

Preferences store theme, city and avatar path only. Legacy preferences can be readable XML/plist; SharedPreferencesAsync uses Android DataStore by default. Neither is encrypted secret storage. Device access, backups or a rooted device can expose plain preferences. Tokens use FlutterSecureStorage, never logs or preferences. Authentication here is an assignment simulation: JSONPlaceholder does not validate the fake token.

iOS Keychain entries may outlive uninstall. Android keys bound to device authentication can be invalidated by changing/removing the lock; this depends on key options, and default storage does not imply every key is authentication-bound. Android backup is disabled for this sample to avoid restoring encrypted values without their keys.

Documents/users.json is durable app data; a temporary directory is purgeable and therefore unsuitable as the sole offline cache. Removing a cache must result in an honest offline error, not an empty successful list. Server errors and invalid JSON are not silently replaced by cached data.

iOS normally shows the camera permission prompt once; after denial the user must change it in Settings. Photos limited access is not the same as full access, and the system picker can return only user-selected photos. Windows cannot validate iOS runtime behavior.

## Run

From this folder: `flutter pub get`, `flutter devices`, then `flutter run -d emulator-5554` (use the actual device ID). The login is fake: any valid email and any made-up password of at least eight characters. Do not use a real password. Settings and profile are in the app bar. Sign out removes the token, but keeps the theme, photo and public cached users.

## Files for the defence

- lib/main.dart: initialize Flutter plugins, read saved values before runApp, inject dependencies, choose login or users screen, apply theme.
- lib/features/settings/settings_model.dart: ChangeNotifier updates listeners immediately, then saves settings; null city means no filter.
- lib/features/auth/auth_model.dart and login_screen.dart: validate the form, simulate login, save/delete the token, switch app state.
- lib/core/storage/secure_store.dart: wraps encrypted platform storage; the rest of the app does not know its keys.
- lib/core/api/api_client.dart: attaches Authorization from secure storage to each request; checks status, timeout and decoding.
- lib/features/users/users_cache.dart: JSON serialization to a Documents file; missing or damaged cache is unavailable.
- lib/features/users/user_repository.dart: use network first, save successful data, fall back only for NoConnectionException; return a record with items and fromCache.
- lib/features/users/users_model.dart and users_screen.dart: loading/error/data state, saved-data banner, retry and city filter.
- lib/features/profile/profile_screen.dart: permission at the tap, denied/permanentlyDenied handling, picker cancellation, copy avatar to Documents, restore saved path.
- lib/features/users/user_detail_screen.dart: mailto/tel/https launch; debug-only token copy; no token logging.
- android/app/src/main/AndroidManifest.xml and ios/Runner/Info.plist: native permissions and URL configuration.

## Automated checks

Eight tests pass: settings notify before a delayed write; city key removal and restoration; login/session/logout; optional bearer header; JSON cache round trip and corrupt cache; offline retry/recovery and no-cache/server-error distinction; widget filter/banner and Settings navigation; camera permission requested only on tap, denied message and permanent-denial dialog opening Settings. `flutter analyze` reports no issues with `unawaited_futures` enabled. `dart format .` completed. Searching lib for package:http finds only api_client.dart and user_repository.dart.

Android build uses compileSdk 37 and AGP 9.1.1 because permission_handler_android 14.1.1 requires API 37. The generated AGP 9.1.0 could not resolve android-37.0; 9.1.1 is the documented minimum for this SDK: https://developer.android.com/build/releases/about-agp.

## Emulator verification

Verified on Pixel 7 API 35 on 26 November 2026. A fresh offline start after login showed `Offline — no saved data`. After one online load, airplane mode plus force-stop/reopen restored all ten users and showed `Saved data · no connection · Retry`; `screenshot_offline_banner.png` records that state. Camera permission was reset, denied twice through the Android system prompt, then a third tap immediately showed the app's `Camera permission blocked` dialog with `Open settings`; `screenshot_permission_dialog.png` records that state. The camera permission flags were reset after the check.
