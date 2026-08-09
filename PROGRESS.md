# 📋 SUIVI DU PROJET LEAK

> Fichier vivant — à consulter en premier après une pause pour reprendre sans perte de contexte.
> Dernière mise à jour : **2026-08-09** (Firebase configuré et validé de bout en bout — build Android + serveur relais fonctionnels)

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
- **Android SDK cmdline-tools** : ✅ **résolu (2026-08-09, Phase 5)** — Android Studio ne l'avait toujours pas installé de lui-même, donc téléchargé et extrait manuellement (`commandlinetools-win-13114758_latest.zip` → `sdk/cmdline-tools/latest/`) + `flutter doctor --android-licenses` accepté. `flutter doctor` montre maintenant `[✓] Android toolchain`. Le build/run Android n'est plus bloqué.
- **Visual Studio** (Windows desktop) : non installé — non nécessaire (app cible Android/iOS uniquement, pas de build Windows).
- **iOS** : build impossible depuis Windows (nécessite un Mac ou un service cloud type Codemagic pour la Phase 5 iOS).
- **Firebase** : ✅ **configuré (2026-08-09)** — voir section dédiée ci-dessous.
- **Node.js** v24.18.1 / npm 11.16.0 déjà disponibles sur la machine — aucune installation nécessaire pour la Phase 4.
- **Firebase CLI** installé globalement (`npm install -g firebase-tools`, v15.26.0), connecté en tant que `lightstudy15@gmail.com`. ⚠️ **Bug connu** : chaque commande `firebase ...` plante après exécution avec `Assertion failed: !(handle->flags & UV_HANDLE_CLOSING), file src\win\async.c` (bug natif libuv/Windows dans firebase-tools) — **la commande a quand même réussi avant de planter** dans tous les cas rencontrés ; toujours vérifier le résultat réel (`firebase projects:list`, fichier téléchargé, etc.) plutôt que de se fier au code de sortie du process.
- **Disque C:** repassé à 87% d'usage (17 Go libres) après nettoyage de `build/`. **Point de vigilance permanent** : supprimer `build/` (`rm -rf build/`, régénérable, gitignoré) avant/après chaque session de build Android — le disque est déjà tombé à 0 octet libre une fois (voir Phase 5).

### 🔥 Configuration Firebase (fait le 2026-08-09)

- **Projet** : `my-leak-liliyagami` (créé via la Console web — la création via API CLI échouait avec une erreur 403 PERMISSION_DENIED tant que les CGU Firebase n'avaient jamais été acceptées sur ce compte ; passer par la Console une fois a débloqué le compte). Un projet GCP orphelin `leak-liliyagami` (sans Firebase) traîne aussi sur le compte suite au premier essai raté — sans conséquence, ignorable.
- **Apps enregistrées** (3, via `firebase apps:create`) :
  - Android `com.leak.app.leak` (flavor stealth) — App ID `1:598974907383:android:b764c2ae202f39d74724f2`
  - Android `com.leak.app.leak.dev` (flavor dev) — App ID `1:598974907383:android:b77412545f5e51904724f2`
  - iOS `com.leak.app.leak` — App ID `1:598974907383:ios:bb32098c2a22a0e84724f2`
- **Fichiers de config déposés** (téléchargés via `firebase apps:sdkconfig ... -o <path>`) :
  - `android/app/google-services.json` — contient les deux packages Android dans un seul fichier (normal, un fichier par projet, pas par app)
  - `ios/Runner/GoogleService-Info.plist`
  - Ces deux fichiers sont **commités dans le repo** (pas des secrets à proprement parler — juste des identifiants client restreints par package/bundle ID, pratique courante pour les apps Flutter/Firebase)
- **Plugin Gradle `google-services` ajouté** — absent du blueprint initial, nécessaire pour que `google-services.json` soit réellement lu à la compilation :
  - `android/settings.gradle.kts` : `id("com.google.gms.google-services") version "4.5.0" apply false`
  - `android/app/build.gradle.kts` : `id("com.google.gms.google-services")` dans le bloc `plugins {}`
  - **Validé par un vrai build** : `flutter build apk --debug --flavor dev` réussit avec cette config
- **Clé de compte de service serveur** : générée via Console (Paramètres du projet → Comptes de service → Générer une nouvelle clé privée), déplacée immédiatement vers `server/firebase-service-account.json` (le téléchargement navigateur atterrissait à la racine du repo — déplacé avant tout risque de commit accidentel). Confirmé gitignored via `git check-ignore`.
- **`server/.env`** créé depuis `.env.example` (gitignored). SDK Admin Firebase testé et **initialisé avec succès** avec la vraie clé (`getMessagingClient()` ne lève plus d'erreur).
- **Ce qui n'est PAS encore testé** : l'envoi réel d'un message de bout en bout (device A → relais → FCM → device B) — nécessite deux appareils/émulateurs Android réellement appairés et le serveur relais lancé (`cd server && npm start`). Le SDK Admin s'initialise correctement, mais aucun message n'a encore été réellement envoyé.
- **iOS** : `GoogleService-Info.plist` déposé dans `ios/Runner/`, mais **pas encore intégré au projet Xcode** (le fichier doit normalement être ajouté aux ressources du bundle via Xcode — impossible à vérifier/faire depuis Windows, à faire à la prochaine session sur Mac).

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

---

## ✅ PHASE 3 — Features Principales — **TERMINÉE**

`flutter analyze` = 0 issue, `flutter test` = **32/32 tests passent** (24 unit + 8 widget), `dart format` appliqué.

### ⚠️ Décision d'architecture importante prise pendant cette phase
Un client mobile **ne peut jamais** appeler l'API FCM "send" directement (il faudrait embarquer une clé serveur privilégiée dans l'app — anti-pattern de sécurité explicitement interdit par le blueprint). Conséquences :
- Le token FCM du pair est désormais **embarqué dans le QR code de pairing** (`PairingQrPayload.fcmToken`, `core/pairing/qr_code_generator.dart` + `pairing_manager.dart` mis à jour ; `startPairing()` prend maintenant `localFcmToken` en paramètre) — permet la messagerie sans backend pour l'échange de clé.
- L'envoi effectif d'un message passe par `FcmRemoteDataSource` (`lib/features/messaging/data/datasources/fcm_remote_datasource.dart`) qui appelle `POST {relayBaseUrl}/api/send-message` — **ce relais (Phase 4) doit être déployé pour que l'envoi fonctionne réellement**. Le code compile et est testé, mais `sendMessage()` échouera tant que la Phase 4 n'est pas faite (URL par défaut `http://localhost:3000`, configurable via `--dart-define=RELAY_BASE_URL=...`).

### Feature Pairing
- [x] Domain : `entities/paired_device.dart`, `repositories/pairing_repository.dart`, usecases `generate_pairing_code`/`validate_pairing`/`get_paired_device`
- [x] Data : `datasources/pairing_local_datasource.dart` (wrap `PairingManager`+`FcmService`), `repositories/pairing_repository_impl.dart`
- [x] Presentation : `pairing_bloc.dart`/`pairing_event.dart`/`pairing_state.dart` (états `PairingInitial`→`GeneratingCode`→`QrCodeGenerated`→`WaitingValidation`→`PairingSuccess`/`PairingError`), widgets `qr_code_display.dart`/`fingerprint_badge.dart`, pages `pairing_page.dart`/`qr_scanner_page.dart` (via `mobile_scanner`)
- [x] Le fingerprint reste calculé **par device sur sa propre clé publique** (pas combiné A+B), confirmation manuelle utilisateur via `ConfirmPairingEvent` avant `PairingSuccess`
- [x] `PairingBloc` prend un callback `RegisterPeerSecret` (typedef) pour notifier la feature Messaging sans import croisé direct — câblé dans `service_locator.dart`

### Feature Messaging
- [x] Domain : `entities/message.dart`, `repositories/messaging_repository.dart`, usecases `send_message`/`receive_message`/`auto_delete_message`
- [x] Data : `models/message_payload.dart` (format wire FCM), `datasources/fcm_remote_datasource.dart` (relais), `datasources/message_local_datasource.dart` (RAM only, possède et construit son propre `NotificationHandler` en interne pour éviter une dépendance circulaire), `repositories/messaging_repository_impl.dart`
- [x] **Décision** : pas de `message_model.dart` séparé (structure.txt le prévoyait) — aurait été une pure duplication de l'entité domaine sans besoin de sérialisation réelle ; simplification volontaire
- [x] Presentation : `messaging_bloc.dart` (écoute `incomingMessages`/`expiredMessageIds` en continu), widgets `message_input_field.dart`/`send_status_indicator.dart`/`ephemeral_timer.dart`/`message_popup.dart` (FLAG_SECURE), pages `send_message_page.dart`/`message_received_page.dart`
- [x] Limite connue documentée dans le code : `message_local_datasource.dart` ne garde qu'**un message actif par expéditeur** (mapping sender→dernier id) — suffisant pour le modèle "popup one-shot" actuel, à revoir si on veut une boîte de réception multi-messages

### FLAG_SECURE (anti-capture d'écran)
- [x] `lib/shared/utils/screen_security_service.dart` — MethodChannel `leak/screen_security`
- [x] `android/app/.../MainActivity.kt` — implémentation native (`FLAG_SECURE` set/clear)
- [x] Branché dans `message_popup.dart` (enable au mount, disable au dismount)
- ⚠️ **iOS n'a pas d'équivalent** : aucune API ne permet de bloquer une capture d'écran (seulement de la détecter après coup) — `enable()`/`disable()` sont des no-op sur iOS, limitation Apple documentée dans le code, pas un bug

### Feature Settings
- [x] Volontairement minimale (pas de bloc ni de couche data — structure.txt n'en prévoit pas) : `AppSettings` + `SettingsStore` (RAM only) + `UpdateSettings` dans un seul fichier `update_settings.dart`
- [x] Widgets `auto_delete_timer_slider.dart` (30-120s) / `screenshot_blocker_toggle.dart`, page `settings_page.dart`

### Config & navigation
- [x] `lib/config/env_config.dart` — `relayBaseUrl` (pas de secrets)
- [x] `lib/config/service_locator.dart` — GetIt, tout le graphe de dépendances câblé (core → data → domain → bloc), `PairingBloc`/`MessagingBloc` en singletons pour survivre à la navigation
- [x] `lib/config/routes.dart` — routes nommées `/` (pairing) et `/settings` ; `SendMessagePage` atteinte via push direct (nécessite l'argument `PairedDevice`, pas compatible route nommée simple)
- [x] `lib/main.dart` réécrit (l'ancien scaffold compteur Flutter a été supprimé) — `Firebase.initializeApp()` entouré d'un try/catch (Firebase pas encore configuré, voir plus haut) ; popup de message affiché en overlay `Stack` au-dessus de l'écran courant via `MaterialApp.builder`, pour recevoir un message à tout moment quel que soit l'écran actif
- [x] `test/widget_test.dart` (scaffold counter par défaut) supprimé — obsolète, remplacé par `test/widget/message_popup_test.dart` (5 tests, mock du MethodChannel FLAG_SECURE) et `test/widget/qr_code_display_test.dart` (3 tests)

**⚠️ Rappel (obsolète, résolu depuis)** : ce paragraphe notait que `flutter run` ne démarrerait pas sans Firebase configuré ni SDK Android — **les deux sont résolus** (voir sections Environnement / Configuration Firebase plus haut). Conservé ici pour l'historique.

**Prochaine étape immédiate au retour** : Phase 4 (backend relais Node.js/Redis) pour rendre l'envoi de message réellement fonctionnel, OU finaliser Firebase + Android SDK pour tester Phases 1-3 sur device/émulateur.

## ✅ PHASE 4 — Backend relais (Node.js) — **TERMINÉE (code)**, ⚠️ pas encore déployée/testée en conditions réelles

`npm test` dans `server/` = **10/10 tests passent** (`node --test`, aucune dépendance de test ajoutée).

### Correction rétroactive Phase 3 (faite en tout premier, avant d'écrire le serveur)
Le client envoyait `toDeviceId` (UUID éphémère de pairing) au lieu du vrai token FCM — inutilisable côté serveur sans registre. Corrigé : le client envoie maintenant directement `toFcmToken` (qu'il possède déjà depuis l'échange QR pendant le pairing). `recipientDeviceId` a été retiré de toute la chaîne (`MessagingRepository`/`SendMessage`/`MessagingBloc`/`SendMessagePage`) car il n'était plus utilisé nulle part → le relais est **stateless** pour le chemin d'envoi principal. Fichiers Flutter modifiés : `fcm_remote_datasource.dart`, `messaging_repository_impl.dart`, `messaging_repository.dart`, `send_message.dart`, `messaging_event.dart`, `messaging_bloc.dart`, `send_message_page.dart`. `flutter analyze`/`flutter test` revalidés (32/32) après coup.

### Dépendances
Versions du blueprint (`express ^4.19.2`, `firebase-admin ^12.3.1`, `redis ^4.7.0`) obsolètes et tirant des CVE transitives → mises à jour vers les dernières stables : `express ^5.2.1`, `firebase-admin ^14.2.0`, `redis ^6.2.0`, `dotenv ^17.4.2`. Il reste 6 vulnérabilités "moderate" `npm audit` — toutes transitives via `google-gax`/`@google-cloud/storage` (modules Firestore/Storage de `firebase-admin` que ce projet n'importe jamais, on n'utilise que `firebase-admin/messaging`) ; non bloquant, documenté ici plutôt que masqué.

### Fichiers
- [x] `server/src/app.js` — construit l'app Express **sans** l'écouter (testable), accepte une injection de dépendance pour les tests (`messageRouterDeps`)
- [x] `server/src/index.js` — point d'entrée réel, appelle `app.listen()`
- [x] `server/src/config/firebase_admin.js` — init paresseuse du SDK Admin (ne plante pas à l'import si pas encore configuré, seulement au premier envoi réel)
- [x] `server/src/config/redis_client.js` — connexion paresseuse (le chemin d'envoi de message ne touche jamais Redis)
- [x] `server/src/models/device_token.js` — registre optionnel `device:{id}` en Redis, TTL 24h
- [x] `server/src/middleware/auth_middleware.js` — garde-fou clé API partagée (`RELAY_API_KEY`), pas une authentification utilisateur (l'app n'a pas de comptes) — juste anti-abus pour ne pas laisser n'importe qui spammer des notifications via ton projet Firebase
- [x] `server/src/routes/pairing_routes.js` — `POST /api/register-device`, `GET /api/device/:deviceId` (registre optionnel)
- [x] `server/src/routes/token_refresh_routes.js` — `PUT /api/device/:deviceId/token` (rotation du token FCM pour un device déjà enregistré)
- [x] `server/src/routes/message_routes.js` — `POST /api/send-message` (**⚠️ écart vs structure.txt** : ce fichier n'était pas prévu — `send-message` ne collait naturellement ni à `pairing_routes.js` ni à `token_refresh_routes.js`, donc fichier dédié plutôt que casé de force)
- [x] `server/Dockerfile` + `server/docker-compose.yml` (Redis + relay) — pas prévu explicitement comme fichier séparé par structure.txt mais nécessaire pour que `docker-compose.yml`'s `build: .` fonctionne
- [x] `server/.env.example`, `.gitignore` racine complété (`server/firebase-service-account.json`)
- [x] Tests : `server/test/auth_middleware.test.js` (3), `server/test/app.test.js` (7 — health check, validations 400, envoi réussi avec client FCM factice injecté, échec FCM → 502, garde API key → 401)
- [x] **Décision** : pas de `message_model.dart`-like séparé côté serveur non plus ; pas de fichier `auth_middleware` complexe avec JWT/sessions — l'app n'a aucun compte utilisateur, donc une simple clé API partagée suffit et reste cohérent avec "pas de sur-ingénierie"

### Ce qui reste pour que l'envoi de message fonctionne end-to-end
- [ ] Créer le projet Firebase (voir section Environnement ci-dessus) et déposer `server/firebase-service-account.json`
- [ ] `cd server && cp .env.example .env` puis remplir `FIREBASE_SERVICE_ACCOUNT_PATH` (et `RELAY_API_KEY` recommandé dès qu'exposé publiquement)
- [ ] Lancer en local : `npm start` (ou `docker compose up` si Redis nécessaire pour le registre optionnel — pas requis pour l'envoi simple)
- [ ] Configurer `RELAY_BASE_URL` côté Flutter (`lib/config/env_config.dart`, via `--dart-define=RELAY_BASE_URL=https://...`) pour pointer vers le relais déployé
- [ ] Test end-to-end réel jamais fait (nécessite Firebase + Android SDK + deux devices/émulateurs appairés) — tout le reste (unit/widget/serveur) est vert

## 🔶 PHASE 5 — Sideloading & Déploiement — **Android TERMINÉE et validée par build réel**, iOS écrite mais non testée (pas de Mac)

### Décision produit prise en cours de route
Masquer complètement l'icône (pas de `LAUNCHER intent`) casse le confort de dev (impossible de taper sur l'icône). Décision (confirmée avec l'utilisateur) : **deux flavors Gradle** plutôt qu'un seul comportement figé :
- **`dev`** : icône visible ("Leak Dev"), `applicationId` avec suffixe `.dev` → installable côté à côté avec `stealth` sur le même appareil, pour tester confortablement au quotidien.
- **`stealth`** : **aucune icône lanceur**, nom d'app neutre ("Notes" par défaut, configurable via `-PstealthAppName=...`), ouverture uniquement via le deep link `ephemeral://pair` ou `adb shell am start`. C'est le build de distribution réelle.

### Android — validé par compilation réelle (pas juste écrit, réellement testé)
- [x] `android/app/build.gradle.kts` : `flavorDimensions`/`productFlavors` (dev/stealth), `buildFeatures.resValues = true` (requis pour les `resValue()` par flavor), signing config release conditionnelle lisant `android/key.properties` (fallback signature debug si absent)
- [x] `android/app/src/main/AndroidManifest.xml` : **pas de `LAUNCHER intent-filter`** (partagé par les deux flavors), ajout du filtre deep link `VIEW`+`DEFAULT`+`BROWSABLE`, `scheme="ephemeral"` `host="pair"` ; `android:label` pointe vers `@string/app_name` (fourni par flavor)
- [x] `android/app/src/dev/AndroidManifest.xml` : réinjecte le `LAUNCHER intent-filter` uniquement pour ce flavor (fusion de manifest Gradle standard)
- [x] `lib/config/deep_link_handler.dart` : écoute `ephemeral://` via `package:app_links` (`uriLinkStream` + `getInitialLink()`), câblé dans `main.dart` (navigue vers la page pairing) — ⚠️ non testé unitairement (même limite que `FcmService.initialize()` en Phase 2 : dépend d'un plugin à canal de plateforme, pas mockable simplement)
- [x] `android_sideload/generate_keystore.sh`, `build_apk.sh` (accepte un flavor en argument, défaut `stealth`), `install_apk.sh`
- [x] **`flutter build apk --debug --flavor dev`** → ✅ réussi, vérifié avec `aapt dump badging` : `launchable-activity` présente, label "Leak Dev", `applicationId=com.leak.app.leak.dev`
- [x] **`flutter build apk --release --flavor stealth`** → ✅ réussi (65.3 Mo), vérifié avec `aapt` : **aucune** `launchable-activity`, label "Notes", `applicationId=com.leak.app.leak` (sans suffixe), filtre deep link `ephemeral://pair` confirmé présent dans le manifest compilé
- [x] Toujours signé avec la clé **debug** (pas de `android/key.properties` généré — nécessite une action utilisateur interactive via `android_sideload/generate_keystore.sh`, mots de passe non générés automatiquement)

### Bugs réels rencontrés et corrigés pendant la validation (pas seulement écrits à l'aveugle)
1. **Erreur de compilation Gradle Kotlin DSL** (`Unresolved reference 'util'/'io'`) : la logique de lecture de `key.properties` était imbriquée dans le bloc `android { }`, provoquant un conflit de résolution de nom. Déplacée au niveau supérieur du script (imports `java.io.FileInputStream`/`java.util.Properties` explicites) — pattern standard Flutter.
2. **`resValues` désactivé par défaut** dans les versions récentes d'AGP → `EvalIssueException` sur les `resValue()` par flavor. Fix : `buildFeatures { resValues = true }`.
3. **Conflit de version réel** : `flutter_secure_storage` 11.x exige `compileSdk 37`, mais **AGP 9.0.1** (celui configuré dans `android/settings.gradle.kts`) ne supporte que jusqu'à `compileSdk 36` ("the maximum recommended compile SDK version for Android Gradle plugin 9.0.1 is 36" — message Gradle explicite). Fix : `pubspec.yaml` épinglé sur `flutter_secure_storage: ^10.3.1` (compileSdk 36) plutôt que de forcer `compileSdk 37` qui aurait échoué de toute façon avec cette version d'AGP.
4. **Disque plein (0 octet libre) pendant le build `stealth` release** → échec avec erreur explicite "Espace insuffisant sur le disque". Causé par l'accumulation du dossier `build/` (2,8 Go) pendant les tentatives successives + téléchargement des plateformes SDK/NDK/CMake par Gradle. Résolu en supprimant `build/` (régénérable, gitignoré) → 21 Go libérés. **Point de vigilance pour la suite** : surveiller l'espace disque avant/pendant les builds release (AAB/App Bundle, build iOS, etc. peuvent consommer plusieurs Go).
5. **SDK cmdline-tools** toujours pas installé par Android Studio malgré son lancement → téléchargé et installé manuellement (`commandlinetools-win-13114758_latest.zip` → `sdk/cmdline-tools/latest/`), licences acceptées via `flutter doctor --android-licenses`.

### iOS — code écrit, non testé (bloqué : pas de Mac disponible)
- [x] `ios/Runner/Info.plist` : `CFBundleDisplayName` = "Notes" (neutre, changeable librement — iOS n'a aucun moyen de masquer complètement une app comme Android, seulement de la renommer), `CFBundleURLTypes` ajouté pour le scheme `ephemeral`
- [x] `ios_sideload/create_ipa.sh`, `install_ipa.sh`, `ExportOptions.plist` (méthode `development`, `teamID` placeholder à remplacer)
- [ ] **Jamais exécuté/compilé** — nécessite macOS + Xcode. Pas de flavor iOS équivalent au dev/stealth Android configuré (nécessiterait des schémas Xcode dupliqués, impraticable à préparer à l'aveugle sans pouvoir les tester)

### Reste à faire pour un vrai sideload complet
- [ ] `android_sideload/generate_keystore.sh` à exécuter par l'utilisateur (mots de passe interactifs, pas automatisable) pour une vraie signature release persistante
- [ ] Installer sur un vrai device/émulateur (`android_sideload/install_apk.sh`) — jamais fait, seule la compilation a été validée
- [ ] Tester le deep link réellement sur device : `adb shell am start -a android.intent.action.VIEW -d "ephemeral://pair"`
- [ ] iOS : tout le Phase 5 iOS sur un Mac avec Xcode + compte développeur Apple

---

## 🔒 Rappels sécurité non-négociables (à ne jamais casser)

- Zéro persistance disque pour messages/logs (RAM only)
- Chiffrement E2E systématique, nonces jamais réutilisés
- Pas de clé de chiffrement en dur / stockée sur disque
- `avoid_print` actif → utiliser `logger_service`, jamais `print()`/`debugPrint()` avec du contenu sensible
- FLAG_SECURE sur les popups de message (anti-screenshot)
