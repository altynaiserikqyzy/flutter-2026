import 'package:flutter/foundation.dart';

import 'items_repository.dart';

sealed class ItemsState {
  const ItemsState();
}

final class ItemsLoading extends ItemsState {
  const ItemsLoading();
}

final class ItemsError extends ItemsState {
  const ItemsError(this.message);

  final String message;
}

final class ItemsEmpty extends ItemsState {
  const ItemsEmpty();
}

final class ItemsData extends ItemsState {
  const ItemsData(this.items);

  final List<String> items;
}

class ItemsModel extends ChangeNotifier {
  ItemsModel(this._repository);

  final ItemsRepository _repository;
  ItemsState _state = const ItemsLoading();

  ItemsState get state => _state;

  Future<void> load() async {
    _state = const ItemsLoading();
    notifyListeners();

    try {
      final items = await _repository.fetchItems();
      _state = items.isEmpty ? const ItemsEmpty() : ItemsData(items);
    } on Exception catch (error) {
      _state = ItemsError(error.toString());
    }

    notifyListeners();
  }
}
