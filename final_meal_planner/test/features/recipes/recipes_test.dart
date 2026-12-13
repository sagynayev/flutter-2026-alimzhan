import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_week/core/api/api_exception.dart';
import 'package:meal_week/features/recipes/fake_recipe_repository.dart';
import 'package:meal_week/features/recipes/recipe.dart';
import 'package:meal_week/features/recipes/recipes_model.dart';
import 'package:meal_week/features/recipes/recipes_screen.dart';
import 'package:provider/provider.dart';

void main() {
  const recipe = FakeRecipeRepository.seed;

  test('recipe and nested ingredients round-trip', () {
    final decoded = Recipe.fromJson(recipe.first.toJson());
    expect(decoded.name, recipe.first.name);
    expect(decoded.ingredients.first.measure, '300 g');
    expect(decoded.toJson(), recipe.first.toJson());
  });

  test('invalid measure names its field', () {
    expect(
      () => Recipe.fromJson({
        ...recipe.first.toJson(),
        'ingredients': [
          {'name': 'rice', 'measure': 1},
        ],
      }),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'field',
          'ingredients.measure',
        ),
      ),
    );
  });

  test('search uses ingredient and clears error on retry', () async {
    final repo = FakeRecipeRepository(failure: const NoConnectionException());
    final model = RecipesModel(repo, 'tomato');
    addTearDown(model.dispose);
    await model.retry();
    expect(model.error, isA<NoConnectionException>());
    repo.failure = null;
    await model.retry();
    expect(model.error, isNull);
    expect(model.items.map((item) => item.id), contains('tomato-rice'));
  });

  test('lookup populates the catalogue side of the join', () async {
    final model = RecipesModel(FakeRecipeRepository(), 'rice');
    addTearDown(model.dispose);
    final loaded = await model.detail(recipe.first.id);
    expect(model.knownRecipe(recipe.first.id), same(loaded));
  });

  testWidgets(
    'catalogue 503 shows status and Retry replaces error with results',
    (tester) async {
      final repo = FakeRecipeRepository(failure: const ServerException(503));
      final model = RecipesModel(repo, 'rice');
      addTearDown(model.dispose);
      await model.retry();
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ChangeNotifierProvider.value(
              value: model,
              child: RecipesScreen(onPlan: () {}),
            ),
          ),
        ),
      );
      expect(find.textContaining('503'), findsOneWidget);
      repo.failure = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('Lemon chicken bowl'), findsOneWidget);
    },
  );
}
