import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'contact.dart';
import 'contacts_model.dart';

class ContactFormScreen extends StatefulWidget {
  const ContactFormScreen({super.key, this.contact});
  final Contact? contact;
  @override
  State<ContactFormScreen> createState() => _ContactFormScreenState();
}

class _ContactFormScreenState extends State<ContactFormScreen> {
  final _key = GlobalKey<FormState>();
  late final List<TextEditingController> _fields;
  bool _saving = false;
  @override
  void initState() {
    super.initState();
    final c = widget.contact;
    _fields = [
      c?.name,
      c?.email,
      c?.phone,
      c?.company,
      c?.city,
      c?.notes,
    ].map((value) => TextEditingController(text: value ?? '')).toList();
  }

  @override
  void dispose() {
    for (final field in _fields) {
      field.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate() || _saving) {
      return;
    }
    setState(() => _saving = true);
    try {
      await context.read<ContactsModel>().save(
        Contact(
          id: widget.contact?.id ?? '',
          name: _fields[0].text.trim(),
          email: _fields[1].text.trim(),
          phone: _fields[2].text.trim(),
          company: _fields[3].text.trim(),
          city: _fields[4].text.trim(),
          notes: _fields[5].text.trim(),
        ),
      );
      if (mounted) {
        Navigator.pop(context);
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Could not save: $error')));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    const labels = ['Name', 'Email', 'Phone', 'Company', 'City', 'Notes'];
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.contact == null ? 'New contact' : 'Edit contact'),
      ),
      body: Form(
        key: _key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            for (var i = 0; i < labels.length; i++)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextFormField(
                  controller: _fields[i],
                  decoration: InputDecoration(
                    labelText: labels[i],
                    border: const OutlineInputBorder(),
                  ),
                  validator: i == 5
                      ? null
                      : (value) {
                          if (value == null || value.trim().isEmpty) {
                            return '${labels[i]} is required';
                          }
                          if (i == 1 && !value.contains('@')) {
                            return 'Enter a valid email';
                          }
                          return null;
                        },
                ),
              ),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: Text(_saving ? 'Saving...' : 'Save'),
            ),
          ],
        ),
      ),
    );
  }
}
