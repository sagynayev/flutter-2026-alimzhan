import 'package:flutter/material.dart';

import 'message_view.dart';

class EmptyView extends StatelessWidget {
  const EmptyView({super.key});

  @override
  Widget build(BuildContext context) => const MessageView('No users yet');
}
