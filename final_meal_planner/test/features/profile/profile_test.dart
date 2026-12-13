import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_week/core/storage/secure_store.dart';
import 'package:meal_week/features/profile/login_screen.dart';
import 'package:meal_week/features/profile/profile_model.dart';
import 'package:meal_week/features/profile/profile_repository.dart';
import 'package:meal_week/main.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late ProfileRepository repository;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    repository = ProfileRepository(
      SharedPreferencesAsync(),
      const SecureStore(),
    );
  });

  test('sign in stores a session and sign out clears it', () async {
    final model = ProfileModel(
      repository,
      signedIn: false,
      dark: false,
      ingredient: 'rice',
    );
    addTearDown(model.dispose);
    await model.signIn();
    expect(await repository.hasSession(), isTrue);
    await model.signOut();
    expect(await repository.hasSession(), isFalse);
  });

  testWidgets('auth gate sends signed-out users to login and validates input', (
    tester,
  ) async {
    final model = ProfileModel(
      repository,
      signedIn: false,
      dark: false,
      ingredient: 'rice',
    );
    addTearDown(model.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MealWeekApp(store: SecureStore()),
      ),
    );
    expect(find.byType(LoginScreen), findsOneWidget);
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email.'), findsOneWidget);
    expect(find.text('Use at least 8 characters.'), findsOneWidget);
  });
}
