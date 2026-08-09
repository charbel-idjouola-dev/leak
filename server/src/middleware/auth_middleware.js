/**
 * Minimal shared-secret guard: without it, anyone who finds this
 * relay's URL could send arbitrary push notifications through your
 * Firebase project. This is not user authentication - the app has no
 * user accounts - just an abuse-prevention gate in front of a
 * privileged FCM sender.
 */
export function requireRelayApiKey(req, res, next) {
  const expected = process.env.RELAY_API_KEY;
  if (!expected) {
    // No key configured: gate disabled (local/dev use only).
    next();
    return;
  }
  const provided = req.header('x-relay-api-key');
  if (provided !== expected) {
    res.status(401).json({ error: 'unauthorized' });
    return;
  }
  next();
}
