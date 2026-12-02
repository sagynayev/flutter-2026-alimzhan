import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'features/users/users_cache.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';
import 'features/users/fake_user_repository.dart';
import 'features/contacts/contact_repository.dart';
import 'features/contacts/contacts_model.dart';
import 'features/contacts/fake_contact_repository.dart';

// import 'features/users/fake_user_repository.dart'; // offline demo swap

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final prefs = SharedPreferencesAsync();
    const store = SecureStore();
    final dark = await prefs.getBool('darkMode') ?? false;
    final city = await prefs.getString('cityFilter');
    final developerHost = await prefs.getString('developerHost');
    final token = await store.readToken();
    runApp(
      MultiProvider(
        providers: [
          Provider.value(value: prefs),
          Provider.value(value: store),
          ChangeNotifierProvider(
            create: (_) => SettingsModel(
              prefs,
              darkMode: dark,
              cityFilter: city,
              developerHost: developerHost,
            ),
          ),
          ChangeNotifierProvider(
            create: (_) => AuthModel(store, signedIn: token != null),
          ),
        ],
        child: const App(),
      ),
    );
  } catch (_) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Could not open local storage.'),
                FilledButton(onPressed: main, child: const Text('Retry')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class App extends StatelessWidget {
  const App({super.key});
  @override
  Widget build(BuildContext context) {
    final dark = context.watch<SettingsModel>().darkMode;
    final signedIn = context.watch<AuthModel>().signedIn;
    final settings = context.watch<SettingsModel>();
    final host = kDebugMode ? settings.developerHost ?? Env.host : Env.host;
    // Reset routes as well as the users provider when a session changes.
    return MaterialApp(
      key: ValueKey((signedIn, host)),
      title: 'People Hub - Sagynayev Alimzhan',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      builder: (context, child) {
        if (!signedIn) return child ?? const SizedBox.shrink();
        return MultiProvider(
          providers: [
            ChangeNotifierProvider(
              create: (_) {
                final UserRepository repo = Env.useFakes
                    ? FakeUserRepository()
                    : HttpUserRepository(
                        ApiClient.standard(
                          context.read<SecureStore>(),
                          host: host,
                        ),
                        UsersCache(),
                      );
                final model = UsersModel(repo);
                unawaited(model.load());
                return model;
              },
            ),
            ChangeNotifierProvider(
              create: (_) {
                final ContactRepository repo = Env.useFakes
                    ? FakeContactRepository()
                    : HttpContactRepository(
                        ApiClient.standard(
                          context.read<SecureStore>(),
                          host: host,
                        ),
                        Uri.parse(Env.contactBase),
                      );
                final model = ContactsModel(repo);
                unawaited(model.load());
                return model;
              },
            ),
          ],
          child: child,
        );
      },
      home: signedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}
