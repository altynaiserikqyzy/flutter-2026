import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'items_model.dart';
import 'items_repository.dart';

class ItemsScreen extends StatelessWidget {
  const ItemsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ItemsModel>().state;
    final repository = context.read<FakeItemsRepository>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Items'),
        actions: [
          IconButton(
            key: const Key('toggle-fail'),
            tooltip: repository.shouldFail
                ? 'Turn errors off'
                : 'Turn errors on',
            onPressed: () {
              repository.shouldFail = !repository.shouldFail;
              context.read<ItemsModel>().load();
            },
            icon: Icon(
              repository.shouldFail ? Icons.error : Icons.error_outline,
            ),
          ),
          IconButton(
            key: const Key('toggle-empty'),
            tooltip: repository.returnEmpty
                ? 'Turn empty result off'
                : 'Turn empty result on',
            onPressed: () {
              repository.returnEmpty = !repository.returnEmpty;
              context.read<ItemsModel>().load();
            },
            icon: Icon(
              repository.returnEmpty ? Icons.inbox : Icons.inbox_outlined,
            ),
          ),
          IconButton(
            key: const Key('reload'),
            tooltip: 'Reload items',
            onPressed: context.read<ItemsModel>().load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: switch (state) {
        ItemsLoading() => const Center(child: CircularProgressIndicator()),
        ItemsError(:final message) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Could not load items: $message'),
              const SizedBox(height: 12),
              ElevatedButton(
                key: const Key('retry-error'),
                onPressed: context.read<ItemsModel>().load,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
        ItemsEmpty() => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('There are no items yet.'),
              const SizedBox(height: 12),
              ElevatedButton(
                key: const Key('reload-empty'),
                onPressed: context.read<ItemsModel>().load,
                child: const Text('Reload'),
              ),
            ],
          ),
        ),
        ItemsData(:final items) => ListView.builder(
          itemCount: items.length,
          itemBuilder: (context, index) => ListTile(title: Text(items[index])),
        ),
      },
    );
  }
}
