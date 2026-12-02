import 'package:flutter/material.dart';

void main() => runApp(const MaterialApp(home: ContactForm()));

class ContactData {
  const ContactData(this.name, this.email);
  final String name;
  final String email;
}

class ContactForm extends StatefulWidget {
  const ContactForm({super.key});
  @override
  State<ContactForm> createState() => _ContactFormState();
}

class _ContactFormState extends State<ContactForm> {
  final key = GlobalKey<FormState>();
  final name = TextEditingController();
  final email = TextEditingController();
  @override
  void dispose() {
    name.dispose();
    email.dispose();
    super.dispose();
  }

  void submit() {
    if (!key.currentState!.validate()) return;
    Navigator.maybePop(
      context,
      ContactData(name.text.trim(), email.text.trim()),
    );
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Valid form')));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Contact form')),
    body: Form(
      key: key,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextFormField(
              controller: name,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (v) => v == null || v.trim().length < 2
                  ? 'Enter at least 2 characters'
                  : null,
            ),
            TextFormField(
              controller: email,
              decoration: const InputDecoration(labelText: 'Email'),
              validator: (v) =>
                  v != null && v.contains('@') ? null : 'Enter a valid email',
            ),
            const SizedBox(height: 20),
            FilledButton(onPressed: submit, child: const Text('Save')),
          ],
        ),
      ),
    ),
  );
}
