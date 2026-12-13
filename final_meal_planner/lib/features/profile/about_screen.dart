import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});
  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About Meal Week')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        FutureBuilder<PackageInfo>(
          future: _info,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const LinearProgressIndicator();
            }
            if (snapshot.data case final info?) {
              return ListTile(
                title: Text('Version ${info.version} (${info.buildNumber})'),
                trailing: TextButton(
                  onPressed: () => showLicensePage(
                    context: context,
                    applicationName: 'Meal Week',
                    applicationVersion: info.version,
                  ),
                  child: const Text('Licences'),
                ),
              );
            }
            return ListTile(
              title: const Text('Could not load version'),
              trailing: TextButton(
                onPressed: () =>
                    setState(() => _info = PackageInfo.fromPlatform()),
                child: const Text('Retry'),
              ),
            );
          },
        ),
        const ListTile(
          title: Text('Build'),
          subtitle: Text(
            kReleaseMode
                ? 'Release'
                : kProfileMode
                ? 'Profile'
                : 'Debug',
          ),
        ),
        const ListTile(title: Text('Environment'), subtitle: Text(Env.name)),
        const ListTile(
          title: Text('Data mode'),
          subtitle: Text(Env.useFakes ? 'Offline demo' : 'Live API'),
        ),
        const ListTile(
          title: Text('Catalogue'),
          subtitle: Text(Env.recipeBase),
        ),
        const ListTile(
          title: Text('Plan backend'),
          subtitle: Text(Env.planBase),
        ),
      ],
    ),
  );
}
