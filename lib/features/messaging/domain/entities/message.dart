enum MessageDirection { sent, received }

/// A single ephemeral message, held in memory only for as long as it
/// takes to display it (or confirm it was sent).
class Message {
  const Message({
    required this.id,
    required this.peerDeviceId,
    required this.plainText,
    required this.direction,
    required this.timestamp,
  });

  final String id;
  final String peerDeviceId;
  final String plainText;
  final MessageDirection direction;
  final DateTime timestamp;
}
