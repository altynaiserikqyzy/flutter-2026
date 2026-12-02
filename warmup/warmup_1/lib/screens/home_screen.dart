import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../counter_model.dart';
import 'second_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count;

    return Scaffold(
      appBar: AppBar(title: const Text('Counter')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Count: $count', key: const Key('home-count')),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              children: [
                ElevatedButton(
                  key: const Key('home-decrement'),
                  onPressed: () => context.read<CounterModel>().decrement(),
                  child: const Text('Decrement'),
                ),
                ElevatedButton(
                  key: const Key('home-increment'),
                  onPressed: () => context.read<CounterModel>().increment(),
                  child: const Text('Increment'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              key: const Key('open-second'),
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => const SecondScreen()),
                );
              },
              child: const Text('Open second screen'),
            ),
          ],
        ),
      ),
    );
  }
}
