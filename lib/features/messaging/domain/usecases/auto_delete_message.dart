import '../repositories/messaging_repository.dart';

class AutoDeleteMessage {
  AutoDeleteMessage(this._repository);

  final MessagingRepository _repository;

  void call(String messageId) => _repository.deleteMessage(messageId);

  Stream<String> get expiredMessageIds => _repository.expiredMessageIds;
}
