export type SelfHostedAiConfig = {
  baseUrl: string;
  chatUrl: string;
  model: string;
  internalToken: string;
};

/**
 * K&B-owned inference host using the Ollama-compatible /api/chat contract.
 * No OpenAI key or third-party provider credentials are required.
 */
export function getSelfHostedAiConfig(env: Record<string, string | undefined>): SelfHostedAiConfig | null {
  const raw = (env.KB_AI_BASE_URL || '').trim();
  if (!raw) return null;
  try {
    const url = new URL(raw);
    if (!['http:', 'https:'].includes(url.protocol)) return null;
    if (url.username || url.password || url.search || url.hash) return null;
    const internalToken = (env.KB_AI_INTERNAL_TOKEN || '').trim();
    if (internalToken && internalToken.length < 32) return null;
    if (!internalToken && !['localhost', '127.0.0.1', '::1', '[::1]'].includes(url.hostname)) return null;
    const baseUrl = url.toString().replace(/\/+$/, '');
    return {
      baseUrl,
      chatUrl: baseUrl + '/api/chat',
      model: (env.KB_AI_MODEL || 'qwen2.5:3b').trim().slice(0, 100) || 'qwen2.5:3b',
      internalToken
    };
  } catch {
    return null;
  }
}
