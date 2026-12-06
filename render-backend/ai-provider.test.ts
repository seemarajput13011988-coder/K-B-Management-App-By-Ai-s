import test from 'node:test';
import assert from 'node:assert/strict';
import { getSelfHostedAiConfig } from './ai-provider.js';

test('self-hosted K&B AI needs no third-party API key', () => {
  const config = getSelfHostedAiConfig({ KB_AI_BASE_URL: 'http://127.0.0.1:11434', KB_AI_MODEL: 'qwen2.5:3b' });
  assert.deepEqual(config, {
    baseUrl: 'http://127.0.0.1:11434',
    chatUrl: 'http://127.0.0.1:11434/api/chat',
    model: 'qwen2.5:3b',
    internalToken: ''
  });
});

test('self-hosted K&B AI is disabled cleanly until its model host is configured', () => {
  assert.equal(getSelfHostedAiConfig({}), null);
  assert.equal(getSelfHostedAiConfig({ KB_AI_BASE_URL: '' }), null);
});

test('rejects malformed or credential-bearing model host URLs', () => {
  assert.equal(getSelfHostedAiConfig({ KB_AI_BASE_URL: 'not-a-url' }), null);
  assert.equal(getSelfHostedAiConfig({ KB_AI_BASE_URL: 'ftp://example.com' }), null);
  assert.equal(getSelfHostedAiConfig({ KB_AI_BASE_URL: 'https://user:pass@example.com' }), null);
  assert.equal(getSelfHostedAiConfig({ KB_AI_BASE_URL: 'https://example.com/path?token=secret' }), null);
});

test('normalizes trailing slashes and applies a configurable default model', () => {
  const config = getSelfHostedAiConfig({ KB_AI_BASE_URL: 'https://ai.kandb.internal///', KB_AI_INTERNAL_TOKEN: 'x'.repeat(64) });
  assert.equal(config?.baseUrl, 'https://ai.kandb.internal');
  assert.equal(config?.chatUrl, 'https://ai.kandb.internal/api/chat');
  assert.equal(config?.model, 'qwen2.5:3b');
  assert.equal(config?.internalToken, '');
});

test('loads the private K&B service-to-service token without exposing it in the URL', () => {
  const config = getSelfHostedAiConfig({
    KB_AI_BASE_URL: 'https://ai.kandb.example',
    KB_AI_INTERNAL_TOKEN: 'private-service-token'
  });
  assert.equal(config?.internalToken, 'private-service-token');
  assert.equal(config?.chatUrl, 'https://ai.kandb.example/api/chat');
});

test('requires service authentication for non-local model hosts', () => {
  assert.equal(getSelfHostedAiConfig({ KB_AI_BASE_URL: 'https://ai.kandb.example' }), null);
  assert.notEqual(getSelfHostedAiConfig({ KB_AI_BASE_URL: 'https://ai.kandb.example', KB_AI_INTERNAL_TOKEN: 'x'.repeat(64) }), null);
});

test('rejects weak service tokens before attempting a remote model connection', () => {
  assert.equal(getSelfHostedAiConfig({ KB_AI_BASE_URL: 'https://ai.kandb.example', KB_AI_INTERNAL_TOKEN: 'too-short' }), null);
});
