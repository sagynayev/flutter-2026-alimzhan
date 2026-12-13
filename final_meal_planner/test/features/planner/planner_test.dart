import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:meal_week/core/api/api_exception.dart';
import 'package:meal_week/features/planner/fake_planner_repository.dart';
import 'package:meal_week/features/planner/meal_slot.dart';
import 'package:meal_week/features/planner/planned_meal.dart';
import 'package:meal_week/features/planner/planner_model.dart';
import 'package:meal_week/features/planner/planner_screen.dart';
import 'package:meal_week/features/recipes/fake_recipe_repository.dart';
import 'package:meal_week/features/recipes/ingredient.dart';
import 'package:provider/provider.dart';

void main() {
  final day = DateTime(2026, 12, 14);
  const recipes = FakeRecipeRepository.seed;
  final draft = PlannedMeal(
    recipe: recipes.first,
    day: day,
    slot: MealSlot.dinner,
    servings: 2,
  );

  test('plan round-trips a nested recipe, date, and numbers', () {
    final decoded = PlannedMeal.fromJson({...draft.toJson(), 'servings': 2.0});
    expect(decoded.toJson(), draft.toJson());
  });

  test('invalid servings fail with a field name', () {
    expect(
      () => PlannedMeal.fromJson({...draft.toJson(), 'servings': 'two'}),
      throwsA(
        isA<FormatException>().having(
          (error) => error.message,
          'field',
          'servings',
        ),
      ),
    );
  });

  test('fake collection creates, retrieves, updates and deletes', () async {
    final repo = FakePlannerRepository();
    final created = await repo.create(draft);
    final id = created.id ?? fail('missing id');
    expect((await repo.getById(id)).servings, 2);
    expect((await repo.update(id, created.copyWith(servings: 4))).servings, 4);
    await repo.delete(id);
    expect(await repo.getAll(), isEmpty);
    await expectLater(repo.getById(id), throwsA(isA<NotFoundException>()));
  });

  test(
    'join uses the current catalogue recipe before the stored snapshot',
    () async {
      final live = recipes.first.copyWith(
        ingredients: const [Ingredient(name: 'Pepper', measure: '2 tsp')],
      );
      final model = PlannerModel(
        FakePlannerRepository(),
        (_) => live,
        now: day,
      );
      addTearDown(model.dispose);
      await model.save(draft);
      expect(model.shopping.single.label, 'Pepper');
      expect(model.recipeFor(draft), same(live));
    },
  );

  test('shopping groups duplicates and excludes cooked meals', () async {
    final model = PlannerModel(FakePlannerRepository(), (_) => null, now: day);
    addTearDown(model.dispose);
    await model.save(draft);
    final second =
        await model.save(draft.copyWith(recipe: recipes[1])) ??
        fail('missing saved meal');
    final chicken = model.shopping.singleWhere(
      (item) => item.label == 'Chicken breast',
    );
    expect(chicken.measures, ['300 g', '250 g']);
    await model.save(second.copyWith(cooked: true));
    expect(
      model.shopping
          .singleWhere((item) => item.label == 'Chicken breast')
          .measures,
      ['300 g'],
    );
    model.moveWeek(1);
    expect(model.shopping, isEmpty);
  });

  test('failed collection retains the last error until retry', () async {
    final repo = FakePlannerRepository(failure: const NoConnectionException());
    final model = PlannerModel(repo, (_) => null, now: day);
    addTearDown(model.dispose);
    await model.load();
    expect(model.error, isA<NoConnectionException>());
    repo.failure = null;
    await model.load();
    expect(model.error, isNull);
  });

  testWidgets('weekly plan shows offline message and recovers on Retry', (
    tester,
  ) async {
    final repo = FakePlannerRepository(failure: const NoConnectionException());
    final model = PlannerModel(repo, (_) => null, now: day);
    addTearDown(model.dispose);
    await model.load();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ChangeNotifierProvider.value(
            value: model,
            child: PlannerScreen(onRecipes: () {}),
          ),
        ),
      ),
    );
    expect(find.textContaining('You are offline'), findsOneWidget);
    repo.failure = null;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing planned for this week.'), findsOneWidget);
  });
}
