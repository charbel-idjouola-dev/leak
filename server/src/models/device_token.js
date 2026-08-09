import { getRedisClient } from '../config/redis_client.js';

const KEY_PREFIX = 'device:';

function deviceTtlSeconds() {
  return Number(process.env.DEVICE_TTL_SECONDS ?? 86400);
}

/**
 * A registered device: its FCM token, public key, and fingerprint,
 * kept in Redis with a TTL so nothing here outlives the pairing
 * window indefinitely either - the relay carries no long-term state
 * of its own beyond this optional registry.
 */
export async function saveDeviceToken(deviceId, { fcmToken, publicKey, fingerprint }) {
  const redis = await getRedisClient();
  const value = JSON.stringify({
    fcmToken,
    publicKey,
    fingerprint,
    createdAt: Date.now(),
  });
  await redis.set(`${KEY_PREFIX}${deviceId}`, value, { EX: deviceTtlSeconds() });
}

export async function getDeviceToken(deviceId) {
  const redis = await getRedisClient();
  const raw = await redis.get(`${KEY_PREFIX}${deviceId}`);
  return raw ? JSON.parse(raw) : null;
}
