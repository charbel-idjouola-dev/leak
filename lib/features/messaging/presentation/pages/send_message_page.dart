import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leak/config/routes.dart';
import 'package:leak/features/pairing/domain/entities/paired_device.dart';
import 'package:leak/shared/utils/string_extensions.dart';

import '../bloc/messaging_bloc.dart';
import '../bloc/messaging_event.dart';
import '../bloc/messaging_state.dart';
import '../widgets/message_input_field.dart';
import '../widgets/send_status_indicator.dart';

class SendMessagePage extends StatefulWidget {
  const SendMessagePage({super.key, required this.recipient});

  final PairedDevice recipient;

  @override
  State<SendMessagePage> createState() => _SendMessagePageState();
}

class _SendMessagePageState extends State<SendMessagePage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _send() {
    if (_controller.text.isBlank) return;
    context.read<MessagingBloc>().add(
      SendMessageRequested(
        recipientDeviceId: widget.recipient.deviceId,
        recipientFcmToken: widget.recipient.fcmToken,
        sharedSecretBytes: widget.recipient.sharedSecretBytes,
        plainText: _controller.text.trim(),
      ),
    );
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau message'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
          ),
        ],
      ),
      body: BlocConsumer<MessagingBloc, MessagingState>(
        listener: (context, state) {
          if (state is MessageSendFailed) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.error)));
          }
        },
        builder: (context, state) {
          final status = switch (state) {
            MessageSending() => SendStatus.sending,
            MessageSent() => SendStatus.sent,
            MessageSendFailed() => SendStatus.failed,
            _ => SendStatus.idle,
          };
          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerRight,
                  child: SendStatusIndicator(status: status),
                ),
                const Spacer(),
                MessageInputField(controller: _controller, onSend: _send),
              ],
            ),
          );
        },
      ),
    );
  }
}
