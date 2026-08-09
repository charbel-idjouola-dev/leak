import { randomUUID } from 'node:crypto';
import { Router } from 'express';
import { getMessagingClient } from '../config/firebase_admin.js';

// Not one of the two route files structure.txt lists for this
// feature (pairing_routes.js / token_refresh_routes.js) - send-message
// is the actual message relay, distinct enough from both to warrant
// its own file rather than being awkwardly bolted onto either.

/**
 * Stateless relay: the client already has the recipient's FCM token,
 * exchanged during pairing itself over the QR code (see
 * PROGRESS.md), so this never needs a device lookup. It exists only
 * because a mobile client can never call the FCM send API directly
 * without shipping a privileged server key inside the app.
 *
 * `getMessaging` is injectable so tests can supply a fake instead of
 * a real Firebase Admin client.
 */
export function createMessageRouter({ getMessaging = getMessagingClient } = {}) {
  const router = Router();

  router.post('/send-message', async (req, res) => {
    const { toFcmToken, encryptedPayload } = req.body ?? {};
    if (!toFcmToken || !encryptedPayload) {
      res.status(400).json({ error: 'toFcmToken and encryptedPayload are required' });
      return;
    }

    const deliveryId = randomUUID();
    try {
      await getMessaging().send({
        token: toFcmToken,
        // FCM data payloads must be a flat string map - encryptedPayload
        // is already exactly that (senderId + ciphertext, all base64/JSON
        // strings), never anything the relay could read plaintext from.
        data: encryptedPayload,
      });
      res.status(202).json({ status: 'sent', deliveryId });
    } catch (err) {
      res.status(502).json({ status: 'failed', deliveryId, error: err.message });
    }
  });

  return router;
}
