import 'dart:convert';
import 'dart:developer';

import 'package:flutter/foundation.dart';

import '../../core/storage/text_store.dart';
import 'recipe.dart';

class RecipeCache {
  const RecipeCache(this._store);
  final TextStore _store;

  Future<void> save(String query, List<Recipe> recipes) async {
    try {
      await _store.write(
        jsonEncode({
          'query': query,
          'recipes': recipes.map((recipe) => recipe.toJson()).toList(),
        }),
      );
    } catch (error) {
      if (kDebugMode) log(error.runtimeType.toString(), name: 'recipe-cache');
    }
  }

  Future<List<Recipe>?> read(String query) async {
    try {
      final raw = await _store.read();
      if (raw == null) return null;
      final json = jsonDecode(raw) as Map<String, Object?>;
      if (query != json['query']) return null;
      return (json['recipes'] as List)
          .map((item) => Recipe.fromJson(item as Map<String, Object?>))
          .toList();
    } catch (error) {
      if (kDebugMode) log(error.runtimeType.toString(), name: 'recipe-cache');
      return null;
    }
  }
}
