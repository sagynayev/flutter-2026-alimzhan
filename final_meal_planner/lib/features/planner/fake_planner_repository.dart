import '../../core/api/api_exception.dart';
import 'planned_meal.dart';
import 'planner_repository.dart';

class FakePlannerRepository implements PlannerRepository {
  FakePlannerRepository({this.failure});
  ApiException? failure;
  final _plans = <String, PlannedMeal>{};
  int _nextId = 1;

  void _check() {
    if (failure case final error?) throw error;
  }

  @override
  Future<List<PlannedMeal>> getAll() async {
    _check();
    return List.unmodifiable(_plans.values);
  }

  @override
  Future<PlannedMeal> getById(String id) async {
    _check();
    return _plans[id] ?? (throw const NotFoundException());
  }

  @override
  Future<PlannedMeal> create(PlannedMeal draft) async {
    _check();
    final id = '${_nextId++}';
    return _plans[id] = draft.copyWith(id: id);
  }

  @override
  Future<PlannedMeal> update(String id, PlannedMeal draft) async {
    await getById(id);
    return _plans[id] = draft.copyWith(id: id);
  }

  @override
  Future<void> delete(String id) async {
    await getById(id);
    _plans.remove(id);
  }
}
