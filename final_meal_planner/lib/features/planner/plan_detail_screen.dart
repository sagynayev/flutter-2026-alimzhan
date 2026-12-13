import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/api_error_text.dart';
import '../../core/ui/app_routes.dart';
import '../../core/ui/status_view.dart';
import '../profile/photo_screen.dart';
import 'plan_form_screen.dart';
import 'planned_meal.dart';
import 'planner_model.dart';

class PlanDetailScreen extends StatefulWidget {
  const PlanDetailScreen({super.key, required this.initial});
  final PlannedMeal initial;

  @override
  State<PlanDetailScreen> createState() => _PlanDetailScreenState();
}

class _PlanDetailScreenState extends State<PlanDetailScreen> {
  late PlannedMeal _meal = widget.initial;
  bool _loading = true;
  ApiException? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_refresh());
  }

  Future<void> _refresh() async {
    final id = _meal.id;
    if (id == null) return;
    if (!_loading) {
      setState(() {
        _loading = true;
        _error = null;
      });
    }
    try {
      final current = await context.read<PlannerModel>().refreshMeal(id);
      if (mounted) _meal = current;
    } on ApiException catch (error) {
      if (mounted) _error = error;
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _edit() async {
    final result = await Navigator.push<PlannedMeal>(
      context,
      MaterialPageRoute(
        settings: const RouteSettings(name: AppRoutes.planForm),
        builder: (_) => PlanFormScreen(recipe: _meal.recipe, original: _meal),
      ),
    );
    if (mounted && result != null) setState(() => _meal = result);
  }

  Future<void> _delete() async {
    final id = _meal.id;
    if (id == null) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Remove this planned meal?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    try {
      final removed = await context.read<PlannerModel>().delete(id);
      if (mounted && removed) Navigator.pop(context);
    } on ApiException catch (failure) {
      _message(failure);
    }
  }

  Future<void> _markCooked() async {
    try {
      final result = await context.read<PlannerModel>().save(
        _meal.copyWith(cooked: !_meal.cooked),
      );
      if (mounted && result != null) setState(() => _meal = result);
    } on ApiException catch (failure) {
      _message(failure);
    }
  }

  void _message(ApiException error) {
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(apiErrorText(error))));
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<PlannerModel, bool>((model) => model.saving);
    return Scaffold(
      appBar: AppBar(title: const Text('Planned meal')),
      body: _loading || _error != null
          ? StatusView(
              loading: _loading,
              error: _error,
              emptyText: 'Meal unavailable.',
              actionText: 'Retry',
              onAction: () => unawaited(_refresh()),
            )
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Text(
                  _meal.recipe.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                Text(
                  MaterialLocalizations.of(context).formatFullDate(_meal.day),
                ),
                Text('${_meal.slot.label} · ${_meal.servings} servings'),
                if (_meal.notes.isNotEmpty) Text(_meal.notes),
                const SizedBox(height: 16),
                if (busy) const LinearProgressIndicator(),
                FilledButton(
                  onPressed: busy ? null : _markCooked,
                  child: Text(
                    _meal.cooked ? 'Mark as not cooked' : 'Mark as cooked',
                  ),
                ),
                OutlinedButton(
                  onPressed: busy ? null : _edit,
                  child: const Text('Edit date or servings'),
                ),
                OutlinedButton.icon(
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: const Text('Dish photo'),
                  onPressed: busy
                      ? null
                      : () => Navigator.of(context).push<void>(
                          MaterialPageRoute(
                            settings: const RouteSettings(
                              name: AppRoutes.photo,
                            ),
                            builder: (_) => PhotoScreen(
                              photoKey: 'meal-${_meal.id}',
                              title: 'Dish photo',
                            ),
                          ),
                        ),
                ),
                TextButton(
                  onPressed: busy ? null : _delete,
                  child: const Text('Remove meal'),
                ),
              ],
            ),
    );
  }
}
