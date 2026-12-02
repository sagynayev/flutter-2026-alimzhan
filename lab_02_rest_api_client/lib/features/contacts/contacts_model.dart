import 'package:flutter/foundation.dart';

import 'contact.dart';
import 'contact_repository.dart';

class ContactsModel extends ChangeNotifier {
  ContactsModel(this._repository);
  final ContactRepository _repository;
  final List<Contact> _items = [];
  List<Contact> get items => List.unmodifiable(_items);
  bool loading = false;
  Object? error;

  Future<void> load() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      _items
        ..clear()
        ..addAll(await _repository.getAll());
    } catch (value) {
      error = value;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<Contact> save(Contact contact) async {
    final saved = contact.id.isEmpty
        ? await _repository.create(contact)
        : await _repository.update(contact);
    final index = _items.indexWhere((item) => item.id == saved.id);
    if (index < 0) {
      _items.add(saved);
    } else {
      _items[index] = saved;
    }
    notifyListeners();
    return saved;
  }

  Future<void> remove(String id) async {
    await _repository.delete(id);
    _items.removeWhere((item) => item.id == id);
    notifyListeners();
  }
}
