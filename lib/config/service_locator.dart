import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';
import 'package:leak/core/crypto/encryption_service.dart';
import 'package:leak/core/fcm/fcm_service.dart';
import 'package:leak/core/logger/logger_service.dart';
import 'package:leak/core/pairing/pairing_manager.dart';
import 'package:leak/features/messaging/data/datasources/fcm_remote_datasource.dart';
import 'package:leak/features/messaging/data/datasources/message_local_datasource.dart';
import 'package:leak/features/messaging/data/repositories/messaging_repository_impl.dart';
import 'package:leak/features/messaging/domain/repositories/messaging_repository.dart';
import 'package:leak/features/messaging/domain/usecases/auto_delete_message.dart';
import 'package:leak/features/messaging/domain/usecases/receive_message.dart';
import 'package:leak/features/messaging/domain/usecases/send_message.dart';
import 'package:leak/features/messaging/presentation/bloc/messaging_bloc.dart';
import 'package:leak/features/pairing/data/datasources/pairing_local_datasource.dart';
import 'package:leak/features/pairing/data/repositories/pairing_repository_impl.dart';
import 'package:leak/features/pairing/domain/repositories/pairing_repository.dart';
import 'package:leak/features/pairing/domain/usecases/generate_pairing_code.dart';
import 'package:leak/features/pairing/domain/usecases/get_paired_device.dart';
import 'package:leak/features/pairing/domain/usecases/validate_pairing.dart';
import 'package:leak/features/pairing/presentation/bloc/pairing_bloc.dart';
import 'package:leak/features/settings/domain/usecases/update_settings.dart';
import 'package:uuid/uuid.dart';

import 'env_config.dart';

final GetIt sl = GetIt.instance;

/// Wires every dependency exactly once. Call before `runApp`.
void setupServiceLocator() {
  // Core (singletons: shared, stateful, RAM-only by design)
  sl.registerLazySingleton(() => LoggerService());
  sl.registerLazySingleton(() => EncryptionService());
  sl.registerLazySingleton(() => PairingManager(encryptionService: sl()));
  sl.registerLazySingleton(() => FcmService(logger: sl()));
  sl.registerLazySingleton(() => Dio());
  sl.registerLazySingleton(() => const Uuid());

  final localDeviceId = sl<Uuid>().v4();

  // Pairing feature
  sl.registerLazySingleton(
    () => PairingLocalDataSource(
      pairingManager: sl(),
      fcmService: sl(),
      localDeviceId: localDeviceId,
    ),
  );
  sl.registerLazySingleton<PairingRepository>(
    () => PairingRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GeneratePairingCode(sl()));
  sl.registerLazySingleton(() => ValidatePairing(sl()));
  sl.registerLazySingleton(() => GetPairedDevice(sl()));

  // Messaging feature
  sl.registerLazySingleton(
    () => MessageLocalDataSource(encryptionService: sl()),
  );
  sl.registerLazySingleton(
    () => FcmRemoteDataSource(dio: sl(), relayBaseUrl: EnvConfig.relayBaseUrl),
  );
  sl.registerLazySingleton<MessagingRepository>(
    () => MessagingRepositoryImpl(
      encryptionService: sl(),
      remoteDataSource: sl(),
      localDataSource: sl(),
      localDeviceId: localDeviceId,
    ),
  );
  sl.registerLazySingleton(() => SendMessage(sl()));
  sl.registerLazySingleton(() => ReceiveMessage(sl()));
  sl.registerLazySingleton(() => AutoDeleteMessage(sl()));

  // Settings feature
  sl.registerLazySingleton(() => SettingsStore());
  sl.registerLazySingleton(() => UpdateSettings(sl()));

  // Blocs — long-lived singletons so incoming-message state survives
  // navigation between screens.
  sl.registerLazySingleton(
    () => PairingBloc(
      generatePairingCode: sl(),
      validatePairing: sl(),
      registerPeerSecret: (peerDeviceId, sharedSecretBytes) =>
          sl<MessagingRepository>().registerSharedSecret(
            peerDeviceId,
            sharedSecretBytes,
          ),
    ),
  );
  sl.registerLazySingleton(
    () => MessagingBloc(
      sendMessage: sl(),
      receiveMessage: sl(),
      autoDeleteMessage: sl(),
    ),
  );

  // Route incoming FCM pushes into the messaging decryption pipeline.
  sl<FcmService>().onMessage = sl<MessageLocalDataSource>().handleRemoteMessage;
}
