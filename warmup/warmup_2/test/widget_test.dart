import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_2/items_model.dart';
import 'package:warmup_2/items_repository.dart';
import 'package:warmup_2/main.dart';
import 'package:flutter/material.dart';

void main() {
  group('ItemsModel', () {
    test('moves through loading to data, empty, and error states', () async {
      final repository = FakeItemsRepository(delay: Duration.zero);
      final model = ItemsModel(repository);

      expect(model.state, isA<ItemsLoading>());

      final dataLoad = model.load();
      expect(model.state, isA<ItemsLoading>());
      await dataLoad;
      expect(model.state, isA<ItemsData>());
      expect((model.state as ItemsData).items, hasLength(3));

      repository.returnEmpty = true;
      await model.load();
      expect(model.state, isA<ItemsEmpty>());

      repository.returnEmpty = false;
      repository.shouldFail = true;
      await model.load();
      expect(model.state, isA<ItemsError>());
    });
  });

  group('ItemsScreen', () {
    testWidgets('shows items and can switch to all four states', (
      tester,
    ) async {
      final repository = FakeItemsRepository(delay: Duration.zero);

      await tester.pumpWidget(buildItemsApp(repository: repository));
      await tester.pumpAndSettle();
      expect(find.text('Apples'), findsOneWidget);

      await tester.tap(find.byKey(const Key('toggle-fail')));
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not load items'), findsOneWidget);
      expect(find.byKey(const Key('retry-error')), findsOneWidget);

      await tester.tap(find.byKey(const Key('toggle-fail')));
      await tester.pumpAndSettle();
      expect(find.text('Apples'), findsOneWidget);

      await tester.tap(find.byKey(const Key('toggle-empty')));
      await tester.pumpAndSettle();
      expect(find.text('There are no items yet.'), findsOneWidget);
      expect(find.byKey(const Key('reload-empty')), findsOneWidget);

      await tester.tap(find.byKey(const Key('toggle-empty')));
      await tester.pumpAndSettle();
      expect(find.text('Apples'), findsOneWidget);

      await tester.tap(find.byKey(const Key('reload')));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Apples'), findsOneWidget);
    });

    testWidgets('Retry invokes load again', (tester) async {
      final repository = FakeItemsRepository(
        shouldFail: true,
        delay: Duration.zero,
      );
      await tester.pumpWidget(buildItemsApp(repository: repository));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('retry-error')), findsOneWidget);
      await tester.tap(find.byKey(const Key('retry-error')));
      await tester.pump();
      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.textContaining('Could not load items'), findsOneWidget);
    });
  });
}
