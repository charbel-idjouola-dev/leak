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

/// The QR code stays visible across every state (scanning, waiting for
/// confirmation, even after this device has confirmed) because both
/// devices must independently scan each other before either can
/// decrypt the other's messages — hiding the QR the moment *this*
/// device scans would make it impossible for the peer to scan back.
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
        child: BlocBuilder<PairingBloc, PairingState>(
          builder: (context, state) {
            final qrData = switch (state) {
              QrCodeGenerated(:final qrData) => qrData,
              WaitingValidation(:final qrData) => qrData,
              PairingSuccess(:final qrData) => qrData,
              _ => null,
            };

            if (qrData == null) {
              if (state is PairingError) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    state.message,
                    style: const TextStyle(color: Colors.red),
                  ),
                );
              }
              return const LoadingIndicator();
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  QrCodeDisplay(data: qrData),
                  const SizedBox(height: 24),
                  if (state is QrCodeGenerated)
                    FingerprintBadge(
                      label: 'Mon code',
                      fingerprint: state.fingerprint,
                    ),
                  if (state is WaitingValidation) ...[
                    FingerprintBadge(
                      label: 'Mon code',
                      fingerprint: state.localFingerprint,
                    ),
                    const SizedBox(height: 16),
                    FingerprintBadge(
                      label: 'Code du pair',
                      fingerprint: state.pairedDevice.fingerprint,
                    ),
                    const SizedBox(height: 8),
                    const Text('Vérifiez que les deux codes correspondent'),
                  ],
                  if (state is PairingSuccess) ...[
                    const Icon(
                      Icons.check_circle,
                      color: Colors.green,
                      size: 40,
                    ),
                    const SizedBox(height: 8),
                    const Text('Appairage confirmé de ce côté'),
                    const Text(
                      "Laisse ce QR affiché si l'autre appareil n'a pas "
                      'encore scanné le tien.',
                      textAlign: TextAlign.center,
                    ),
                  ],
                  const SizedBox(height: 32),
                  if (state is QrCodeGenerated || state is WaitingValidation)
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const QrScannerPage(),
                        ),
                      ),
                      child: Text(
                        state is WaitingValidation
                            ? 'Scanner à nouveau'
                            : 'Scanner un code',
                      ),
                    ),
                  if (state is WaitingValidation) ...[
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => context.read<PairingBloc>().add(
                        const ConfirmPairingEvent(),
                      ),
                      child: const Text("Valider l'appairage"),
                    ),
                  ],
                  if (state is PairingSuccess)
                    FilledButton(
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              SendMessagePage(recipient: state.pairedDevice),
                        ),
                      ),
                      child: const Text('Aller à la messagerie'),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
