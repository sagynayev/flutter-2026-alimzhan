# Invalid ingredient measure

A local reproduction called `Recipe.fromJson` with a numeric `ingredients[0].measure` (50) in place of the expected string.

- Message: `FormatException: ingredients.measure`.
- First app frame: `Ingredient.fromJson`, `lib/features/recipes/ingredient.dart:11:7`.
- Call path: `Recipe.fromJson` → its ingredient mapping → `Ingredient.fromJson`.
- For a live response, `HttpRecipeRepository` validates the numbered wire field before building the model. It maps malformed fields to `BadResponseException` with the resource and field in the debug log. The UI uses a generic unexpected-response message.
- Regression coverage: “invalid measure names its field” in `test/features/recipes/recipes_test.dart`.
