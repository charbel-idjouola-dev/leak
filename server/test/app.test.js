import assert from 'node:assert/strict';
import { after, before, test } from 'node:test';
import { createApp } from '../src/app.js';

let server;
let baseUrl;
const sentMessages = [];

before(async () => {
  delete process.env.RELAY_API_KEY;

  const fakeMessaging = {
    send: async (message) => {
      if (message.token === 'invalid-token') {
        throw new Error('registration-token-not-registered');
      }
      sentMessages.push(message);
      return `projects/fake/messages/${sentMessages.length}`;
    },
  };

  const app = createApp({ messageRouterDeps: { getMessaging: () => fakeMessaging } });
  server = app.listen(0);
  await new Promise((resolve) => server.once('listening', resolve));
  baseUrl = `http://127.0.0.1:${server.address().port}`;
});

after(async () => {
  await new Promise((resolve) => server.close(resolve));
});

test('GET /health returns ok', async () => {
  const res = await fetch(`${baseUrl}/health`);
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), { status: 'ok' });
});

test('POST /api/send-message rejects a request missing required fields', async () => {
  const res = await fetch(`${baseUrl}/api/send-message`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ toFcmToken: 'abc' }),
  });
  assert.equal(res.status, 400);
});

test('POST /api/send-message forwards the encrypted payload to FCM as-is', async () => {
  const encryptedPayload = { senderId: 'alice-id', payload: '{"c":"..","n":"..","m":".."}' };

  const res = await fetch(`${baseUrl}/api/send-message`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ toFcmToken: 'bob-token', encryptedPayload }),
  });
  const body = await res.json();

  assert.equal(res.status, 202);
  assert.equal(body.status, 'sent');
  assert.ok(body.deliveryId);

  const lastSent = sentMessages.at(-1);
  assert.equal(lastSent.token, 'bob-token');
  assert.deepEqual(lastSent.data, encryptedPayload);
});

test('POST /api/send-message returns 502 when FCM rejects the token', async () => {
  const res = await fetch(`${baseUrl}/api/send-message`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({
      toFcmToken: 'invalid-token',
      encryptedPayload: { senderId: 'x', payload: 'y' },
    }),
  });
  const body = await res.json();

  assert.equal(res.status, 502);
  assert.equal(body.status, 'failed');
});

test('POST /api/register-device rejects a request missing required fields', async () => {
  const res = await fetch(`${baseUrl}/api/register-device`, {
    method: 'POST',
    headers: { 'content-type': 'application/json' },
    body: JSON.stringify({ deviceId: 'only-this' }),
  });
  assert.equal(res.status, 400);
});

test('requests are rejected when RELAY_API_KEY is set and no key is provided', async () => {
  process.env.RELAY_API_KEY = 'test-key';
  try {
    const res = await fetch(`${baseUrl}/api/send-message`, {
      method: 'POST',
      headers: { 'content-type': 'application/json' },
      body: JSON.stringify({ toFcmToken: 'x', encryptedPayload: { a: 'b' } }),
    });
    assert.equal(res.status, 401);
  } finally {
    delete process.env.RELAY_API_KEY;
  }
});
