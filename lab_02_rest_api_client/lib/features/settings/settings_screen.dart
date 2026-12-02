import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:provider/provider.dart';

import '../auth/auth_model.dart';
import '../about/about_screen.dart';
import '../users/users_model.dart';
import 'settings_model.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _saving = false;
  Future<void> _save(Future<void> Function() action) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await action();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save settings. Please retry.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _editHost(SettingsModel settings) async {
    final controller = TextEditingController(
      text: settings.developerHost ?? '',
    );
    final value = await showDialog<String?>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Developer: API host'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'jsonplaceholder.typicode.com',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, controller.text),
            child: const Text('Apply'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) await _save(() => settings.setDeveloperHost(value));
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsModel>();
    final cities = context
        .watch<UsersModel>()
        .items
        .map((u) => u.address.city)
        .where((city) => city.isNotEmpty)
        .toSet();
    final selected = settings.cityFilter;
    if (selected != null) cities.add(selected);
    final sorted = cities.toList()..sort();
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Dark mode'),
            value: settings.darkMode,
            onChanged: _saving ? null : (v) => _save(() => settings.setDark(v)),
          ),
          DropdownButtonFormField<String>(
            key: ValueKey(selected),
            initialValue: selected ?? '',
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'City filter'),
            items: [
              const DropdownMenuItem(value: '', child: Text('All cities')),
              for (final city in sorted)
                DropdownMenuItem(value: city, child: Text(city)),
            ],
            onChanged: _saving
                ? null
                : (v) => _save(() => settings.setCity(v == '' ? null : v)),
          ),
          if (kDebugMode)
            ListTile(
              leading: const Icon(Icons.dns),
              title: const Text('Developer: API host'),
              subtitle: Text(settings.developerHost ?? 'Build default'),
              onTap: _saving ? null : () => _editHost(settings),
            ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('About'),
            onTap: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const AboutScreen()),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton(
            onPressed: _saving
                ? null
                : () async {
                    final auth = context.read<AuthModel>();
                    await _save(() async {
                      await auth.logout();
                      if (context.mounted) {
                        Navigator.of(context).popUntil((r) => r.isFirst);
                      }
                    });
                  },
            child: const Text('Sign out'),
          ),
        ],
      ),
    );
  }
}
