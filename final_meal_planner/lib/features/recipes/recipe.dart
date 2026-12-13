import 'ingredient.dart';

class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    this.category = '',
    this.instructions = '',
    this.thumbnail,
    this.source,
    this.ingredients = const [],
  });
  final String id;
  final String name;
  final String category;
  final String instructions;
  final String? thumbnail;
  final String? source;
  final List<Ingredient> ingredients;

  factory Recipe.fromJson(Map<String, Object?> json) {
    String text(String key, {bool required = false}) {
      final value = json[key];
      if (value is String && (!required || value.isNotEmpty)) return value;
      if (value == null && !required) return '';
      throw FormatException(key);
    }

    final ingredients = json['ingredients'] ?? const [];
    if (ingredients is! List) throw const FormatException('ingredients');
    return Recipe(
      id: text('id', required: true),
      name: text('name', required: true),
      category: text('category'),
      instructions: text('instructions'),
      thumbnail: _optionalText(json, 'thumbnail'),
      source: _optionalText(json, 'source'),
      ingredients: List.unmodifiable(
        ingredients.map((item) {
          if (item is! Map<String, Object?>) {
            throw const FormatException('ingredients[]');
          }
          return Ingredient.fromJson(item);
        }),
      ),
    );
  }

  static String? _optionalText(Map<String, Object?> json, String key) {
    final value = json[key];
    if (value == null || value is String) return value as String?;
    throw FormatException(key);
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'category': category,
    'instructions': instructions,
    'thumbnail': thumbnail,
    'source': source,
    'ingredients': ingredients
        .map((ingredient) => ingredient.toJson())
        .toList(),
  };

  Recipe copyWith({
    String? id,
    String? name,
    String? category,
    String? instructions,
    String? thumbnail,
    String? source,
    List<Ingredient>? ingredients,
  }) => Recipe(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    instructions: instructions ?? this.instructions,
    thumbnail: thumbnail ?? this.thumbnail,
    source: source ?? this.source,
    ingredients: ingredients == null
        ? this.ingredients
        : List.unmodifiable(ingredients),
  );
}
