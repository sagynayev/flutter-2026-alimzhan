# Practice 13 — feature-first users app

This practice restructures the users client around dependency injection, repository interfaces, deterministic fakes and tests that name each rule.

## Structure

- lib/core/api: HTTP transport and sealed API exceptions
- lib/core/storage: secure token adapter
- lib/features/users: model, repository interface, HTTP/fake implementations and UI
- lib/features/auth, settings, profile: feature-owned state and screens
- test/features mirrors lib/features; test/fakes contains test adapters

The only composition root is lib/main.dart. Screens use ChangeNotifiers, ChangeNotifiers use interfaces, and repositories touch HTTP or files.

## Run

    flutter pub get
    flutter run
    flutter test
    flutter analyze
    sh tool/check_layers.sh

For an offline demonstration, import FakeUserRepository in main.dart and swap the two documented repository lines.

## Quality output

Final verified output is recorded after the implementation:

- dart format .: no changes
- flutter analyze: 0 issues
- flutter test: at least 11 green tests
- tool/check_layers.sh: no output
