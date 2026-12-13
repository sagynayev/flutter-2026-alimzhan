class Ingredient {
  const Ingredient({required this.name, required this.measure});
  final String name;
  final String measure;

  factory Ingredient.fromJson(Map<String, Object?> json) {
    if (json['name'] case final String name when name.trim().isNotEmpty) {
      if (json['measure'] case final String measure) {
        return Ingredient(name: name, measure: measure);
      }
      throw const FormatException('ingredients.measure');
    }
    throw const FormatException('ingredients.name');
  }

  Map<String, Object?> toJson() => {'name': name, 'measure': measure};
  Ingredient copyWith({String? name, String? measure}) =>
      Ingredient(name: name ?? this.name, measure: measure ?? this.measure);
}
