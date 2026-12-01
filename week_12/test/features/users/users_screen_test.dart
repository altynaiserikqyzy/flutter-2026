import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:users_api/core/api/api_exception.dart';
import 'package:users_api/features/settings/settings_model.dart';
import 'package:users_api/features/users/user.dart';
import 'package:users_api/features/users/user_repository.dart';
import 'package:users_api/features/users/users_model.dart';
import 'package:users_api/features/users/users_screen.dart';

class _FakeSettingsModel extends ChangeNotifier implements SettingsModel {
  @override
  bool dark = false;

  @override
  String? city;

  @override
  Future<void> setDark(bool value) async => dark = value;

  @override
  Future<void> setCity(String? value) async => city = value;
}

class _ControlledUserRepository implements UserRepository {
  Completer<UsersResult>? hold;

  @override
  Future<UsersResult> getAll() =>
      hold?.future ?? Future.error(const NoConnectionException());

  @override
  Future<User> getById(int id) => throw UnimplementedError();

  @override
  Future<User> create(User draft) => throw UnimplementedError();
}

void main() {
  testWidgets('shows the offline view and Retry', (tester) async {
    final settings = _FakeSettingsModel();
    final repo = _ControlledUserRepository();
    final model = UsersModel(repo);
    await model.load();

    await tester.pumpWidget(
      MaterialApp(
        home: MultiProvider(
          providers: [
            ChangeNotifierProvider<SettingsModel>.value(value: settings),
            ChangeNotifierProvider.value(value: model),
          ],
          child: const UsersScreen(),
        ),
      ),
    );

    expect(find.text('No connection'), findsOneWidget);

    repo.hold = Completer<UsersResult>();
    await tester.tap(find.text('Retry'));
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    repo.hold!.complete((items: const <User>[], fromCache: false));
    await tester.pump();
  });
}
