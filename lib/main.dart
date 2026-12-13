import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/secure_store.dart';
import 'core/storage/text_store.dart';
import 'core/ui/home_screen.dart';
import 'features/planner/fake_planner_repository.dart';
import 'features/planner/planner_model.dart';
import 'features/planner/planner_repository.dart';
import 'features/profile/login_screen.dart';
import 'features/profile/profile_model.dart';
import 'features/profile/profile_repository.dart';
import 'features/recipes/fake_recipe_repository.dart';
import 'features/recipes/recipe_cache.dart';
import 'features/recipes/recipe_repository.dart';
import 'features/recipes/recipes_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  const store = SecureStore();
  try {
    final state = await ProfileModel.restore(
      ProfileRepository(SharedPreferencesAsync(), store),
    );
    runApp(
      ChangeNotifierProvider(
        create: (_) => state,
        child: const MealWeekApp(store: store),
      ),
    );
  } on Exception {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: FilledButton(
              onPressed: () => unawaited(main()),
              child: const Text('Could not open storage. Retry'),
            ),
          ),
        ),
      ),
    );
  }
}

class MealWeekApp extends StatelessWidget {
  const MealWeekApp({super.key, required this.store});
  final SecureStore store;

  @override
  Widget build(BuildContext context) {
    final profile = context.watch<ProfileModel>();
    const seed = Color(0xFF386449);
    return MaterialApp(
      key: ValueKey(profile.signedIn),
      title: 'Meal Week',
      theme: ThemeData(
        colorSchemeSeed: seed,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: seed,
        brightness: Brightness.dark,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
      ),
      themeMode: profile.dark ? ThemeMode.dark : ThemeMode.light,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => profile.signedIn
          ? _session(profile, child)
          : child ?? const SizedBox.shrink(),
      home: profile.signedIn ? const HomeScreen() : const LoginScreen(),
    );
  }

  Widget _session(ProfileModel profile, Widget? child) => MultiProvider(
    providers: [
      Provider<RecipeRepository>(
        create: (_) => Env.useFakes
            ? FakeRecipeRepository()
            : HttpRecipeRepository(
                ApiClient.standard(
                  base: Uri.parse(Env.recipeBase),
                  onUnauthorized: profile.signOut,
                ),
                const RecipeCache(TextStore('recipe_cache')),
              ),
        dispose: (_, repository) {
          if (repository case final HttpRecipeRepository live) live.close();
        },
      ),
      Provider<PlannerRepository>(
        create: (_) => Env.useFakes
            ? FakePlannerRepository()
            : HttpPlannerRepository(
                ApiClient.standard(
                  base: Uri.parse(Env.planBase),
                  secureStore: store,
                  onUnauthorized: profile.signOut,
                ),
              ),
        dispose: (_, repository) {
          if (repository case final HttpPlannerRepository live) live.close();
        },
      ),
      ChangeNotifierProvider(
        create: (context) {
          final model = RecipesModel(
            context.read<RecipeRepository>(),
            profile.ingredient,
          );
          scheduleMicrotask(() => unawaited(model.retry()));
          return model;
        },
      ),
      ChangeNotifierProvider(
        create: (context) {
          final model = PlannerModel(
            context.read<PlannerRepository>(),
            context.read<RecipesModel>().knownRecipe,
          );
          scheduleMicrotask(() => unawaited(model.load()));
          return model;
        },
      ),
    ],
    child: child,
  );
}
