import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/messaging_bloc.dart';
import '../bloc/messaging_event.dart';
import '../bloc/messaging_state.dart';
import '../widgets/message_popup.dart';

class MessageReceivedPage extends StatelessWidget {
  const MessageReceivedPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MessagingBloc, MessagingState>(
      builder: (context, state) {
        if (state is MessagePopupVisible) {
          return EphemeralMessagePopup(
            plainText: state.message.plainText,
            onClosed: () => context.read<MessagingBloc>().add(
              DismissMessageRequested(state.message.id),
            ),
          );
        }
        return const Scaffold(body: Center(child: Text('Aucun message')));
      },
    );
  }
}
