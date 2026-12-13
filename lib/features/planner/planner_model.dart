import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import '../recipes/recipe.dart';
import 'planned_meal.dart';
import 'planner_repository.dart';
import 'shopping_item.dart';

class PlannerModel extends ChangeNotifier {
  PlannerModel(this._repository, this._knownRecipe, {DateTime? now})
    : weekStart = startOfWeek(now ?? DateTime.now());

  final PlannerRepository _repository;
  final Recipe? Function(String id) _knownRecipe;
  DateTime weekStart;
  List<PlannedMeal> _items = const [];
  bool loading = false;
  bool saving = false;
  ApiException? error;
  bool _disposed = false;
  final _checked = <String>{};

  static DateTime startOfWeek(DateTime day) =>
      DateTime(day.year, day.month, day.day - day.weekday + DateTime.monday);
  DateTime weekDay(int offset) =>
      DateTime(weekStart.year, weekStart.month, weekStart.day + offset);

  List<PlannedMeal> get week {
    final end = weekDay(7);
    return _items
        .where(
          (meal) => !meal.day.isBefore(weekStart) && meal.day.isBefore(end),
        )
        .toList()
      ..sort((a, b) {
        final date = a.day.compareTo(b.day);
        return date != 0 ? date : a.slot.index.compareTo(b.slot.index);
      });
  }

  Map<DateTime, List<PlannedMeal>> get daysWithMeals {
    final days = <DateTime, List<PlannedMeal>>{};
    for (final meal in week) {
      final day = DateTime(meal.day.year, meal.day.month, meal.day.day);
      days.putIfAbsent(day, () => []).add(meal);
    }
    return days;
  }

  int get weekCount => week.length;
  Recipe recipeFor(PlannedMeal meal) =>
      _knownRecipe(meal.recipe.id) ?? meal.recipe;

  List<ShoppingItem> get shopping {
    final labels = <String, String>{};
    final measures = <String, List<String>>{};
    for (final meal in week.where((meal) => !meal.cooked)) {
      for (final ingredient in recipeFor(meal).ingredients) {
        final key = ingredient.name.trim().toLowerCase().replaceAll(
          RegExp(r'\s+'),
          ' ',
        );
        labels.putIfAbsent(key, () => ingredient.name.trim());
        measures.putIfAbsent(key, () => []).add(ingredient.measure);
      }
    }
    final keys = labels.keys.toList()..sort();
    return [
      for (final key in keys)
        ShoppingItem(
          labels[key] ?? key,
          List.unmodifiable(measures[key] ?? const []),
        ),
    ];
  }

  bool checked(String label) => _checked.contains(label.toLowerCase());
  void toggleShopping(String label) {
    final key = label.toLowerCase();
    if (!_checked.remove(key)) _checked.add(key);
    _notify();
  }

  void moveWeek(int weeks) {
    weekStart = weekDay(7 * weeks);
    _checked.clear();
    _notify();
  }

  Future<void> load() async {
    if (_disposed || loading || saving) return;
    loading = true;
    error = null;
    _notify();
    try {
      _items = await _repository.getAll();
    } on ApiException catch (failure) {
      error = failure;
    } finally {
      loading = false;
      _notify();
    }
  }

  Future<PlannedMeal> refreshMeal(String id) => _repository.getById(id);

  Future<PlannedMeal?> save(PlannedMeal draft) async {
    if (loading || saving) return null;
    saving = true;
    _notify();
    try {
      final id = draft.id;
      final saved = id == null
          ? await _repository.create(draft)
          : await _repository.update(id, draft);
      _items = [..._items.where((entry) => entry.id != saved.id), saved];
      final savedWeek = startOfWeek(saved.day);
      if (weekStart != savedWeek) {
        weekStart = savedWeek;
        _checked.clear();
      }
      return saved;
    } finally {
      saving = false;
      _notify();
    }
  }

  Future<bool> delete(String id) async {
    if (loading || saving) return false;
    saving = true;
    _notify();
    try {
      await _repository.delete(id);
      _items = _items.where((item) => item.id != id).toList();
      return true;
    } finally {
      saving = false;
      _notify();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
