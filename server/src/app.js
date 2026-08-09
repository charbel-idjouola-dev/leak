import express from 'express';
import { requireRelayApiKey } from './middleware/auth_middleware.js';
import { createMessageRouter } from './routes/message_routes.js';
import { pairingRouter } from './routes/pairing_routes.js';
import { tokenRefreshRouter } from './routes/token_refresh_routes.js';

/**
 * Builds the Express app without starting a listener, so it stays
 * importable from tests. `messageRouterDeps` lets tests inject a fake
 * Firebase messaging client instead of a real one.
 */
export function createApp({ messageRouterDeps } = {}) {
  const app = express();
  app.use(express.json());

  app.get('/health', (_req, res) => res.json({ status: 'ok' }));

  app.use('/api', requireRelayApiKey, pairingRouter);
  app.use('/api', requireRelayApiKey, tokenRefreshRouter);
  app.use('/api', requireRelayApiKey, createMessageRouter(messageRouterDeps));

  return app;
}
