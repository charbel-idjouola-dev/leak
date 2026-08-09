# 📱 PROJET LEAK - Résumé Rapide pour IA

## Quoi ?
**Leak** est une application mobile Flutter (Android/iOS) de messagerie **one-shot éphémère** : envoi/réception de messages sans stockage persistant, sans numéro de téléphone, sans trace.

## Pourquoi ?
Besoin de communication confidentielle et urgente qui **disparaît** après lecture. Pas de base de données, pas d'historique, pas de preuves.

## Comment ?
- **Appairage** : UUID temporaire + QR code + fingerprint visuel (4 caractères)
- **Envoi** : Message chiffré E2E (libsodium/ChaCha20) → FCM notification
- **Réception** : PopUp éphémère (60s max) → auto-efface après fermeture ou timeout
- **Architecture** : Clean Architecture (Presentation ← Domain → Data)
- **Backend** : Optionnel (Node.js relay FCM + Redis 24h TTL)
- **Distribution** : Sideloading uniquement (APK/IPA)

## Points Non-Négociables
✅ Zéro persistance (RAM only)  
✅ Chiffrement E2E obligatoire  
✅ Modularité stricte (Clean Architecture)  
✅ Tests pour core/ & domain/  
✅ Anti-screenshot & FLAG_SECURE  
✅ Aucune clé stockée sur disque  

## Phases (Ordre d'Exécution)
1. **Setup** (Firebase, Git, linter)
2. **Core Services** (crypto, FCM, pairing, logger)
3. **Features** (UI Pairing, Messaging, Settings)
4. **Backend optionnel** (relay)
5. **Sideload** (APK/IPA)

## Ton & Approche
- Modulaire & maintenable (debug facile)
- Minimaliste & discret (UX épurée)
- Sécurisé par défaut
- Code testé & documenté
- Pas de "gold plating"

## Commandes Clés
```bash
flutter create leak
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

---

**C'est tout. Utilise ce résumé pour calibrer ton IA sur le projet.**
