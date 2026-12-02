# Practice 13 — Where Things Go

Sagynayev Alimzhan · Thursday 16:00–17:00

## Architecture

Dependencies point down: screens watch models, models use repository interfaces, and HTTP/file code stays below the repository. UsersModel cannot create a repository; that is why the arrange line in a test is possible: UsersModel(FakeUserRepository()). main.dart is the composition root and selects the real implementation.

A widget can be const, own a rebuild scope, appear by name in DevTools and be pumped alone in a widget test. A helper method has none of those identities. The header, city strip, empty state, error view, offline banner, tile and list are separate widgets.

## The planted latitude defect

Input: user 1, address.geo.lat was the number -37.3159 instead of the documented string "-37.3159".

Message: type 'double' is not a subtype of type 'String' in type cast.

First own frame: Geo.fromJson in lib/features/users/user.dart, at the cast of json['lat'] to String. This is the right place to throw because the model states the server contract, but the wrong place to decide UI behaviour because models do not know screens.

Path: Geo.fromJson → Address.fromJson → User.fromJson → HttpUserRepository._user → HttpUserRepository.getById → <asynchronous suspension> → test. The repository catches TypeError and maps it to BadResponseException with the resource and field; the screen then shows a generic server-response message instead of crashing.

The repository test named "numeric latitude is mapped to BadResponseException" reproduces the defect and would fail if the mapping were removed.

## Commands

- flutter test
- flutter analyze
- dart format .
- sh tool/check_layers.sh

The layer script was also broken deliberately by importing package:http in users_screen.dart: it printed that screen, while the Dart compiler accepted the dependency. The import was then removed.
