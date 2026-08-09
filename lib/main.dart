import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'config/deep_link_handler.dart';
import 'config/routes.dart';
import 'config/service_locator.dart';
import 'features/messaging/presentation/bloc/messaging_bloc.dart';
import 'features/messaging/presentation/bloc/messaging_event.dart';
import 'features/messaging/presentation/bloc/messaging_state.dart';
import 'features/messaging/presentation/widgets/message_popup.dart';
import 'features/pairing/presentation/bloc/pairing_bloc.dart';
import 'shared/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp();
  } catch (_) {
    // Firebase isn't configured yet (see PROGRESS.md): pairing/UI
    // still work, but the FCM device token stays null until it is.
  }
  setupServiceLocator();
  runApp(const LeakApp());
}

/// Lets the deep link handler navigate from outside any BuildContext.
final rootNavigatorKey = GlobalKey<NavigatorState>();

class LeakApp extends StatefulWidget {
  const LeakApp({super.key});

  @override
  State<LeakApp> createState() => _LeakAppState();
}

class _LeakAppState extends State<LeakApp> {
  final _deepLinkHandler = DeepLinkHandler();

  @override
  void initState() {
    super.initState();
    // Once the launcher icon is hidden (stealth flavor, see
    // PROGRESS.md Phase 5), an `ephemeral://` link is the only way
    // in - land on pairing regardless of the link's specific path.
    _deepLinkHandler.start((_) {
      rootNavigatorKey.currentState?.pushNamedAndRemoveUntil(
        AppRoutes.pairing,
        (route) => false,
      );
    });
  }

  @override
  void dispose() {
    _deepLinkHandler.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<PairingBloc>.value(value: sl<PairingBloc>()),
        BlocProvider<MessagingBloc>.value(value: sl<MessagingBloc>()),
      ],
      child: MaterialApp(
        navigatorKey: rootNavigatorKey,
        title: 'Leak',
        theme: AppTheme.dark,
        initialRoute: AppRoutes.pairing,
        routes: AppRoutes.routes,
        builder: (context, child) {
          return Stack(children: [?child, const _IncomingMessageOverlay()]);
        },
      ),
    );
  }
}

/// Shows the ephemeral message popup on top of whatever screen is
/// currently visible, since a push can arrive at any time.
class _IncomingMessageOverlay extends StatelessWidget {
  const _IncomingMessageOverlay();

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
        return const SizedBox.shrink();
      },
    );
  }
}
