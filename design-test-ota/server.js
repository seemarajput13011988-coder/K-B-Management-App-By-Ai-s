import express from 'express';

const app = express();
app.disable('x-powered-by');
app.use(express.json({ limit: '32kb' }));
app.get('/healthz', (_req, res) => res.status(200).json({ status: 'ok', service: 'kb-design-test-ota' }));

const APP_ID = 'kandbnet.designlab';
const RELEASE_API = 'https://api.github.com/repos/seemarajput13011988-coder/K-B-Management-App-By-Ai-s/releases/tags/design-test-ota-latest';
let cache = { until: 0, manifest: null, bundleUrl: null };

async function getRelease() {
  if (cache.until > Date.now() && cache.manifest && cache.bundleUrl) return cache;
  const response = await fetch(RELEASE_API, {
    headers: { Accept: 'application/vnd.github+json', 'X-GitHub-Api-Version': '2022-11-28' },
    signal: AbortSignal.timeout(12000),
  });
  if (!response.ok) throw new Error('No design-test OTA release is published yet.');
  const release = await response.json();
  const manifestAsset = (release.assets || []).find(asset => asset.name === 'ota-manifest.json' && asset.state === 'uploaded');
  const bundleAsset = (release.assets || []).find(asset => asset.name === 'nexus-design-test.zip' && asset.state === 'uploaded');
  if (!manifestAsset || !bundleAsset) throw new Error('The design-test OTA release is incomplete.');
  const manifestResponse = await fetch(manifestAsset.browser_download_url, { signal: AbortSignal.timeout(12000) });
  if (!manifestResponse.ok) throw new Error('Could not read the design-test OTA manifest.');
  const manifest = await manifestResponse.json();
  if (manifest.appId !== APP_ID || !/^\d+\.\d+\.\d+$/.test(manifest.version || '') || !/^[a-f0-9]{64}$/i.test(manifest.checksum || '')) {
    throw new Error('The design-test OTA manifest failed validation.');
  }
  cache = { until: Date.now() + 60000, manifest, bundleUrl: bundleAsset.browser_download_url };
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
    const a = current.match(/^\d+\.\d+\.\d+$/) ? current.split('.').map(Number) : [0, 0, 0];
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
