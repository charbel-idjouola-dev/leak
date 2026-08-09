import 'package:flutter/material.dart';

enum SendStatus { idle, sending, sent, failed }

class SendStatusIndicator extends StatelessWidget {
  const SendStatusIndicator({super.key, required this.status});

  final SendStatus status;

  @override
  Widget build(BuildContext context) {
    switch (status) {
      case SendStatus.idle:
        return const SizedBox.shrink();
      case SendStatus.sending:
        return const SizedBox(
          height: 16,
          width: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case SendStatus.sent:
        return const Icon(Icons.check_circle, color: Colors.green, size: 20);
      case SendStatus.failed:
        return const Icon(Icons.error, color: Colors.red, size: 20);
    }
  }
}
