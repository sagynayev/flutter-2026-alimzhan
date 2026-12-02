import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:practice_13_architecture/features/settings/settings_model.dart';
import 'package:practice_13_architecture/core/api/api_exception.dart';
import 'package:practice_13_architecture/features/users/user.dart';
import 'package:practice_13_architecture/features/users/user_repository.dart';
import 'package:practice_13_architecture/features/users/users_model.dart';
import 'package:practice_13_architecture/features/users/users_screen.dart';

import '../../fakes/memory_preferences.dart';

class RetryRepository implements UserRepository {
  int calls = 0;
  final pending = Completer<UsersResult>();

  @override
  Future<UsersResult> getAll() {
    calls++;
    if (calls == 1) throw const NoConnectionException();
    return pending.future;
  }

  @override
  Future<User> create(User draft) => throw UnimplementedError();

  @override
  Future<User> getById(int id) => throw UnimplementedError();

  @override
  void close() {}
}

void main() {
  testWidgets('shows the offline view and Retry starts loading', (
    tester,
  ) async {
    final model = UsersModel(RetryRepository());
    await model.load();
    final settings = SettingsModel(MemoryPreferences(), darkMode: false);

    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider.value(value: model),
          ChangeNotifierProvider.value(value: settings),
        ],
        child: const MaterialApp(home: UsersScreen()),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);
    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    model.dispose();
    settings.dispose();
  });
}
