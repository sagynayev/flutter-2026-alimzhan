import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/ui/app_routes.dart';
import '../../core/ui/status_view.dart';
import 'plan_detail_screen.dart';
import 'planned_meal.dart';
import 'planner_model.dart';

class PlannerScreen extends StatelessWidget {
  const PlannerScreen({super.key, required this.onRecipes});
  final VoidCallback onRecipes;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<PlannerModel>();
    final dates = MaterialLocalizations.of(context);
    return Column(
      children: [
        Row(
          children: [
            IconButton(
              tooltip: 'Previous week',
              onPressed: model.loading ? null : () => model.moveWeek(-1),
              icon: const Icon(Icons.chevron_left),
            ),
            Expanded(
              child: Text(
                '${dates.formatShortDate(model.weekStart)} – ${dates.formatShortDate(model.weekDay(6))}',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton(
              tooltip: 'Next week',
              onPressed: model.loading ? null : () => model.moveWeek(1),
              icon: const Icon(Icons.chevron_right),
            ),
          ],
        ),
        if (model.saving) const LinearProgressIndicator(),
        Expanded(child: _week(context, model)),
      ],
    );
  }

  Widget _week(BuildContext context, PlannerModel model) {
    final days = model.daysWithMeals;
    if (model.loading || model.error != null || days.isEmpty) {
      return StatusView(
        loading: model.loading,
        error: model.error,
        emptyText: 'Nothing planned for this week.',
        actionText: 'Find recipes',
        onAction: () =>
            model.error == null ? onRecipes() : unawaited(model.load()),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final wide = width >= 600;
        return RefreshIndicator(
          onRefresh: model.load,
          child: ListView(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final day in days.entries)
                    SizedBox(
                      width: wide ? (width - 44) / 2 : width - 32,
                      child: _dayCard(context, model, day.key, day.value),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _dayCard(
    BuildContext context,
    PlannerModel model,
    DateTime day,
    List<PlannedMeal> meals,
  ) => Card(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          child: Text(
            MaterialLocalizations.of(context).formatFullDate(day),
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        for (final meal in meals)
          ListTile(
            leading: Icon(
              meal.cooked
                  ? Icons.check_circle_outline
                  : Icons.restaurant_outlined,
            ),
            title: Text(model.recipeFor(meal).name),
            subtitle: Text('${meal.slot.label} · ${meal.servings} servings'),
            onTap: model.saving || meal.id == null
                ? null
                : () => Navigator.of(context).push<void>(
                    MaterialPageRoute(
                      settings: const RouteSettings(name: AppRoutes.planDetail),
                      builder: (_) => PlanDetailScreen(initial: meal),
                    ),
                  ),
          ),
      ],
    ),
  );
}
