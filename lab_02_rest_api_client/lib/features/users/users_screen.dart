import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../profile/profile_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import '../contacts/contacts_screen.dart';
import 'new_user_screen.dart';
import 'users_model.dart';
import 'widgets/filter_strip.dart';
import 'widgets/message_view.dart';
import 'widgets/offline_banner.dart';
import 'widgets/user_list.dart';
import 'widgets/users_header.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  Widget _body(UsersModel model, String? city) {
    if (model.loading && model.items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    final filtered = model.items
        .where((user) => city == null || user.address.city == city)
        .toList();
    return switch (model.error) {
      null => UserList(filtered),
      NoConnectionException() => MessageView(
        'No connection',
        onRetry: model.load,
      ),
      ServerException(:final status) => MessageView(
        'Server error: $status',
        onRetry: model.load,
      ),
      NotFoundException() => const MessageView('Users not found'),
      UnauthorizedException() => const MessageView('Authorization required'),
      BadResponseException() => const MessageView('Unexpected server response'),
    };
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().cityFilter;
    return Scaffold(
      appBar: AppBar(
        title: const UsersHeader(),
        actions: [
          IconButton(
            tooltip: 'My contacts',
            icon: const Icon(Icons.contact_page),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const ContactsScreen()),
            ),
          ),
          IconButton(
            tooltip: 'My profile',
            icon: const Icon(Icons.account_circle),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
          IconButton(
            tooltip: 'Reload',
            onPressed: model.loading || model.saving ? null : model.load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          if (model.loading && model.items.isNotEmpty)
            const LinearProgressIndicator(),
          if (model.fromCache) OfflineBanner(onRetry: model.load),
          FilterStrip(city: city),
          Expanded(
            child: RefreshIndicator(
              onRefresh: model.load,
              child: _body(model, city),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New user',
        onPressed: model.loading
            ? null
            : () => Navigator.of(context).push<void>(
                MaterialPageRoute(builder: (_) => const NewUserScreen()),
              ),
        child: const Icon(Icons.person_add),
      ),
    );
  }
}
