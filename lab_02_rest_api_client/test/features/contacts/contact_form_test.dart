import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_02_rest_api_client/features/contacts/contact_form_screen.dart';
import 'package:lab_02_rest_api_client/features/contacts/contacts_model.dart';
import 'package:lab_02_rest_api_client/features/contacts/fake_contact_repository.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('contact form validates required fields', (tester) async {
    final model = ContactsModel(FakeContactRepository(delay: Duration.zero));
    addTearDown(model.dispose);
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: model,
        child: const MaterialApp(home: ContactFormScreen()),
      ),
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Name is required'), findsOneWidget);
    expect(find.text('Email is required'), findsOneWidget);
  });
}
