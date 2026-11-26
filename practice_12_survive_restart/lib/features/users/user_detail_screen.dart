import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/storage/secure_store.dart';
import 'user.dart';

class UserDetailScreen extends StatelessWidget {
  const UserDetailScreen({super.key, required this.user});
  final User user;

  Future<void> _open(BuildContext context, Uri uri) async {
    try {
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
    } on PlatformException {
      // No handler or native launch failure gets the same user-facing message.
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No app available to open this link.')),
      );
    }
  }

  Future<void> _copyToken(BuildContext context) async {
    try {
      final token = await context.read<SecureStore>().readToken();
      if (token == null || !context.mounted) return;
      await Clipboard.setData(ClipboardData(text: token));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Demo token copied (debug only)')),
        );
      }
    } on PlatformException {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not copy the token.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final website = user.website;
    final websiteUri = website == null || website.isEmpty
        ? null
        : Uri.tryParse(
            website.startsWith('https://') ? website : 'https://$website',
          );
    return Scaffold(
      appBar: AppBar(title: Text(user.name)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            title: Text(user.username),
            subtitle: Text('ID: ${user.id}'),
          ),
          ListTile(
            title: Text(user.email),
            subtitle: const Text('Email'),
            onTap: () =>
                _open(context, Uri(scheme: 'mailto', path: user.email)),
          ),
          ListTile(
            title: Text(user.phone),
            subtitle: const Text('Phone'),
            onTap: user.phoneDigits.isEmpty
                ? null
                : () => _open(
                    context,
                    Uri(scheme: 'tel', path: user.phoneDigits),
                  ),
          ),
          ListTile(
            title: Text(website ?? '—'),
            subtitle: const Text('Website'),
            onTap: websiteUri == null ? null : () => _open(context, websiteUri),
          ),
          ListTile(
            title: Text('${user.address.street}, ${user.address.suite}'),
            subtitle: Text('${user.address.city}, ${user.address.zipcode}'),
          ),
          ListTile(
            title: Text('${user.address.geo.lat}, ${user.address.geo.lng}'),
            subtitle: const Text('Coordinates'),
          ),
          ListTile(
            title: Text(user.company.name),
            subtitle: Text('${user.company.catchPhrase}\n${user.companyBs}'),
          ),
          if (kDebugMode)
            TextButton(
              onPressed: () => _copyToken(context),
              child: const Text('Copy token'),
            ),
        ],
      ),
    );
  }
}
