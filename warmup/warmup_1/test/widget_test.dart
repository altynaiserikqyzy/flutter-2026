import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_1/counter_model.dart';
import 'package:warmup_1/main.dart';

void main() {
  group('CounterModel', () {
    test('increments and decrements the count', () {
      final model = CounterModel();

      model.increment();
      expect(model.count, 1);

      model.decrement();
      expect(model.count, 0);
    });
  });

  group('Counter screens', () {
    testWidgets('both screens share the same counter', (tester) async {
      await tester.pumpWidget(buildCounterApp());

      expect(find.text('Count: 0'), findsOneWidget);

      await tester.tap(find.byKey(const Key('home-increment')));
      await tester.pump();
      expect(find.text('Count: 1'), findsOneWidget);

      await tester.tap(find.byKey(const Key('open-second')));
      await tester.pumpAndSettle();
      expect(find.text('Count: 1'), findsOneWidget);

      await tester.tap(find.byKey(const Key('second-increment')));
      await tester.pump();
      expect(find.text('Count: 2'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.text('Count: 2'), findsOneWidget);

      await tester.tap(find.byKey(const Key('home-decrement')));
      await tester.pump();
      expect(find.text('Count: 1'), findsOneWidget);
    });
  });
}
