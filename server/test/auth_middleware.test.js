import assert from 'node:assert/strict';
import { after, test } from 'node:test';
import { requireRelayApiKey } from '../src/middleware/auth_middleware.js';

function fakeReq(headerValue) {
  return { header: () => headerValue };
}

function fakeRes() {
  const res = { statusCode: null, body: null };
  res.status = (code) => {
    res.statusCode = code;
    return res;
  };
  res.json = (body) => {
    res.body = body;
    return res;
  };
  return res;
}

test('requireRelayApiKey', async (t) => {
  const originalKey = process.env.RELAY_API_KEY;

  after(() => {
    process.env.RELAY_API_KEY = originalKey;
  });

  await t.test('allows every request when no key is configured', () => {
    delete process.env.RELAY_API_KEY;
    let nextCalled = false;
    requireRelayApiKey(fakeReq(undefined), fakeRes(), () => {
      nextCalled = true;
    });
    assert.equal(nextCalled, true);
  });

  await t.test('rejects a request with a missing or wrong key', () => {
    process.env.RELAY_API_KEY = 'super-secret';
    const res = fakeRes();
    let nextCalled = false;
    requireRelayApiKey(fakeReq('wrong'), res, () => {
      nextCalled = true;
    });
    assert.equal(nextCalled, false);
    assert.equal(res.statusCode, 401);
  });

  await t.test('allows a request with the correct key', () => {
    process.env.RELAY_API_KEY = 'super-secret';
    let nextCalled = false;
    requireRelayApiKey(fakeReq('super-secret'), fakeRes(), () => {
      nextCalled = true;
    });
    assert.equal(nextCalled, true);
  });
});
