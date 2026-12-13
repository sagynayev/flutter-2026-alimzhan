import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/api/api_exception.dart';
import '../../core/ui/app_routes.dart';
import '../../core/ui/status_view.dart';
import '../planner/plan_form_screen.dart';
import '../planner/planned_meal.dart';
import 'recipe.dart';
import 'recipes_model.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.summary,
    required this.onPlan,
  });
  final Recipe summary;
  final VoidCallback onPlan;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Future<Recipe> _detail;

  @override
  void initState() {
    super.initState();
    _detail = context.read<RecipesModel>().detail(widget.summary.id);
  }

  void _retry() => setState(
    () => _detail = context.read<RecipesModel>().detail(widget.summary.id),
  );

  Future<void> _add(Recipe recipe) async {
    final saved = await Navigator.of(context).push<PlannedMeal>(
      MaterialPageRoute(
        settings: const RouteSettings(name: AppRoutes.planForm),
        builder: (_) => PlanFormScreen(recipe: recipe),
      ),
    );
    if (!mounted || saved == null) return;
    widget.onPlan();
    Navigator.pop(context);
  }

  Future<void> _openSource(Recipe recipe) async {
    final source = Uri.tryParse(recipe.source ?? '');
    final uri =
        source != null && source.scheme == 'https' && source.hasAuthority
        ? source
        : Uri.https('www.themealdb.com', '/meal/${recipe.id}');
    bool opened;
    try {
      opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } on Exception {
      opened = false;
    }
    if (mounted && !opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the recipe link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(widget.summary.name)),
    body: FutureBuilder<Recipe>(
      future: _detail,
      builder: (context, snapshot) {
        final recipe = snapshot.data;
        if (recipe != null) return _content(recipe);
        return StatusView(
          loading: snapshot.connectionState == ConnectionState.waiting,
          error: snapshot.error is ApiException
              ? snapshot.error as ApiException
              : const BadResponseException(),
          emptyText: 'Recipe unavailable.',
          actionText: 'Retry',
          onAction: _retry,
        );
      },
    ),
  );

  Widget _content(Recipe recipe) => ListView(
    padding: const EdgeInsets.all(20),
    children: [
      if (recipe.thumbnail case final image? when image.isNotEmpty)
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Image.network(
            image,
            height: 230,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => const SizedBox.shrink(),
          ),
        ),
      if (recipe.category.isNotEmpty)
        Text(recipe.category, style: Theme.of(context).textTheme.labelLarge),
      const SizedBox(height: 8),
      FilledButton.icon(
        onPressed: () => _add(recipe),
        icon: const Icon(Icons.calendar_month),
        label: const Text('Add to my plan'),
      ),
      const SizedBox(height: 16),
      Text('Ingredients', style: Theme.of(context).textTheme.titleLarge),
      for (final ingredient in recipe.ingredients)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(ingredient.name),
          subtitle: Text(ingredient.measure),
        ),
      const SizedBox(height: 16),
      Text('Method', style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 8),
      SelectableText(recipe.instructions),
      const SizedBox(height: 12),
      OutlinedButton.icon(
        onPressed: () => _openSource(recipe),
        icon: const Icon(Icons.open_in_new),
        label: const Text('Open recipe source'),
      ),
    ],
  );
}
