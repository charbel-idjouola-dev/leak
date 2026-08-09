import '../entities/message.dart';
import '../repositories/messaging_repository.dart';

class ReceiveMessage {
  ReceiveMessage(this._repository);

  final MessagingRepository _repository;

  Stream<Message> call() => _repository.incomingMessages;
}
