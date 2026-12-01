import 'package:flutter/material.dart';

import 'status_message.dart';

class GenericError extends StatelessWidget {
  const GenericError({super.key});

  @override
  Widget build(BuildContext context) => const StatusMessage(
    icon: Icons.bug_report_outlined,
    title: 'Something went wrong',
    subtitle: 'The server answered with data we cannot read.',
  );
}
