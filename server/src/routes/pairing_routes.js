import { Router } from 'express';
import { getDeviceToken, saveDeviceToken } from '../models/device_token.js';

export const pairingRouter = Router();

/**
 * Optional device registry - not required for the core pairing/send
 * flow (the client already exchanges the FCM token directly over the
 * QR code), but useful if a device wants a stable, server-known
 * identity to later refresh its token from (see token_refresh_routes.js).
 */
pairingRouter.post('/register-device', async (req, res) => {
  const { deviceId, fcmToken, publicKey, fingerprint } = req.body ?? {};
  if (!deviceId || !fcmToken || !publicKey || !fingerprint) {
    res
      .status(400)
      .json({ error: 'deviceId, fcmToken, publicKey and fingerprint are required' });
    return;
  }
  await saveDeviceToken(deviceId, { fcmToken, publicKey, fingerprint });
  res.status(201).json({
    deviceId,
    tokenTTL: Number(process.env.DEVICE_TTL_SECONDS ?? 86400),
  });
});

pairingRouter.get('/device/:deviceId', async (req, res) => {
  const device = await getDeviceToken(req.params.deviceId);
  if (!device) {
    res.status(404).json({ error: 'device not found or expired' });
    return;
  }
  res.json({ fcmToken: device.fcmToken, publicKey: device.publicKey });
});
