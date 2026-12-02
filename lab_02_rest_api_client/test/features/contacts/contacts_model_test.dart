import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02_rest_api_client/features/contacts/contact.dart';
import 'package:lab_02_rest_api_client/features/contacts/contacts_model.dart';
import 'package:lab_02_rest_api_client/features/contacts/fake_contact_repository.dart';

void main() {
  late ContactsModel model;
  setUp(
    () => model = ContactsModel(FakeContactRepository(delay: Duration.zero)),
  );
  test('loads deterministic contacts', () async {
    await model.load();
    expect(model.items, hasLength(2));
    expect(model.loading, isFalse);
  });
  test('creates a contact with server id', () async {
    await model.load();
    final saved = await model.save(
      const Contact(
        id: '',
        name: 'New Person',
        email: 'new@test.kz',
        phone: '777',
        company: 'Lab',
        city: 'Taraz',
        notes: 'note',
      ),
    );
    expect(saved.id, '3');
    expect(model.items, hasLength(3));
  });
  test('updates an existing contact', () async {
    await model.load();
    await model.save(model.items.first.copyWith(city: 'Shymkent'));
    expect(model.items.first.city, 'Shymkent');
  });
  test('deletes an existing contact', () async {
    await model.load();
    await model.remove('1');
    expect(model.items.any((item) => item.id == '1'), isFalse);
  });
}
