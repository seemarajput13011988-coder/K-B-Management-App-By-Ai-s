import http from 'node:http';
import { timingSafeEqual } from 'node:crypto';

const port = Number(process.env.PORT || 11435);
const upstream = process.env.OLLAMA_URL || 'http://ollama:11434';
const expectedToken = process.env.KB_AI_INTERNAL_TOKEN || '';

function authorized(value = '') {
  if (!expectedToken || expectedToken.length < 32) return false;
  const supplied = value.startsWith('Bearer ') ? value.slice(7) : '';
  const a = Buffer.from(expectedToken);
  const b = Buffer.from(supplied);
  return a.length === b.length && timingSafeEqual(a, b);
}

const server = http.createServer(async (req, res) => {
  res.setHeader('Cache-Control', 'no-store');
  res.setHeader('X-Content-Type-Options', 'nosniff');

  if (req.method === 'GET' && req.url === '/healthz') {
    res.writeHead(expectedToken.length >= 32 ? 200 : 503, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ status: expectedToken.length >= 32 ? 'ready' : 'misconfigured', service: 'kb-private-ai-gateway' }));
    return;
  }

  if (req.method !== 'POST' || req.url !== '/api/chat') {
    res.writeHead(404, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Route not found.' }));
    return;
  }

  if (!authorized(String(req.headers.authorization || ''))) {
    res.writeHead(401, { 'Content-Type': 'application/json' });
    res.end(JSON.stringify({ error: 'Unauthorized.' }));
    return;
  }

  const chunks = [];
  let size = 0;
  try {
    for await (const chunk of req) {
      size += chunk.length;
      if (size > 128 * 1024) {
        res.writeHead(413, { 'Content-Type': 'application/json' });
        res.end(JSON.stringify({ error: 'Request is too large.' }));
        return;
      }
      chunks.push(chunk);
    }
    const body = Buffer.concat(chunks).toString('utf8');
    const parsed = JSON.parse(body);
    if (!parsed || typeof parsed.model !== 'string' || !Array.isArray(parsed.messages) || parsed.messages.length < 1 || parsed.messages.length > 12) {
      res.writeHead(400, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'Invalid chat request.' }));
      return;
    }
    const response = await fetch(upstream + '/api/chat', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body,
      signal: AbortSignal.timeout(75_000)
    });
    const responseBody = await response.text();
    res.writeHead(response.status, { 'Content-Type': 'application/json' });
    res.end(responseBody.slice(0, 128 * 1024));
  } catch (error) {
    const message = error instanceof Error ? error.name : 'unknown';
    console.error('[KB_AI_GATEWAY_ERROR]', message);
    if (!res.headersSent) {
      res.writeHead(503, { 'Content-Type': 'application/json' });
      res.end(JSON.stringify({ error: 'The private K&B model service is unavailable.' }));
    }
  }
});

server.listen(port, '0.0.0.0', () => {
  console.log('K&B private AI gateway listening on port ' + port);
});
