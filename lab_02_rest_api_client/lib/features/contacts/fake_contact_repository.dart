import 'contact.dart';
import 'contact_repository.dart';

class FakeContactRepository implements ContactRepository {
  FakeContactRepository({this.delay = const Duration(milliseconds: 150)});
  final Duration delay;
  final List<Contact> _items = [
    const Contact(
      id: '1',
      name: 'Aruzhan Bek',
      email: 'aruzhan@example.com',
      phone: '+7 701 111 22 33',
      company: 'Qazaq Tech',
      city: 'Almaty',
      notes: 'Flutter meetup',
    ),
    const Contact(
      id: '2',
      name: 'Dias Omar',
      email: 'dias@example.com',
      phone: '+7 702 444 55 66',
      company: 'Steppe Lab',
      city: 'Astana',
      notes: 'Backend developer',
    ),
  ];
  int _nextId = 3;

  Future<void> _wait() => Future<void>.delayed(delay);

  @override
  Future<List<Contact>> getAll() async {
    await _wait();
    return List.unmodifiable(_items);
  }

  @override
  Future<Contact> create(Contact contact) async {
    await _wait();
    final created = contact.copyWith(id: '${_nextId++}');
    _items.add(created);
    return created;
  }

  @override
  Future<Contact> update(Contact contact) async {
    await _wait();
    final index = _items.indexWhere((item) => item.id == contact.id);
    if (index < 0) throw StateError('Contact not found');
    _items[index] = contact;
    return contact;
  }

  @override
  Future<void> delete(String id) async {
    await _wait();
    _items.removeWhere((item) => item.id == id);
  }
}
