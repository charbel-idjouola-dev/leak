import 'package:cryptography/cryptography.dart';
import 'package:leak/core/crypto/encryption_service.dart';
import 'package:leak/features/messaging/domain/entities/message.dart';
import 'package:leak/features/messaging/domain/repositories/messaging_repository.dart';

import '../datasources/fcm_remote_datasource.dart';
import '../datasources/message_local_datasource.dart';
import '../models/message_payload.dart';

class MessagingRepositoryImpl implements MessagingRepository {
  MessagingRepositoryImpl({
    required EncryptionService encryptionService,
    required FcmRemoteDataSource remoteDataSource,
    required MessageLocalDataSource localDataSource,
    required String localDeviceId,
  }) : _encryptionService = encryptionService,
       _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource,
       _localDeviceId = localDeviceId;

  final EncryptionService _encryptionService;
  final FcmRemoteDataSource _remoteDataSource;
  final MessageLocalDataSource _localDataSource;
  final String _localDeviceId;

  @override
  Future<void> sendMessage({
    required String recipientDeviceId,
    required String recipientFcmToken,
    required List<int> sharedSecretBytes,
    required String plainText,
  }) async {
    final key = SecretKeyData(sharedSecretBytes);
    final encrypted = await _encryptionService.encrypt(plainText, key);
    final payload = MessagePayload(
      senderId: _localDeviceId,
      encrypted: encrypted,
    );

    await _remoteDataSource.sendEncryptedMessage(
      toDeviceId: recipientDeviceId,
      encryptedPayload: payload.toFcmData(),
    );
  }

  @override
  Stream<Message> get incomingMessages => _localDataSource.incomingMessages;

  @override
  Stream<String> get expiredMessageIds => _localDataSource.expiredMessageIds;

  @override
  void deleteMessage(String messageId) => _localDataSource.delete(messageId);

  @override
  void registerSharedSecret(String peerDeviceId, List<int> sharedSecretBytes) {
    _localDataSource.registerSharedSecret(peerDeviceId, sharedSecretBytes);
  }
}
