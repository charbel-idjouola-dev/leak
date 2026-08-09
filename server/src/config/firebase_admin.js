import { readFileSync } from 'node:fs';
import { cert, initializeApp } from 'firebase-admin/app';
import { getMessaging } from 'firebase-admin/messaging';

let messagingInstance;

/**
 * Lazily initializes the Firebase Admin SDK on first use, so importing
 * this module (e.g. from a test) doesn't require a service account to
 * be present.
 */
export function getMessagingClient() {
  if (!messagingInstance) {
    const serviceAccountPath = process.env.FIREBASE_SERVICE_ACCOUNT_PATH;
    if (!serviceAccountPath) {
      throw new Error(
        'FIREBASE_SERVICE_ACCOUNT_PATH is not set (see .env.example)',
      );
    }
    const serviceAccount = JSON.parse(
      readFileSync(serviceAccountPath, 'utf8'),
    );
    const app = initializeApp({ credential: cert(serviceAccount) });
    messagingInstance = getMessaging(app);
  }
  return messagingInstance;
}
