import '../recipes/recipe.dart';
import 'meal_slot.dart';

class PlannedMeal {
  const PlannedMeal({
    this.id,
    required this.recipe,
    required this.day,
    required this.slot,
    required this.servings,
    this.notes = '',
    this.cooked = false,
  });
  final String? id;
  final Recipe recipe;
  final DateTime day;
  final MealSlot slot;
  final int servings;
  final String notes;
  final bool cooked;

  factory PlannedMeal.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    if (id != null && id is! String && id is! int) {
      throw const FormatException('id');
    }
    final day = json['day'];
    final parsedDay = day is String ? DateTime.tryParse(day) : null;
    if (parsedDay == null) throw const FormatException('day');
    final slot = MealSlot.values
        .where((slot) => slot.name == json['slot'])
        .firstOrNull;
    if (slot == null) throw const FormatException('slot');
    final servings = json['servings'];
    if (servings is! num ||
        servings < 1 ||
        servings > 20 ||
        servings != servings.round()) {
      throw const FormatException('servings');
    }
    final recipe = json['recipe'];
    if (recipe is! Map<String, Object?>) throw const FormatException('recipe');
    final notes = json['notes'];
    if (notes != null && notes is! String) throw const FormatException('notes');
    final cooked = json['cooked'];
    if (cooked != null && cooked is! bool) {
      throw const FormatException('cooked');
    }
    return PlannedMeal(
      id: id?.toString(),
      recipe: Recipe.fromJson(recipe),
      day: parsedDay,
      slot: slot,
      servings: servings.toInt(),
      notes: notes as String? ?? '',
      cooked: cooked as bool? ?? false,
    );
  }

  Map<String, Object?> toJson() => {
    if (id != null) 'id': id,
    'recipe': recipe.toJson(),
    'day': day.toIso8601String(),
    'slot': slot.name,
    'servings': servings,
    'notes': notes,
    'cooked': cooked,
  };

  PlannedMeal copyWith({
    String? id,
    Recipe? recipe,
    DateTime? day,
    MealSlot? slot,
    int? servings,
    String? notes,
    bool? cooked,
  }) => PlannedMeal(
    id: id ?? this.id,
    recipe: recipe ?? this.recipe,
    day: day ?? this.day,
    slot: slot ?? this.slot,
    servings: servings ?? this.servings,
    notes: notes ?? this.notes,
    cooked: cooked ?? this.cooked,
  );
}
