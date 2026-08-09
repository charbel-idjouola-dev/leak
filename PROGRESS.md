# 📋 SUIVI DU PROJET LEAK

> Fichier vivant — à consulter en premier après une pause pour reprendre sans perte de contexte.
> Dernière mise à jour : **2026-08-09** (Phase 2 core services : crypto/pairing/logger/fcm écrits + testés)

---

## 🖥️ Environnement (déjà configuré)

- **Flutter** 3.44.9 (stable) installé dans `C:\flutter\flutter_windows_3.44.9-stable`
  - ⚠️ Le PATH `User` contient `...\flutter\bin`, mais les sessions d'outils shell de Claude Code ne le reprennent pas automatiquement : préfixer chaque commande PowerShell avec :
    ```powershell
    $env:Path = "C:\flutter\flutter_windows_3.44.9-stable\flutter\bin;" + $env:Path
    ```
- **Git** configuré en local (pas global) sur ce repo :
  - `user.name = LiliYagami`
  - `user.email = 205172577+LiliYagami@users.noreply.github.com`
- **GitHub** : dépôt **privé** créé et poussé → https://github.com/LiliYagami/leak (branche `master`, remote `origin`)
  - `gh` CLI déjà authentifié en tant que `LiliYagami`
- **Android Studio** : installé et lancé (2026-08-09)
- **Android SDK cmdline-tools** : ⚠️ toujours manquant d'après `flutter doctor` (revérifié après install Android Studio, pas encore résolu) → bloquant uniquement pour **build/run** Android, pas pour écrire/tester le code Dart pur (`flutter analyze`/`flutter test` fonctionnent très bien sans). Action restante : ouvrir Android Studio → *More Actions* → *SDK Manager* → onglet *SDK Tools* → cocher *Android SDK Command-line Tools* → Apply. Puis `flutter doctor --android-licenses`.
- **Visual Studio** (Windows desktop) : non installé — non nécessaire (app cible Android/iOS uniquement, pas de build Windows).
- **iOS** : build impossible depuis Windows (nécessite un Mac ou un service cloud type Codemagic pour la Phase 5 iOS).
- **Firebase** : ❌ pas encore configuré — bloquant pour tester réellement FCM. Action restante utilisateur : créer un projet sur https://console.firebase.google.com, télécharger `google-services.json` (→ `android/app/`) et `GoogleService-Info.plist` (→ `ios/Runner/`).

---

## ✅ PHASE 1 — Setup & Infrastructure — **TERMINÉE**

- [x] `flutter create . --org com.leak.app --platforms=android,ios` exécuté dans `C:\Users\KA3x3\Desktop\leak`
- [x] Dépendances ajoutées à `pubspec.yaml` :
  - Prod : `cryptography`, `firebase_core`, `firebase_messaging`, `qr_flutter`, `mobile_scanner`, `flutter_bloc`, `get_it`, `http`, `dio`, `flutter_secure_storage`, `app_links`, `intl`, `uuid`
  - Dev : `flutter_lints`, `mockito`, `bloc_test`, `integration_test`
- [x] `analysis_options.yaml` : règles de linter du blueprint ajoutées (`camel_case_types`, `constant_identifier_names`, `empty_catches`, `avoid_print`, `avoid_positional_boolean_parameters`, `avoid_slow_async_io`, `cancel_subscriptions`, `close_sinks`, `comment_references`, `control_flow_in_finally`, `empty_statements`) — `flutter analyze` = 0 issue
- [x] Arborescence complète créée (`lib/core/{crypto,fcm,pairing,logger}`, `lib/features/{pairing,messaging,settings}/{presentation,data,domain}`, `lib/shared/{constants,theme,utils,widgets}`, `lib/config`, `test/{unit,widget}`, `assets/{images,fonts,lottie}`, `server/src/{routes,middleware,models,config}`, `ios_sideload/`, `android_sideload/`)
- [x] `.gitignore` complété (secrets : `.env`, `*.keystore`, `*.jks`, `key.properties`, `server/node_modules/`)
- [x] Git init + commit initial (`92ea336`) + push vers `origin/master`

---

## ✅ PHASE 2 — Core Services — **TERMINÉE** (crypto/pairing/logger/fcm)

Tous les fichiers écrits, `flutter analyze` = 0 issue, `flutter test test/unit/` = **24/24 tests passent**, `dart format` appliqué :

- [x] `lib/core/logger/logger_service.dart` — logs RAM only (ring buffer borné, `flush()` pour tout effacer)
- [x] `lib/core/crypto/key_derivation.dart` — Argon2id (password → clé) + HKDF (secret X25519 → clé de message)
- [x] `lib/core/crypto/encryption_service.dart` — X25519 (échange clé) + ChaCha20-Poly1305 AEAD (nonce aléatoire à chaque appel, jamais réutilisé)
- [x] `lib/core/crypto/secure_storage.dart` — `SecureMemoryStorage`, stockage clé **RAM only** avec `wipe()`/`wipeAll()` qui écrasent les buffers à zéro (décision : pas de `flutter_secure_storage` pour les clés — "Zéro persistance" est non-négociable ; le package reste dispo pour Settings en Phase 3 si besoin non-sensible)
- [x] `lib/core/pairing/pairing_manager.dart` — `PairingManager` orchestrant UUID temporaire + keypair X25519 + validation fingerprint + calcul du secret partagé (`PairingValidationException` si fingerprint falsifié)
- [x] `lib/core/pairing/qr_code_generator.dart` — `PairingQrPayload` (JSON: id/pk/fp) encodé/décodé pour le QR
- [x] `lib/core/pairing/fingerprint_validator.dart` — fingerprint visuel 4 caractères (SHA-256 tronqué, alphabet sans ambiguïté 0/O 1/I) + `verify()`
- [x] `lib/core/fcm/fcm_service.dart` — wrapper Firebase Messaging (⚠️ `initialize()` non testable unitairement — dépend du stream statique `FirebaseMessaging.onMessage` — nécessitera un test d'intégration ou un vrai device une fois Firebase configuré ; `getDeviceToken()` testé via un fake)
- [x] `lib/core/fcm/notification_handler.dart` — décrypte le payload FCM, route vers callback `onDecrypted`, déclenche `onExpired` après `autoDeleteDuration` (60s par défaut)
- [x] Tests : `test/unit/core/crypto_test.dart` (6), `test/unit/core/logger_test.dart` (4), `test/unit/core/secure_storage_test.dart` (3), `test/unit/core/fcm_service_test.dart` (1), `test/unit/core/notification_handler_test.dart` (3), `test/unit/features/pairing_test.dart` (7)
- [x] `analysis_options.yaml` : ajout `prefer_initializing_formals: false` (justifié en commentaire — conflit avec le pattern DI/mockabilité utilisé partout)
- [x] Commit + push

**Notes pour la suite (Phase 3)** :
- Le fingerprint est calculé **par device sur sa propre clé publique** (pas combiné A+B) — correspond au pseudocode du blueprint (`WaitingValidation { fprintA, fprintB }`). Si on veut durcir contre le MITM façon Signal "safety numbers", on pourrait combiner les deux clés — à décider si besoin en Phase 3 UI.
- `PairingManager.startPairing()` / `completePairing()` retournent des **records Dart** (`({identity, qrData})`) — le Bloc de la feature pairing (Phase 3) devra mapper ça vers les entités `domain/entities/paired_device.dart`.
- `FcmService.initialize()` n'est pas unit-testée (stream statique Firebase) — prévoir un test manuel sur device une fois `google-services.json` en place.

**Prochaine étape immédiate au retour** : démarrer Phase 3 (Feature Pairing UI + Bloc), en s'appuyant sur `PairingManager` déjà écrit et testé dans `lib/core/pairing/`.

---

## ⬜ PHASE 3 — Features Principales — **PAS COMMENCÉE**

- [ ] Feature Pairing (UI + Bloc) : `pairing_page.dart`, `qr_scanner_page.dart`, `pairing_bloc.dart` + usecases
- [ ] Feature Messaging (UI + Bloc) : `send_message_page.dart`, `message_received_page.dart`, `message_popup.dart` (FLAG_SECURE, timer 60s), `messaging_bloc.dart` + usecases
- [ ] Feature Settings : `settings_page.dart`, `auto_delete_timer_slider.dart`, `screenshot_blocker_toggle.dart`
- [ ] Tests widget (`message_popup_test.dart`, `qr_code_display_test.dart`)
- [ ] Navigation / routing (`lib/config/routes.dart`, `service_locator.dart` GetIt)

## ⬜ PHASE 4 — Backend optionnel (Node.js relay FCM) — **PAS COMMENCÉE**

- [ ] `server/src/index.js`, routes `register-device` / `send-message` / `device/:id`
- [ ] Redis (TTL 24h) + Firebase Admin SDK
- [ ] `docker-compose.yml`

## ⬜ PHASE 5 — Sideloading & Déploiement — **PAS COMMENCÉE**

- [ ] `android_sideload/build_apk.sh`
- [ ] `ios_sideload/create_ipa.sh` (nécessite un Mac)
- [ ] Masquer l'app de l'écran d'accueil (Android : pas de LAUNCHER intent + deep link `ephemeral://`)
- [ ] iOS : renommer l'app (`CFBundleDisplayName`) — impossible de la masquer totalement

---

## 🔒 Rappels sécurité non-négociables (à ne jamais casser)

- Zéro persistance disque pour messages/logs (RAM only)
- Chiffrement E2E systématique, nonces jamais réutilisés
- Pas de clé de chiffrement en dur / stockée sur disque
- `avoid_print` actif → utiliser `logger_service`, jamais `print()`/`debugPrint()` avec du contenu sensible
- FLAG_SECURE sur les popups de message (anti-screenshot)
