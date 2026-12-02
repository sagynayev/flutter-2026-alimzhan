import 'package:flutter_test/flutter_test.dart';
import 'package:practice_13_architecture/core/api/api_exception.dart';
import 'package:practice_13_architecture/features/users/fake_user_repository.dart';
import 'package:practice_13_architecture/features/users/users_model.dart';

void main() {
  test('load exposes two fake users and clears loading', () async {
    final model = UsersModel(FakeUserRepository());

    await model.load();

    expect(model.items, hasLength(2));
    expect(model.loading, isFalse);
    expect(model.error, isNull);
    model.dispose();
  });

  test('NoConnection is stored as the model error', () async {
    final model = UsersModel(FakeUserRepository(fail: true));

    await model.load();

    expect(model.error, isA<NoConnectionException>());
    expect(model.loading, isFalse);
    model.dispose();
  });

  test('a second load is ignored while the first is running', () async {
    final repo = FakeUserRepository(delay: const Duration(milliseconds: 20));
    final model = UsersModel(repo);

    final first = model.load();
    await model.load();
    await first;

    expect(repo.loadCalls, 1);
    model.dispose();
  });
}
