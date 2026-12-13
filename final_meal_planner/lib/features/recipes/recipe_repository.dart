import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'recipe.dart';
import 'recipe_cache.dart';

typedef RecipeResults = ({List<Recipe> items, bool stale});

abstract interface class RecipeRepository {
  Future<RecipeResults> search(String ingredient);
  Future<Recipe> getById(String id);
}

class HttpRecipeRepository implements RecipeRepository {
  HttpRecipeRepository(this._api, this._cache);
  final ApiClient _api;

  void close() => _api.close();
  final RecipeCache _cache;
  int _searchVersion = 0;
  Future<void> _cacheWrite = Future.value();

  @override
  Future<RecipeResults> search(String ingredient) async {
    final query = ingredient.trim().toLowerCase();
    final version = ++_searchVersion;
    try {
      final result = await _api.request(
        'GET',
        'filter.php',
        query: {'i': query.replaceAll(RegExp(r'\s+'), '_')},
      );
      final items = _parse(result);
      if (version == _searchVersion) {
        _cacheWrite = _cacheWrite.then((_) => _cache.save(query, items));
        await _cacheWrite;
      }
      return (items: items, stale: false);
    } on NoConnectionException {
      final items = await _cache.read(query);
      if (items == null) rethrow;
      return (items: items, stale: true);
    }
  }

  @override
  Future<Recipe> getById(String id) async {
    final response = await _api.request('GET', 'lookup.php', query: {'i': id});
    final items = _parse(response);
    if (items.isEmpty) throw const NotFoundException();
    return items.first;
  }

  List<Recipe> _parse(Object? response) {
    try {
      if (response is! Map<String, Object?> || !response.containsKey('meals')) {
        throw const FormatException('meals');
      }
      final meals = response['meals'];
      if (meals == null) return const [];
      if (meals is! List) throw const FormatException('meals');
      return List.unmodifiable(meals.map(_parseMeal));
    } on FormatException catch (error) {
      throw ApiClient.invalidField('TheMealDB', error.message);
    }
  }

  Recipe _parseMeal(Object? value) {
    if (value is! Map<String, Object?>) throw const FormatException('meals[]');
    final ingredients = <Map<String, Object?>>[];
    for (var index = 1; index <= 20; index++) {
      final name = value['strIngredient$index'];
      final measure = value['strMeasure$index'];
      if (name != null && name is! String) {
        throw FormatException('strIngredient$index');
      }
      if (measure != null && measure is! String) {
        throw FormatException('strMeasure$index');
      }
      if (name is String && name.trim().isNotEmpty) {
        ingredients.add({
          'name': name.trim(),
          'measure': (measure as String?)?.trim() ?? '',
        });
      }
    }
    return Recipe.fromJson({
      'id': value['idMeal'],
      'name': value['strMeal'],
      'category': value['strCategory'],
      'instructions': value['strInstructions'],
      'thumbnail': value['strMealThumb'],
      'source': value['strSource'],
      'ingredients': ingredients,
    });
  }
}
