import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/storage/secure_store.dart';
import 'features/users/users_cache.dart';
import 'features/auth/auth_model.dart';
import 'features/auth/login_screen.dart';
import 'features/settings/settings_model.dart';
import 'features/users/user_repository.dart';
import 'features/users/users_model.dart';
import 'features/users/users_screen.dart';

// import 'features/users/fake_user_repository.dart'; // offline demo swap

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    final prefs = SharedPreferencesAsync();
    const store = SecureStore();
    final dark = await prefs.getBool('darkMode') ?? false;
    final city = await prefs.getString('cityFilter');
    final token = await store.readToken();
    runApp(
      MultiProvider(
        providers: [
          Provider.value(value: prefs),
          Provider.value(value: store),
          ChangeNotifierProvider(
            create: (_) =>
                SettingsModel(prefs, darkMode: dark, cityFilter: city),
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
    // Reset routes as well as the users provider when a session changes.
    return MaterialApp(
      key: ValueKey(signedIn),
      title: 'Practice 13 - Sagynayev Alimzhan',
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
        return ChangeNotifierProvider(
          create: (_) {
            final UserRepository repo = HttpUserRepository(
              ApiClient.standard(context.read<SecureStore>()),
              UsersCache(),
            );
            // For an offline defence demo:
            // final UserRepository repo = FakeUserRepository();
            final model = UsersModel(repo);
            unawaited(model.load());
            return model;
          },
          child: child,
        );
      },
      home: signedIn ? const UsersScreen() : const LoginScreen(),
    );
  }
}
