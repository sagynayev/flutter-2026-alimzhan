import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'contact_detail_screen.dart';
import 'contact_form_screen.dart';
import 'contacts_model.dart';

class ContactsScreen extends StatelessWidget {
  const ContactsScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final model = context.watch<ContactsModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('My contacts')),
      body: switch ((model.loading, model.error, model.items.isEmpty)) {
        (true, _, true) => const Center(child: CircularProgressIndicator()),
        (_, final error?, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Could not load contacts: $error'),
              FilledButton(onPressed: model.load, child: const Text('Retry')),
            ],
          ),
        ),
        (_, _, true) => const Center(child: Text('No contacts yet')),
        _ => RefreshIndicator(
          onRefresh: model.load,
          child: ListView.builder(
            itemCount: model.items.length,
            itemBuilder: (context, index) {
              final item = model.items[index];
              return ListTile(
                leading: CircleAvatar(child: Text(item.name[0])),
                title: Text(item.name),
                subtitle: Text('${item.company} · ${item.city}'),
                onTap: () => Navigator.push<void>(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ContactDetailScreen(contactId: item.id),
                  ),
                ),
              );
            },
          ),
        ),
      },
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push<void>(
          context,
          MaterialPageRoute(builder: (_) => const ContactFormScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }
}
