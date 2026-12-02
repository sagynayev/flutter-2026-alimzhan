import 'package:flutter/material.dart';

import '../user.dart';
import '../user_detail_screen.dart';

class UserTile extends StatelessWidget {
  const UserTile({super.key, required this.user});
  final User user;

  @override
  Widget build(BuildContext context) => ListTile(
    title: Text(user.name),
    subtitle: Text('${user.email}\n${user.address.city}'),
    isThreeLine: true,
    onTap: () => Navigator.of(context).push<void>(
      MaterialPageRoute(builder: (_) => UserDetailScreen(user: user)),
    ),
  );
}
