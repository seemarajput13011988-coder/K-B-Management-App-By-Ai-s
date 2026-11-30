import express from 'express';
import { readFile } from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const app = express();
app.disable('x-powered-by');
app.use(express.json({ limit: '32kb' }));
const root = path.dirname(fileURLToPath(import.meta.url));
const APP_ID = 'kandbnet.designlab';
const BASE_URL = process.env.RENDER_EXTERNAL_URL || 'https://kb-design-test-ota.onrender.com';
let cache = { until: 0, manifest: null, bundleUrl: null };

app.get('/healthz', async (_req, res) => {
  let version = null;
  try {
    const manifest = JSON.parse(await readFile(path.join(root, 'public', 'ota-manifest.json'), 'utf8'));
    version = manifest.version || null;
  } catch { /* A first OTA bundle may not have been published yet. */ }
  res.status(200).json({ status: 'ok', service: 'kb-design-test-ota', appId: APP_ID, version });
});

app.get('/bundles/current.zip', async (_req, res) => {
  res.set('Cache-Control', 'no-store, max-age=0');
  res.type('application/zip');
  res.sendFile(path.join(root, 'public', 'nexus-design-test.zip'), error => {
    if (error && !res.headersSent) res.status(404).json({ message: 'No design-test OTA bundle has been published yet.' });
  });
});

async function getRelease() {
  if (cache.until > Date.now() && cache.manifest && cache.bundleUrl) return cache;
  const manifest = JSON.parse(await readFile(path.join(root, 'public', 'ota-manifest.json'), 'utf8'));
  if (manifest.appId !== APP_ID || !/^\\d+\\.\\d+\\.\\d+$/.test(manifest.version || '') || !/^[a-f0-9]{64}$/i.test(manifest.checksum || '')) {
    throw new Error('The design-test OTA manifest failed validation.');
  }
  const bundleUrl = BASE_URL + '/bundles/current.zip';
  cache = { until: Date.now() + 30000, manifest, bundleUrl };
  return cache;
}

app.post('/api/app-updates/check', async (req, res) => {
  res.set('Cache-Control', 'no-store, max-age=0');
  const info = req.body || {};
  if (info.app_id !== APP_ID || info.platform !== 'android') {
    return res.status(400).json({ message: 'Unsupported design-test app or platform.' });
  }
  try {
    const release = await getRelease();
    const current = typeof info.version_name === 'string' ? info.version_name : '';
    const a = current.match(/^\\d+\\.\\d+\\.\\d+$/) ? current.split('.').map(Number) : [0, 0, 0];
    const b = release.manifest.version.split('.').map(Number);
    const comparison = a[0] - b[0] || a[1] - b[1] || a[2] - b[2];
    if (comparison >= 0) return res.status(200).json({ message: 'No update is available.' });
    return res.status(200).json({ version: release.manifest.version, url: release.bundleUrl, checksum: release.manifest.checksum });
  } catch (error) {
    console.error('[DESIGN_TEST_OTA]', error instanceof Error ? error.message : 'Unknown error');
    return res.status(503).json({ message: 'The design-test update service is not ready yet.' });
  }
});

const port = Number(process.env.PORT || 10000);
app.listen(port, '0.0.0.0', () => console.log('K&B design-test OTA listening on ' + port));
