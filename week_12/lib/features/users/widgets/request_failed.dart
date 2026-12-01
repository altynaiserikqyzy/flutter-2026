import 'package:flutter/material.dart';

import 'status_message.dart';

class RequestFailed extends StatelessWidget {
  const RequestFailed({super.key});

  @override
  Widget build(BuildContext context) => const StatusMessage(
    icon: Icons.block,
    title: 'Request failed',
    subtitle: 'Not found or not authorized.',
  );
}
