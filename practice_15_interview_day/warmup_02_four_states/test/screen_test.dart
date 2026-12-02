import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_02_four_states/main.dart';

void main() {
  testWidgets('can show empty and error states', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: FourStatesScreen()));
    await tester.tap(find.text('empty'));
    await tester.pump();
    expect(find.text('Nothing here yet'), findsOneWidget);
    await tester.tap(find.text('error'));
    await tester.pump();
    expect(find.text('Retry'), findsOneWidget);
  });
}
