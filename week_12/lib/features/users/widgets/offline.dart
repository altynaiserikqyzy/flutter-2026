import 'package:flutter/material.dart';

import 'status_message.dart';

class Offline extends StatelessWidget {
  const Offline({super.key, required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StatusMessage(
    icon: Icons.wifi_off,
    title: 'No connection',
    subtitle: 'Check your network and try again.',
    onRetry: onRetry,
  );
}
