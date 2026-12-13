import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../features/planner/planner_model.dart';
import '../../features/planner/planner_screen.dart';
import '../../features/planner/shopping_screen.dart';
import '../../features/profile/settings_screen.dart';
import '../../features/recipes/recipes_screen.dart';
import 'app_routes.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selected = 0;
  void _showRecipes() => setState(() => _selected = 0);
  void _showPlan() => setState(() => _selected = 1);

  @override
  Widget build(BuildContext context) {
    final titles = ['Find recipes', 'Weekly plan', 'Shopping list'];
    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selected]),
        actions: [
          IconButton(
            tooltip: 'Profile & settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                settings: const RouteSettings(name: AppRoutes.settings),
                builder: (_) => const SettingsScreen(),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _selected,
        children: [
          RecipesScreen(onPlan: _showPlan),
          PlannerScreen(onRecipes: _showRecipes),
          ShoppingScreen(onPlan: _showPlan),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selected,
        onDestinationSelected: (index) => setState(() => _selected = index),
        destinations: [
          const NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            label: 'Recipes',
          ),
          NavigationDestination(
            icon: Selector<PlannerModel, int>(
              // Rebuild the badge only when the meal count for this week changes.
              selector: (_, model) => model.weekCount,
              builder: (_, count, _) => Badge(
                isLabelVisible: count > 0,
                label: Text('$count'),
                child: const Icon(Icons.calendar_month_outlined),
              ),
            ),
            label: 'Plan',
          ),
          const NavigationDestination(
            icon: Icon(Icons.shopping_basket_outlined),
            label: 'Shopping',
          ),
        ],
      ),
    );
  }
}
