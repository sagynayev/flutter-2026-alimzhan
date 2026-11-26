import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import 'users_model.dart';
import 'user.dart';
import 'user_detail_screen.dart';
import 'new_user_screen.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import '../profile/profile_screen.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<UsersModel>();
    final city = context.watch<SettingsModel>().cityFilter;
    final filtered = model.items
        .where((u) => city == null || u.address.city == city)
        .toList();
    final Widget body;
    if (model.loading && model.items.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else {
      body = switch (model.error) {
        null => UserList(filtered),
        NoConnectionException() => MessageView(
          'Offline — no saved data',
          onRetry: model.load,
        ),
        ServerException(:final status) => MessageView(
          'Server error: $status',
          onRetry: model.load,
        ),
        NotFoundException() => const MessageView('Users not found'),
        UnauthorizedException() => const MessageView('Authorization required'),
        BadResponseException() => const MessageView(
          'Unexpected server response. Please report this problem.',
        ),
      };
    }
    return Scaffold(
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Users'),
            Text('Sagynayev Alimzhan', style: TextStyle(fontSize: 13)),
          ],
        ),
        actions: [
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
          if (model.fromCache)
            MaterialBanner(
              content: const Text('Saved data · no connection'),
              actions: [
                TextButton(
                  onPressed: model.loading ? null : model.load,
                  child: const Text('Retry'),
                ),
              ],
            ),
          if (city != null)
            Padding(
              padding: const EdgeInsets.all(8),
              child: Text('City: $city'),
            ),
          Expanded(
            child: RefreshIndicator(onRefresh: model.load, child: body),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        tooltip: 'New user',
        onPressed: model.loading
            ? null
            : () async {
                await Navigator.of(context).push<void>(
                  MaterialPageRoute(builder: (_) => const NewUserScreen()),
                );
              },
        child: const Icon(Icons.person_add),
      ),
    );
  }
}

class MessageView extends StatelessWidget {
  const MessageView(this.message, {super.key, this.onRetry});
  final String message;
  final Future<void> Function()? onRetry;
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) => ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        SizedBox(height: constraints.maxHeight * 0.32),
        Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
        if (onRetry != null)
          Center(
            child: FilledButton(onPressed: onRetry, child: const Text('Retry')),
          ),
      ],
    ),
  );
}

class UserList extends StatelessWidget {
  const UserList(this.items, {super.key});
  final List<User> items;
  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const MessageView('No users yet');
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final user = items[index];
        return ListTile(
          title: Text(user.name),
          subtitle: Text('${user.email}\n${user.address.city}'),
          isThreeLine: true,
          onTap: () async {
            await Navigator.of(context).push<void>(
              MaterialPageRoute(builder: (_) => UserDetailScreen(user: user)),
            );
          },
        );
      },
    );
  }
}
