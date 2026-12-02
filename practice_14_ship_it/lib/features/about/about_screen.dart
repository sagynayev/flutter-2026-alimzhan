import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../core/env.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  late final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  String get _mode => kReleaseMode
      ? 'release'
      : kProfileMode
      ? 'profile'
      : 'debug';

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('About')),
    body: FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info == null) {
          return const Center(child: CircularProgressIndicator());
        }
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const CircleAvatar(radius: 42, child: Icon(Icons.people, size: 42)),
            const SizedBox(height: 16),
            const Text(
              'Users',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24),
            ),
            ListTile(
              title: Text('Version ${info.version} (${info.buildNumber})'),
              subtitle: Text('$_mode · ${Env.name} · ${Env.host}'),
            ),
            ListTile(
              leading: const Icon(Icons.description),
              title: const Text('Open-source licences'),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Users',
                applicationVersion: '${info.version} (${info.buildNumber})',
              ),
            ),
          ],
        );
      },
    ),
  );
}
