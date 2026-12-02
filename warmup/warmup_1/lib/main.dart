import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'counter_model.dart';
import 'screens/home_screen.dart';

Widget buildCounterApp() {
  return ChangeNotifierProvider(
    create: (_) => CounterModel(),
    child: const MaterialApp(home: HomeScreen()),
  );
}

void main() {
  runApp(buildCounterApp());
}
