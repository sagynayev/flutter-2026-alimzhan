import 'package:flutter/material.dart';

import '../user.dart';
import 'empty_view.dart';
import 'user_tile.dart';

class UserList extends StatelessWidget {
  const UserList(this.items, {super.key});
  final List<User> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const EmptyView();
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(),
      itemCount: items.length,
      separatorBuilder: (_, _) => const Divider(height: 1),
      itemBuilder: (_, index) => UserTile(user: items[index]),
    );
  }
}
