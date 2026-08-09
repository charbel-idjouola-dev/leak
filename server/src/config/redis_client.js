import { createClient } from 'redis';

let client;
let connected = false;

/**
 * Lazily creates and connects the Redis client on first use, so
 * importing this module doesn't require Redis to be reachable (the
 * send-message path never touches it).
 */
export async function getRedisClient() {
  if (!client) {
    client = createClient({ url: process.env.REDIS_URL ?? 'redis://localhost:6379' });
    client.on('error', (err) => {
      console.error('[redis] connection error', err);
    });
  }
  if (!connected) {
    await client.connect();
    connected = true;
  }
  return client;
}
