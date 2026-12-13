import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/ui/app_routes.dart';
import '../../core/ui/status_view.dart';
import 'recipe_detail_screen.dart';
import 'recipes_model.dart';

class RecipesScreen extends StatefulWidget {
  const RecipesScreen({super.key, required this.onPlan});
  final VoidCallback onPlan;

  @override
  State<RecipesScreen> createState() => _RecipesScreenState();
}

class _RecipesScreenState extends State<RecipesScreen> {
  final _input = TextEditingController();
  Timer? _debounce;

  @override
  void initState() {
    super.initState();
    _input.text = context.read<RecipesModel>().query;
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _input.dispose();
    super.dispose();
  }

  void _typing(String term) {
    _debounce?.cancel();
    if (term.trim().length < 2) return;
    _debounce = Timer(const Duration(milliseconds: 450), () {
      unawaited(context.read<RecipesModel>().search(term));
    });
  }

  void _search(String term) {
    _debounce?.cancel();
    if (term.trim().isEmpty) return;
    _input.text = term;
    FocusManager.instance.primaryFocus?.unfocus();
    unawaited(context.read<RecipesModel>().search(term));
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<RecipesModel>();
    return Column(
      children: [
        _searchField(model.loading),
        _suggestions(model.loading),
        if (model.stale)
          ListTile(
            leading: const Icon(Icons.cloud_off),
            title: const Text('Offline · showing saved results'),
            trailing: TextButton(
              onPressed: model.loading ? null : () => unawaited(model.retry()),
              child: const Text('Retry'),
            ),
          ),
        Expanded(child: _results(model)),
      ],
    );
  }

  Widget _searchField(bool loading) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
    child: TextField(
      controller: _input,
      onChanged: _typing,
      onSubmitted: loading ? null : _search,
      onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
      textInputAction: TextInputAction.search,
      decoration: InputDecoration(
        labelText: 'Search by one ingredient in English',
        hintText: 'e.g. chicken breast',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: loading
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox.square(
                  dimension: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : IconButton(
                tooltip: 'Search',
                onPressed: () => _search(_input.text),
                icon: const Icon(Icons.arrow_forward),
              ),
      ),
    ),
  );

  Widget _suggestions(bool loading) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    child: Align(
      alignment: Alignment.centerLeft,
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final term in ['Chicken breast', 'Tomato', 'Rice'])
            ActionChip(
              label: Text(term),
              onPressed: loading ? null : () => _search(term),
            ),
        ],
      ),
    ),
  );

  Widget _results(RecipesModel model) {
    if (model.loading || model.error != null || model.items.isEmpty) {
      return StatusView(
        loading: model.loading,
        error: model.error,
        emptyText: 'No recipes found for “${model.query}”.',
        actionText: 'Try chicken breast',
        onAction: () => model.error == null
            ? _search('chicken breast')
            : unawaited(model.retry()),
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 900
            ? 3
            : (constraints.maxWidth >= 600 ? 2 : 1);
        return RefreshIndicator(
          onRefresh: model.retry,
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            physics: const AlwaysScrollableScrollPhysics(),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              mainAxisExtent:
                  145 *
                  MediaQuery.textScalerOf(context).scale(1).clamp(1.0, 2.0),
            ),
            itemCount: model.items.length,
            itemBuilder: (context, index) {
              final recipe = model.items[index];
              return Card(
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: const Icon(Icons.ramen_dining, size: 28),
                  title: Text(
                    recipe.name,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  subtitle: Text(
                    recipe.category.isEmpty ? 'View recipe' : recipe.category,
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => unawaited(
                    Navigator.of(context).push<void>(
                      MaterialPageRoute(
                        settings: const RouteSettings(name: AppRoutes.recipe),
                        builder: (_) => RecipeDetailScreen(
                          summary: recipe,
                          onPlan: widget.onPlan,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
