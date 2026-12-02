# Lab 02 defence map

## What was built

- `lib/core/api/` — one HTTP client, typed `ApiException` hierarchy, timeout/cancellation and safe debug logs.
- `lib/core/storage/` — secure token boundary.
- `lib/features/auth/` — validated login and session state.
- `lib/features/users/` — public catalogue, typed nested model, repository, cache, fake, list/detail/create UI.
- `lib/features/contacts/` — own collection and complete CRUD through the same interface in HTTP and fake implementations.
- `lib/features/settings/` — persisted theme/filter and debug-only host override.
- `lib/features/profile/` — photo flow with permission recovery.
- `test/` — offline unit/widget tests; no live server is needed.
- `server/` — JSON Server data for real local CRUD.

## Important explanations

The widget tree never performs HTTP directly. A screen calls a ChangeNotifier model, the model calls a repository interface, and the HTTP repository calls ApiClient. That separation lets a fake replace the network without changing UI code.

`Future.timeout` alone does not cancel an HTTP request, so ApiClient uses `AbortableRequest` and completes its abort trigger in `finally`. Status 401/404/5xx and network/format failures become different exception types, which the UI can display and retry.

`SharedPreferences` stores harmless settings; `flutter_secure_storage` stores the token; a documents file stores the last public JSON response. Secrets never belong in preferences or Git.

The local server supports real GET/POST/PUT/DELETE persistence. Offline defence mode uses a deterministic in-memory repository so the demo cannot fail because of classroom Wi-Fi.

## Likely oral questions

- Why repository interfaces? To separate policy/UI from transport and enable fakes.
- Why Provider? Models are created once above their consumers and only watchers rebuild.
- Why typed models? Invalid JSON fails at the boundary rather than becoming dynamic errors later.
- PUT vs PATCH? PUT replaces the resource representation; PATCH changes selected fields.
- Why confirm delete? It is destructive and must not happen from an accidental tap.
- Why keep symbols? They restore readable names in obfuscated production crash traces.
- What remains manual? Test on a real phone/mobile data, make the external encrypted key backup, and record any real partner review.
