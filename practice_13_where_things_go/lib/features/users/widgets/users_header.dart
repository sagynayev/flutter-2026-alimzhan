import 'package:flutter/material.dart';

class UsersHeader extends StatelessWidget {
  const UsersHeader({super.key});

  @override
  Widget build(BuildContext context) => const Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text('Users'),
      Text('Sagynayev Alimzhan', style: TextStyle(fontSize: 13)),
    ],
  );
}
