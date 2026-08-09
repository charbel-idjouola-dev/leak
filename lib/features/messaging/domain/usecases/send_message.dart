import '../repositories/messaging_repository.dart';

class SendMessage {
  SendMessage(this._repository);

  final MessagingRepository _repository;

  Future<void> call({
    required String recipientFcmToken,
    required List<int> sharedSecretBytes,
    required String plainText,
  }) {
    return _repository.sendMessage(
      recipientFcmToken: recipientFcmToken,
      sharedSecretBytes: sharedSecretBytes,
      plainText: plainText,
    );
  }
}
