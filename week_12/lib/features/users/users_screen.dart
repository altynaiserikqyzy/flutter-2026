import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api/api_exception.dart';
import '../settings/settings_model.dart';
import '../settings/settings_screen.dart';
import 'user_form_screen.dart';
import 'users_model.dart';
import 'widgets/generic_error.dart';
import 'widgets/loading_view.dart';
import 'widgets/offline.dart';
import 'widgets/offline_banner.dart';
import 'widgets/request_failed.dart';
import 'widgets/server_error.dart';
import 'widgets/user_list.dart';

class UsersScreen extends StatelessWidget {
  const UsersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<UsersModel>();
    final settings = context.watch<SettingsModel>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Users'),
        actions: [
          IconButton(
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const SettingsScreen()),
            ),
            icon: const Icon(Icons.settings),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(
          context,
        ).push(MaterialPageRoute<void>(builder: (_) => const UserFormScreen())),
        icon: const Icon(Icons.person_add),
        label: const Text('New user'),
      ),
      body: _body(m, settings),
    );
  }

  Widget _body(UsersModel m, SettingsModel settings) {
    if (m.loading && m.items.isEmpty) return const LoadingView();
    return switch (m.error) {
      null => Column(
        children: [
          if (m.fromCache) OfflineBanner(onRetry: m.load),
          Expanded(
            child: UserList(
              m.items
                  .where(
                    (u) =>
                        settings.city == null ||
                        u.address.city == settings.city,
                  )
                  .toList(),
              onRefresh: m.load,
            ),
          ),
        ],
      ),
      NoConnectionException() => Offline(onRetry: m.load),
      NotFoundException() || UnauthorizedException() => const RequestFailed(),
      ServerException(:final status) => ServerError(status, onRetry: m.load),
      BadResponseException() => const GenericError(),
    };
  }
}
