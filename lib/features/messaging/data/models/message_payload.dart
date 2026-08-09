import 'dart:convert';

import 'package:leak/core/crypto/encryption_service.dart';

/// Wire format carried as an FCM message's `data` map.
class MessagePayload {
  MessagePayload({required this.senderId, required this.encrypted});

  final String senderId;
  final EncryptedPayload encrypted;

  Map<String, String> toFcmData() => {
    'senderId': senderId,
    'payload': jsonEncode(encrypted.toJsonMap()),
  };

  factory MessagePayload.fromFcmData(Map<String, dynamic> data) {
    return MessagePayload(
      senderId: data['senderId'] as String,
      encrypted: EncryptedPayload.fromJsonMap(
        jsonDecode(data['payload'] as String) as Map<String, dynamic>,
      ),
    );
  }
}
