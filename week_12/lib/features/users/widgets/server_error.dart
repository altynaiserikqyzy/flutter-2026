import 'package:flutter/material.dart';

import 'status_message.dart';

class ServerError extends StatelessWidget {
  const ServerError(this.status, {super.key, required this.onRetry});

  final int status;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => StatusMessage(
    icon: Icons.cloud_off,
    title: 'Server error ($status)',
    subtitle: 'The problem is on their side. Try again later.',
    onRetry: onRetry,
  );
}
