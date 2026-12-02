abstract interface class ItemsRepository {
  Future<List<String>> fetchItems();
}

class FakeItemsRepository implements ItemsRepository {
  FakeItemsRepository({
    this.shouldFail = false,
    this.returnEmpty = false,
    this.delay = const Duration(milliseconds: 150),
  });

  bool shouldFail;
  bool returnEmpty;
  final Duration delay;

  static const sampleItems = <String>['Apples', 'Bananas', 'Oranges'];

  @override
  Future<List<String>> fetchItems() async {
    await Future<void>.delayed(delay);

    if (shouldFail) {
      throw Exception('Could not load items. Please try again.');
    }

    if (returnEmpty) {
      return const [];
    }

    return sampleItems;
  }
}
