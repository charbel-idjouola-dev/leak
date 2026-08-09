import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:leak/features/messaging/presentation/pages/send_message_page.dart';
import 'package:leak/shared/widgets/loading_indicator.dart';

import '../bloc/pairing_bloc.dart';
import '../bloc/pairing_event.dart';
import '../bloc/pairing_state.dart';
import '../widgets/fingerprint_badge.dart';
import '../widgets/qr_code_display.dart';
import 'qr_scanner_page.dart';

class PairingPage extends StatefulWidget {
  const PairingPage({super.key});

  @override
  State<PairingPage> createState() => _PairingPageState();
}

class _PairingPageState extends State<PairingPage> {
  @override
  void initState() {
    super.initState();
    context.read<PairingBloc>().add(const InitiatePairingEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appairage')),
      body: Center(
        child: BlocConsumer<PairingBloc, PairingState>(
          listener: (context, state) {
            if (state is PairingSuccess) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (_) =>
                      SendMessagePage(recipient: state.pairedDevice),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is QrCodeGenerated) {
              return _QrCodeGeneratedView(state: state);
            }
            if (state is WaitingValidation) {
              return _WaitingValidationView(state: state);
            }
            if (state is PairingError) {
              return Text(
                state.message,
                style: const TextStyle(color: Colors.red),
              );
            }
            return const LoadingIndicator();
          },
        ),
      ),
    );
  }
}

class _QrCodeGeneratedView extends StatelessWidget {
  const _QrCodeGeneratedView({required this.state});

  final QrCodeGenerated state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          QrCodeDisplay(data: state.qrData),
          const SizedBox(height: 24),
          FingerprintBadge(label: 'Mon code', fingerprint: state.fingerprint),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute(builder: (_) => const QrScannerPage())),
            child: const Text('Scanner un code'),
          ),
        ],
      ),
    );
  }
}

class _WaitingValidationView extends StatelessWidget {
  const _WaitingValidationView({required this.state});

  final WaitingValidation state;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('Vérifiez que les deux codes correspondent'),
          const SizedBox(height: 16),
          FingerprintBadge(
            label: 'Mon code',
            fingerprint: state.localFingerprint,
          ),
          const SizedBox(height: 16),
          FingerprintBadge(
            label: 'Code du pair',
            fingerprint: state.pairedDevice.fingerprint,
          ),
          const SizedBox(height: 32),
          FilledButton(
            onPressed: () =>
                context.read<PairingBloc>().add(const ConfirmPairingEvent()),
            child: const Text("Valider l'appairage"),
          ),
        ],
      ),
    );
  }
}
