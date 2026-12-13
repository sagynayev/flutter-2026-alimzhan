import '../../core/api/api_client.dart';
import 'planned_meal.dart';

abstract interface class PlannerRepository {
  Future<List<PlannedMeal>> getAll();
  Future<PlannedMeal> getById(String id);
  Future<PlannedMeal> create(PlannedMeal draft);
  Future<PlannedMeal> update(String id, PlannedMeal draft);
  Future<void> delete(String id);
}

class HttpPlannerRepository implements PlannerRepository {
  const HttpPlannerRepository(this._api);
  final ApiClient _api;

  void close() => _api.close();

  String _path(String id) => 'plans/${Uri.encodeComponent(id)}';

  PlannedMeal _decode(Object? value) {
    try {
      if (value is! Map<String, Object?>) {
        throw const FormatException('plan item');
      }
      final plan = PlannedMeal.fromJson(value);
      if (plan.id == null) throw const FormatException('id');
      return plan;
    } on FormatException catch (error) {
      throw ApiClient.invalidField('plans', error.message);
    }
  }

  @override
  Future<List<PlannedMeal>> getAll() async {
    final response = await _api.request('GET', 'plans');
    if (response is! List) throw ApiClient.invalidField('plans', 'list');
    return List.unmodifiable(response.map(_decode));
  }

  @override
  Future<PlannedMeal> getById(String id) async =>
      _decode(await _api.request('GET', _path(id)));

  @override
  Future<PlannedMeal> create(PlannedMeal draft) async => _decode(
    await _api.request('POST', 'plans', body: draft.toJson(), expected: {201}),
  );

  @override
  Future<PlannedMeal> update(String id, PlannedMeal draft) async =>
      _decode(await _api.request('PUT', _path(id), body: draft.toJson()));

  @override
  Future<void> delete(String id) async {
    await _api.request('DELETE', _path(id), expected: {200, 204});
  }
}
