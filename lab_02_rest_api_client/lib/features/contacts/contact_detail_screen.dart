import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'contact_form_screen.dart';
import 'contacts_model.dart';

class ContactDetailScreen extends StatelessWidget {
  const ContactDetailScreen({super.key, required this.contactId});
  final String contactId;
  @override
  Widget build(BuildContext context) {
    final model = context.watch<ContactsModel>();
    final contact = model.items.firstWhere((item) => item.id == contactId);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contact details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.push<void>(
              context,
              MaterialPageRoute(
                builder: (_) => ContactFormScreen(contact: contact),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final yes =
                  await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => AlertDialog(
                      title: const Text('Delete contact?'),
                      content: Text(contact.name),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext, false),
                          child: const Text('Cancel'),
                        ),
                        FilledButton(
                          onPressed: () => Navigator.pop(dialogContext, true),
                          child: const Text('Delete'),
                        ),
                      ],
                    ),
                  ) ??
                  false;
              if (yes && context.mounted) {
                await model.remove(contact.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(contact.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.email),
            title: Text(contact.email),
          ),
          ListTile(
            leading: const Icon(Icons.phone),
            title: Text(contact.phone),
          ),
          ListTile(
            leading: const Icon(Icons.business),
            title: Text(contact.company),
          ),
          ListTile(
            leading: const Icon(Icons.location_city),
            title: Text(contact.city),
          ),
          ListTile(
            leading: const Icon(Icons.notes),
            title: Text(contact.notes.isEmpty ? 'No notes' : contact.notes),
          ),
        ],
      ),
    );
  }
}
