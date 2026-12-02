import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'items_model.dart';
import 'items_repository.dart';
import 'items_screen.dart';

Widget buildItemsApp({FakeItemsRepository? repository}) {
  final fakeRepository = repository ?? FakeItemsRepository();

  return Provider<FakeItemsRepository>.value(
    value: fakeRepository,
    child: ChangeNotifierProvider(
      create: (_) => ItemsModel(fakeRepository)..load(),
      child: const MaterialApp(home: ItemsScreen()),
    ),
  );
}

void main() {
  runApp(buildItemsApp());
}
