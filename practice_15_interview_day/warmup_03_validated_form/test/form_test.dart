import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_03_validated_form/main.dart';

void main() {
  testWidgets('rejects invalid and accepts valid values', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ContactForm()));
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Enter a valid email'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Alimzhan');
    await tester.enterText(
      find.byType(TextFormField).last,
      'alimzhan@example.com',
    );
    await tester.tap(find.text('Save'));
    await tester.pump();
    expect(find.text('Valid form'), findsOneWidget);
  });
}
