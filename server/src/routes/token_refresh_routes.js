import { Router } from 'express';
import { getDeviceToken, saveDeviceToken } from '../models/device_token.js';

export const tokenRefreshRouter = Router();

/**
 * FCM tokens rotate periodically. A device previously registered via
 * POST /register-device calls this to keep its registry entry (and
 * TTL) current without re-pairing from scratch.
 */
tokenRefreshRouter.put('/device/:deviceId/token', async (req, res) => {
  const { fcmToken } = req.body ?? {};
  if (!fcmToken) {
    res.status(400).json({ error: 'fcmToken is required' });
    return;
  }
  const existing = await getDeviceToken(req.params.deviceId);
  if (!existing) {
    res.status(404).json({ error: 'device not found or expired' });
    return;
  }
  await saveDeviceToken(req.params.deviceId, { ...existing, fcmToken });
  res.json({ status: 'refreshed' });
});
