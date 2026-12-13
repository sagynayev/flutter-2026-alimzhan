import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'recipe.dart';
import 'recipe_repository.dart';

class RecipesModel extends ChangeNotifier {
  RecipesModel(this._repository, this.query);
  final RecipeRepository _repository;
  final _details = <String, Recipe>{};
  String query;
  List<Recipe> items = const [];
  ApiException? error;
  bool stale = false;
  bool loading = false;
  bool _disposed = false;
  int _request = 0;

  Recipe? knownRecipe(String id) => _details[id];

  Future<Recipe> detail(String id) async {
    final cached = _details[id];
    if (cached != null) return cached;
    final recipe = await _repository.getById(id);
    if (!_disposed) {
      _details[id] = recipe;
      notifyListeners();
    }
    return recipe;
  }

  Future<void> search(String ingredient) async {
    final cleaned = ingredient.trim();
    if (_disposed || cleaned.isEmpty || (loading && query == cleaned)) return;
    final request = ++_request;
    query = cleaned;
    loading = true;
    error = null;
    stale = false;
    notifyListeners();
    try {
      final result = await _repository.search(cleaned);
      if (_disposed || request != _request) return;
      items = List.unmodifiable(result.items);
      stale = result.stale;
    } on ApiException catch (failure) {
      if (!_disposed && request == _request) error = failure;
    } finally {
      if (!_disposed && request == _request) {
        loading = false;
        notifyListeners();
      }
    }
  }

  Future<void> retry() => search(query);

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
