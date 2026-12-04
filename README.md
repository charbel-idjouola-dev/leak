# 🔐 Leak

**Ephemeral, end-to-end encrypted one-shot messaging — Flutter (Android / iOS) + Node.js relay**

Leak sends a single private message from one phone to another and leaves nothing behind: no account, no phone number, no message history. The message is encrypted on the sender's device, shown once on the recipient's screen, then wiped from memory.

> **Status:** work in progress — see [Project status](#-project-status) below.

---

## ✨ Features

- **No account, no phone number** — two devices pair by scanning a QR code
- **Visual fingerprint check** — a 4-character code, shown on both screens, confirms that nobody intercepted the pairing
- **End-to-end encryption** — the relay server only forwards ciphertext it cannot read
- **Self-destructing messages** — the message appears in a pop-up with a countdown (30 to 120 s, 60 s by default), then disappears
- **Zero persistence** — messages, keys and logs live in RAM only and are overwritten when wiped
- **Screenshot protection** — the message pop-up blocks screenshots and screen recording (Android `FLAG_SECURE`)
- **Discreet build** — an Android build flavour with a neutral app name and no launcher icon, opened through an `ephemeral://pair` deep link

---

## 🛡️ Security design

| Layer | Choice |
|---|---|
| Key exchange | X25519 |
| Message encryption | ChaCha20-Poly1305 (AEAD), a fresh random nonce for every message |
| Key derivation | HKDF (message keys) · Argon2id (password-based keys) |
| Key storage | RAM only, buffers overwritten on wipe — never written to disk |
| Pairing | Temporary UUID + public key + fingerprint, exchanged through a QR code |
| Transport | Firebase Cloud Messaging, through a stateless relay |

---

## 🏗️ Architecture

```
┌──────────────┐   ciphertext    ┌─────────────────┐   push    ┌──────────────┐
│  Phone A     │ ──────────────▶ │  Relay (Node)   │ ────────▶ │  Phone B     │
│  encrypts    │                 │  Express + FCM  │   (FCM)   │  decrypts,   │
│  (Flutter)   │                 │  cannot decrypt │           │  shows once  │
└──────────────┘                 └─────────────────┘           └──────────────┘
```

**Mobile app (Flutter)** — Clean Architecture (presentation / domain / data) per feature (`pairing`, `messaging`, `settings`), state management with BLoC, dependency injection with `get_it`.

**Relay server (Node.js)** — a mobile app cannot call the FCM send API without embedding a privileged server key, so this small relay does it instead. The send path is **stateless**; an optional device registry uses Redis with a 24 h TTL. A shared API key protects the relay against abuse.

```
lib/
├── core/        crypto · pairing · fcm · logger
├── features/    pairing · messaging · settings   (presentation / domain / data)
├── shared/      theme · widgets · utils · constants
└── config/      routes · deep links · service locator · environment
server/          Express relay · Firebase Admin · Redis · Docker
test/            unit + widget tests
```

---

## 🧰 Tech stack

| | |
|---|---|
| **Mobile** | Flutter · Dart · flutter_bloc · get_it · cryptography · firebase_messaging · mobile_scanner · qr_flutter · app_links |
| **Server** | Node.js · Express 5 · firebase-admin · Redis · Docker / Docker Compose |
| **Quality** | `flutter analyze` (strict lint rules) · `flutter test` · `node --test` |

---

## ✅ Tests

| Part | Result |
|---|---|
| Flutter — unit + widget tests (crypto, pairing, logger, secure storage, notifications, UI) | **32 / 32 passing** |
| Relay server — API and auth tests | **10 / 10 passing** |

```bash
flutter test               # mobile app
cd server && npm test      # relay server
```

---

## 📍 Project status

| Area | Status |
|---|---|
| Core services (crypto, pairing, logger, FCM) | ✅ Done and tested |
| Features (pairing, messaging, settings UI) | ✅ Done and tested |
| Relay server | ✅ Code done and tested — not deployed yet |
| Android build (`dev` and discreet flavours) | ✅ Builds verified |
| End-to-end message between two real devices | ⏳ Not tested yet |
| iOS | ⏳ Code written, not built or tested yet (requires macOS + Xcode) |

---

## 🚀 Getting started

**Prerequisites:** Flutter 3.x, Node.js 20+, a Firebase project with Cloud Messaging enabled.

```bash
# 1. Mobile app
flutter pub get
flutter run --flavor dev --dart-define=RELAY_BASE_URL=http://<your-relay-host>:3000

# 2. Relay server
cd server
cp .env.example .env          # then set FIREBASE_SERVICE_ACCOUNT_PATH and RELAY_API_KEY
npm install
npm start                     # or: docker compose up
```

**Android builds**

```bash
flutter build apk --debug --flavor dev           # visible icon, for development
flutter build apk --release --flavor stealth     # discreet build (no launcher icon)
```

Helper scripts for signing and installing are in `android_sideload/` and `ios_sideload/`.

---

<details>
<summary>🇫🇷 <b>Version française</b></summary>

<br>

**Leak** envoie un message privé unique d'un téléphone à un autre sans laisser de trace : ni compte, ni numéro de téléphone, ni historique. Le message est chiffré sur l'appareil de l'expéditeur, affiché une seule fois chez le destinataire, puis effacé de la mémoire.

**Fonctionnalités** : appairage par QR code avec empreinte visuelle de 4 caractères · chiffrement de bout en bout (X25519 + ChaCha20-Poly1305) · message éphémère avec compte à rebours (60 s par défaut) · aucune donnée écrite sur le disque · blocage des captures d'écran · version Android discrète.

**Architecture** : application Flutter en Clean Architecture avec BLoC, et serveur relais Node.js / Express sans état qui transmet les notifications Firebase sans pouvoir lire les messages.

**Tests** : 32/32 côté Flutter, 10/10 côté serveur.

**État du projet** : services, interface et serveur terminés et testés, build Android validé. Restent à faire : le test réel entre deux téléphones, le déploiement du serveur et la version iOS.

</details>

---

**Author:** [Charbel Idjouola](https://github.com/charbel-idjouola-dev) · charbel.idjouola.dev@proton.me
