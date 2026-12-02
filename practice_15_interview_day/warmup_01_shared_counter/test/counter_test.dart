import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_01_shared_counter/main.dart';

void main() {
  test('counter notifies and increments', () {
    final model = CounterModel();
    var notified = false;
    model.addListener(() => notified = true);
    model.increment();
    expect(model.value, 1);
    expect(notified, isTrue);
  });
}
