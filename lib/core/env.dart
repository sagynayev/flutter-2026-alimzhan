abstract final class Env {
  static const useFakes = bool.fromEnvironment('USE_FAKES');
  static const name = String.fromEnvironment('ENV', defaultValue: 'local');
  static const recipeBase = String.fromEnvironment(
    'RECIPE_BASE',
    defaultValue: 'https://www.themealdb.com/api/json/v1/1/',
  );
  static const planBase = String.fromEnvironment(
    'PLAN_BASE',
    defaultValue: 'http://localhost:3010/',
  );
}
