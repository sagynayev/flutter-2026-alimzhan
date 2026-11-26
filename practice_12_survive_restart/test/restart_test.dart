import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:practice_12_restart/core/api/api_client.dart';
import 'package:practice_12_restart/core/api/api_exception.dart';
import 'package:practice_12_restart/core/storage/secure_store.dart';
import 'package:practice_12_restart/features/auth/auth_model.dart';
import 'package:practice_12_restart/features/profile/profile_screen.dart';
import 'package:practice_12_restart/features/settings/settings_model.dart';
import 'package:practice_12_restart/features/users/user.dart';
import 'package:practice_12_restart/features/users/user_repository.dart';
import 'package:practice_12_restart/features/users/users_cache.dart';
import 'package:practice_12_restart/features/users/users_model.dart';
import 'package:practice_12_restart/features/users/users_screen.dart';

class MemoryStore extends SecureStore {
  String? token;
  @override
  Future<void> saveToken(String value) async {
    token = value;
  }

  @override
  Future<String?> readToken() async => token;
  @override
  Future<void> clear() async {
    token = null;
  }
}

class MemoryPreferences implements SharedPreferencesAsync {
  MemoryPreferences({this.writeGate});
  final values = <String, Object>{};
  final Completer<void>? writeGate;
  @override
  Future<bool?> getBool(String key) async => values[key] as bool?;
  @override
  Future<String?> getString(String key) async => values[key] as String?;
  @override
  Future<void> setBool(String key, bool value) async {
    await writeGate?.future;
    values[key] = value;
  }

  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }

  @override
  Future<void> remove(String key) async {
    values.remove(key);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets(
    'camera asks only on tap; denied explains; permanent denial opens settings',
    (tester) async {
      const channel = MethodChannel('flutter.baseflow.com/permissions/methods');
      var requests = 0;
      var opened = false;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            if (call.method == 'requestPermissions') {
              requests++;
              return <int, int>{
                (call.arguments as List).single as int: requests == 1 ? 0 : 4,
              };
            }
            if (call.method == 'openAppSettings') {
              opened = true;
              return true;
            }
            return null;
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      await tester.pumpWidget(
        Provider<SharedPreferencesAsync>.value(
          value: MemoryPreferences(),
          child: const MaterialApp(home: ProfileScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(requests, 0);
      await tester.tap(find.text('Camera'));
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Camera access was denied. You can still choose from Gallery.',
        ),
        findsOneWidget,
      );
      await tester.tap(find.text('Camera'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Camera permission blocked'), findsOneWidget);
      await tester.tap(find.text('Open settings'));
      await tester.pumpAndSettle();
      expect(opened, isTrue);
      expect(tester.takeException(), isNull);
    },
  );

  final json = jsonDecode(
    File('test/fixtures/user1.json').readAsStringSync(),
  ) as Map<String, dynamic>;
  final user = User.fromJson(json);

  test(
    'settings notify before disk finishes; city clear removes key',
    () async {
      final prefs = MemoryPreferences(writeGate: Completer<void>());
      final settings = SettingsModel(prefs, darkMode: false);
      var notified = false;
      settings.addListener(() => notified = true);
      final write = settings.setDark(true);
      expect(settings.darkMode, isTrue);
      expect(notified, isTrue);
      expect(await prefs.getBool('darkMode'), isNull);
      prefs.writeGate?.complete();
      await write;
      await settings.setCity('Gwenborough');
      final restored = SettingsModel(
        prefs,
        darkMode: await prefs.getBool('darkMode') ?? false,
        cityFilter: await prefs.getString('cityFilter'),
      );
      expect(restored.darkMode, isTrue);
      expect(restored.cityFilter, 'Gwenborough');
      await settings.setCity(null);
      expect(await prefs.getString('cityFilter'), isNull);
      settings.dispose();
      restored.dispose();
    },
  );

  test(
    'login rejects short password; session restored and logout clears',
    () async {
      final store = MemoryStore();
      final auth = AuthModel(store, signedIn: false);
      await expectLater(
        auth.login('student@example.com', 'short'),
        throwsArgumentError,
      );
      expect(await store.readToken(), isNull);
      await auth.login('student@example.com', 'demo12345');
      expect(auth.signedIn, isTrue);
      final restored = AuthModel(
        store,
        signedIn: await store.readToken() != null,
      );
      expect(restored.signedIn, isTrue);
      await restored.logout();
      expect(await store.readToken(), isNull);
      expect(restored.signedIn, isFalse);
      auth.dispose();
      restored.dispose();
    },
  );

  test('API attaches bearer only when store contains token', () async {
    final store = MemoryStore();
    var authorized = false;
    final api = ApiClient(
      MockClient((request) async {
        expect(request.headers.containsKey('authorization'), authorized);
        if (authorized) {
          expect(request.headers['authorization'], 'Bearer test-value');
        }
        return http.Response('[]', 200);
      }),
      store,
    );
    await api.request(http.Request('GET', Uri.https('example.com', '/users')));
    await store.saveToken('test-value');
    authorized = true;
    await api.request(http.Request('GET', Uri.https('example.com', '/users')));
    await store.clear();
    authorized = false;
    await api.request(http.Request('GET', Uri.https('example.com', '/users')));
    api.close();
  });

  test(
    'documents JSON round trip; absent and corrupt cache are unavailable',
    () async {
      final dir = await Directory.systemTemp.createTemp('p12_test_');
      addTearDown(() => dir.delete(recursive: true));
      final cache = UsersCache(directory: () async => dir);
      expect(await cache.load(), isNull);
      await cache.save([user]);
      expect((await cache.load())?.single.toJson(), json);
      await File('${dir.path}/users.json').writeAsString('broken');
      expect(await cache.load(), isNull);
    },
  );

  test(
    'online saves; offline retries preserve cache; recovery clears stale flag',
    () async {
      final dir = await Directory.systemTemp.createTemp('p12_test_');
      addTearDown(() => dir.delete(recursive: true));
      var online = true;
      final repo = UserRepository(
        ApiClient(
          MockClient((_) async {
            if (!online) throw const SocketException('offline');
            return http.Response(jsonEncode([json]), 200);
          }),
          MemoryStore(),
        ),
        UsersCache(directory: () async => dir),
      );
      final model = UsersModel(repo);
      await model.load();
      expect(model.fromCache, isFalse);
      online = false;
      await model.load();
      expect(model.fromCache, isTrue);
      expect(model.items.single, user);
      await model.load();
      expect(model.items.single, user);
      expect(model.fromCache, isTrue);
      online = true;
      await model.load();
      expect(model.fromCache, isFalse);
      model.dispose();
    },
  );

  test(
    'fresh install offline is an error; HTTP 500 never masked by cache',
    () async {
      final dir = await Directory.systemTemp.createTemp('p12_test_');
      addTearDown(() => dir.delete(recursive: true));
      final cache = UsersCache(directory: () async => dir);
      var status = 0;
      final repo = UserRepository(
        ApiClient(
          MockClient((_) async {
            if (status == 0) throw const SocketException('offline');
            return http.Response('server error', status);
          }),
          MemoryStore(),
        ),
        cache,
      );
      await expectLater(repo.getAll(), throwsA(isA<NoConnectionException>()));
      await cache.save([user]);
      status = 500;
      await expectLater(repo.getAll(), throwsA(isA<ServerException>()));
      repo.close();
    },
  );

  testWidgets('stale banner and filter visible, settings route has provider', (
    tester,
  ) async {
    final dir = Directory.systemTemp.createTempSync('p12_widget_test_');
    addTearDown(() => dir.deleteSync(recursive: true));
    final model =
        UsersModel(
            UserRepository(
              ApiClient(
                MockClient((_) async => http.Response('[]', 200)),
                MemoryStore(),
              ),
              UsersCache(directory: () async => dir),
            ),
          )
          ..items = [user]
          ..fromCache = true;
    final settings = SettingsModel(
      MemoryPreferences(),
      darkMode: true,
      cityFilter: user.address.city,
    );
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider.value(value: settings),
        ],
        child: MaterialApp(theme: ThemeData.dark(), home: const UsersScreen()),
      ),
    );
    expect(find.text('Saved data · no connection'), findsOneWidget);
    expect(find.text(user.name), findsOneWidget);
    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Dark mode'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    model.dispose();
    settings.dispose();
  });
}
