import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/ui/status_view.dart';
import '../recipes/recipes_model.dart';
import 'planner_model.dart';

class ShoppingScreen extends StatelessWidget {
  const ShoppingScreen({super.key, required this.onPlan});
  final VoidCallback onPlan;

  @override
  Widget build(BuildContext context) {
    final model = context.watch<PlannerModel>();
    // A recipe loaded on another screen may provide the current ingredient list.
    context.watch<RecipesModel>();
    final items = model.shopping;
    if (model.loading || model.error != null || items.isEmpty) {
      return StatusView(
        loading: model.loading,
        error: model.error,
        emptyText: 'Plan a meal to get a shopping list for this week.',
        actionText: 'Open weekly plan',
        onAction: () =>
            model.error == null ? onPlan() : unawaited(model.load()),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          'Ingredients for this week',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 6),
        const Text('Amounts are shown as written in each recipe.'),
        const SizedBox(height: 12),
        for (final item in items)
          CheckboxListTile(
            key: ValueKey(item.label),
            title: Text(item.label),
            subtitle: Text(
              item.measures.where((measure) => measure.isNotEmpty).join(' + '),
            ),
            value: model.checked(item.label),
            onChanged: (_) =>
                context.read<PlannerModel>().toggleShopping(item.label),
          ),
      ],
    );
  }
}
