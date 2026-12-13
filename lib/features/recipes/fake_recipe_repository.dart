import '../../core/api/api_exception.dart';
import 'ingredient.dart';
import 'recipe.dart';
import 'recipe_repository.dart';

class FakeRecipeRepository implements RecipeRepository {
  FakeRecipeRepository({this.failure});
  ApiException? failure;

  static const seed = [
    Recipe(
      id: 'lemon-chicken',
      name: 'Lemon chicken bowl',
      category: 'Chicken',
      instructions: 'Season and pan-fry the chicken. Cook the rice. Serve with lemon and parsley.',
      ingredients: [
        Ingredient(name: 'Chicken breast', measure: '300 g'),
        Ingredient(name: 'Rice', measure: '1 cup'),
        Ingredient(name: 'Lemon', measure: '1'),
        Ingredient(name: 'Parsley', measure: '1 handful'),
      ],
    ),
    Recipe(
      id: 'chicken-wrap',
      name: 'Garlic chicken wraps',
      category: 'Chicken',
      instructions: 'Cook chicken with garlic. Fill warm wraps with chicken and sliced tomatoes.',
      ingredients: [
        Ingredient(name: 'Chicken breast', measure: '250 g'),
        Ingredient(name: 'Garlic', measure: '2 cloves'),
        Ingredient(name: 'Tortillas', measure: '2'),
        Ingredient(name: 'Tomato', measure: '1'),
      ],
    ),
    Recipe(
      id: 'tomato-rice',
      name: 'Tomato rice skillet',
      category: 'Vegetarian',
      instructions: 'Soften diced tomatoes and garlic. Stir in cooked rice and warm through.',
      ingredients: [
        Ingredient(name: 'Tomato', measure: '2'),
        Ingredient(name: 'Rice', measure: '1 cup'),
        Ingredient(name: 'Garlic', measure: '1 clove'),
      ],
    ),
  ];

  @override
  Future<RecipeResults> search(String ingredient) async {
    if (failure case final error?) throw error;
    final query = ingredient.trim().toLowerCase();
    return (
      items: seed
          .where(
            (recipe) => recipe.ingredients.any(
              (item) => item.name.toLowerCase().contains(query),
            ),
          )
          .toList(),
      stale: false,
    );
  }

  @override
  Future<Recipe> getById(String id) async {
    if (failure case final error?) throw error;
    for (final recipe in seed) {
      if (recipe.id == id) return recipe;
    }
    throw const NotFoundException();
  }
}
