import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../counter_model.dart';

class SecondScreen extends StatelessWidget {
  const SecondScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final count = context.watch<CounterModel>().count;

    return Scaffold(
      appBar: AppBar(title: const Text('Second screen')),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Count: $count', key: const Key('second-count')),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12,
              children: [
                ElevatedButton(
                  key: const Key('second-decrement'),
                  onPressed: () => context.read<CounterModel>().decrement(),
                  child: const Text('Decrement'),
                ),
                ElevatedButton(
                  key: const Key('second-increment'),
                  onPressed: () => context.read<CounterModel>().increment(),
                  child: const Text('Increment'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
