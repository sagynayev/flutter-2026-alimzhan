import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../core/ui/app_routes.dart';
import 'about_screen.dart';
import 'photo_screen.dart';
import 'profile_model.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    try {
      await action();
    } on Exception {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not save your changes.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<ProfileModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark theme'),
            value: model.dark,
            onChanged: (value) => _run(context, () => model.setDark(value)),
          ),
          ListTile(
            title: const Text('Default ingredient'),
            subtitle: Text(model.ingredient),
          ),
          _ingredientChoices(context, model),
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: const Text('Profile photo'),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                settings: const RouteSettings(name: AppRoutes.photo),
                builder: (_) => const PhotoScreen(
                  photoKey: 'profile',
                  title: 'Profile photo',
                ),
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About Meal Week'),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(
                settings: const RouteSettings(name: AppRoutes.about),
                builder: (_) => const AboutScreen(),
              ),
            ),
          ),
          if (model.busy) const LinearProgressIndicator(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Sign out'),
            enabled: !model.busy,
            onTap: () => _run(context, model.signOut),
          ),
        ],
      ),
    );
  }

  Widget _ingredientChoices(BuildContext context, ProfileModel model) =>
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Wrap(
          spacing: 8,
          children: [
            for (final term in ['chicken breast', 'tomato', 'rice'])
              ChoiceChip(
                label: Text(term),
                selected: term == model.ingredient,
                onSelected: (_) =>
                    _run(context, () => model.setIngredient(term)),
              ),
          ],
        ),
      );
}
