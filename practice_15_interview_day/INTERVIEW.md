# Technical interview preparation

## Twenty short answers

1. **StatelessWidget vs StatefulWidget.** A stateless widget has no mutable UI state of its own. A stateful widget creates a separate `State` object; calling `setState` schedules that part of the tree to rebuild.
2. **What is a widget?** An immutable description of part of the interface. Flutter compares new widget configurations and updates the underlying element/render trees.
3. **BuildContext.** A handle to a widget's position in the tree. It is used to find inherited dependencies, themes, media information and a nearby Navigator.
4. **Keys.** Keys help Flutter match old and new widgets when order or identity changes. `ValueKey` is enough for stable domain IDs; `GlobalKey` is heavier and should be rare.
5. **Navigator.** It manages a stack of routes. `push` places a new route on top, `pop` removes it and can return a result.
6. **Future.** A value or error that will arrive once later. `await` pauses only the async function, not the UI thread.
7. **Stream.** A sequence of asynchronous values. A subscription must be cancelled when the owner is disposed unless a framework widget owns it.
8. **Provider/ChangeNotifier.** Provider exposes dependencies in the tree. A ChangeNotifier owns state and calls `notifyListeners`; consumers rebuild only where they watch it.
9. **Why repository interfaces?** UI and state depend on a small contract, not HTTP details. The same contract can use an HTTP implementation in production and a deterministic fake in tests.
10. **Dependency injection.** Dependencies are passed through constructors or a composition root instead of being created everywhere. This reduces coupling and makes tests predictable.
11. **REST.** A resource-oriented HTTP style. GET reads, POST creates, PUT/PATCH updates and DELETE removes; status codes and JSON form the contract.
12. **JSON parsing.** Convert a map into a typed model at the boundary. Validate required fields there so invalid remote data does not spread through the UI.
13. **HTTP failures.** Use a timeout, check status codes and map socket/timeout/format failures to typed exceptions the UI can explain and retry.
14. **Secure storage vs preferences.** Tokens belong in platform-protected secure storage. Theme/filter values are non-secret and fit shared preferences.
15. **Offline cache.** Store the last successful response locally, show it when the network fails and mark it as cached so the user is not misled.
16. **Unit vs widget test.** A unit test checks Dart logic in isolation. A widget test pumps a widget tree and verifies visible behavior and interaction.
17. **Why fakes?** They are fast, offline and deterministic, and exercise a real interface without mocking every method call.
18. **const and final.** `final` means a variable is assigned once at runtime. `const` means the complete value is known at compile time and can be canonicalized.
19. **Release signing.** Android verifies that updates come from the same signing identity. The upload key must stay outside Git and be backed up securely.
20. **Obfuscation symbols.** Obfuscation makes Dart names unreadable in a release. The exact split-debug-info files are required to symbolize crash traces later.

## Three STAR stories to tell in your own words

### 1. Stabilising an API client

**Situation:** A users screen could hang or show raw exceptions. **Task:** Make failures understandable and testable. **Action:** I moved HTTP work into a repository, added a ten-second timeout, mapped status/network/format failures and injected a fake for tests. **Result:** The UI gained clear retry states and repository/model tests ran offline.

### 2. Surviving a restart

**Situation:** Theme, filters and login disappeared after closing the app. **Task:** restore useful state without storing secrets unsafely. **Action:** I used shared preferences for settings, secure storage for the token and a file cache for the last successful JSON. **Result:** the app opens with the previous settings and can display cached data when offline.

### 3. Shipping a signed build

**Situation:** Debug builds were not enough for delivery. **Task:** create a reproducible signed release. **Action:** I separated environment values, generated launcher/splash assets, kept the key outside Git, built split/obfuscated APKs and verified the v2 certificate with `apksigner`. **Result:** a versioned arm64 APK, AAB and matching symbols are ready for release.

## Questions I can ask the interviewer

- How does the team review architecture and testing decisions?
- What does a successful first three months look like for a junior developer?
- How are production crashes and performance regressions investigated?
