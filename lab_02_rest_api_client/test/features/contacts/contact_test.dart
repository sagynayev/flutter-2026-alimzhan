import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02_rest_api_client/features/contacts/contact.dart';

void main() {
  const json = {
    'id': 'server-7',
    'name': 'Alim',
    'email': 'a@b.kz',
    'phone': '123',
    'company': 'KBTU',
    'city': 'Almaty',
    'notes': 'Course',
  };
  test('parses all seven contact fields', () {
    final contact = Contact.fromJson(json);
    expect(contact.id, 'server-7');
    expect(contact.company, 'KBTU');
  });
  test(
    'round-trips to JSON',
    () => expect(Contact.fromJson(json).toJson(), json),
  );
}
