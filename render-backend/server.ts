import express from 'express';
import { createHash, timingSafeEqual } from 'node:crypto';
import cors from 'cors';
import { apiHandler } from './api-handler.js';
import { handler as legacyHandler } from './legacy-routes.js';
import { runScheduledTickForAllNamespaces, startBackgroundJobs } from './jobs.js';
import { buildOtaDecision, isValidOtaManifest } from './ota.js';
import { firestore } from './firestore-adapter.js';
import { requestDataNamespace } from './route-path.js';
const app=express();
app.disable('x-powered-by');
app.set('trust proxy', 1);

// Only the known K&B production/staging sites may read API responses from a
// browser. Extra owner-approved origins can be added through CORS_ALLOWED_ORIGINS.
// Requests without an Origin header (native clients and server-to-server calls)
// are not blocked by CORS; API authentication remains mandatory for private data.
const defaultAllowedOrigins = [
  'https://kb-customer-nexus-migration-staging.onrender.com',
  'https://kandbnexus.web.app',
  'https://kandbnexus.firebaseapp.com',
  'https://kandbnetservice.in',
  'https://www.kandbnetservice.in',
];
const allowedOrigins = new Set([
  ...defaultAllowedOrigins,
  ...(process.env.CORS_ALLOWED_ORIGINS || '').split(',').map(value => value.trim()).filter(Boolean),
]);
app.use((req, res, next) => {
  res.setHeader('X-Content-Type-Options', 'nosniff');
  res.setHeader('X-Frame-Options', 'DENY');
  res.setHeader('Referrer-Policy', 'strict-origin-when-cross-origin');
  res.setHeader('Permissions-Policy', 'camera=(self), geolocation=(self), microphone=()');
  if (req.secure || req.get('x-forwarded-proto') === 'https') {
    res.setHeader('Strict-Transport-Security', 'max-age=31536000; includeSubDomains');
  }
  next();
});
app.use(cors({
  origin(origin, callback) {
    callback(null, !origin || allowedOrigins.has(origin));
  },
  methods: ['GET', 'POST', 'PUT', 'PATCH', 'DELETE', 'OPTIONS'],
  allowedHeaders: ['Content-Type', 'Authorization', 'X-KB-Data-Namespace'],
}));
// Evidence uploads are base64 encoded. One 2 MB photo plus one 8 MB video stays under this 16 MB JSON ceiling.
 // Other APIs retain the smaller 8 MB request limit; the admin-only portal video route has its own bounded limit.
app.use('/api/admin/video', express.json({ limit: '42mb' }));
app.use(['/api/tasks', '/api/complaints'], express.json({ limit: '16mb' }));
app.use(express.json({ limit: '8mb' }));

// The QA app explicitly opts into a separate qa__ Firestore namespace.
// No header (all existing production clients) always uses production collections.
app.use((req, res, next) => {
  const requested = String(req.get('x-kb-data-namespace') || '').trim().toLowerCase();
  if (!requested) return requestDataNamespace.run('production', () => next());
  if (requested !== 'preview') {
    res.status(400).json({ error: 'Unsupported K&B data namespace.' });
    return;
  }
  if (process.env.ENABLE_QA_NAMESPACE !== 'true') {
    res.status(503).json({ error: 'The isolated K&B preview environment is not enabled yet.' });
    return;
  }
  return requestDataNamespace.run('preview', () => next());
});

app.get('/api/_readycheck', async (_req, res) => {
  try {
    await firestore.collection('users').limit(1).get();
    res.setHeader('Cache-Control', 'no-store, max-age=0');
    res.status(200).json({ status: 'ready', database: 'reachable' });
  } catch (error) {
    const code = (error as { code?: unknown } | null)?.code;
    console.error('[K&B_READY_CHECK_FAILED]', JSON.stringify({ code: typeof code === 'string' || typeof code === 'number' ? code : 'unknown' }));
    res.setHeader('Cache-Control', 'no-store, max-age=0');
    res.status(503).json({ status: 'not_ready', error: 'K&B database access is unavailable. Check the Render service account permissions.' });
  }
});

let otaReleaseCache: { expiresAt: number; manifest: unknown; bundleUrl: string | null } | null = null;
async function getLatestOtaRelease() {
  if (otaReleaseCache && otaReleaseCache.expiresAt > Date.now()) return otaReleaseCache;
  // Read the manifest via the latest-release alias, then pin the bundle to its
  // immutable release tag. The active OTA workflow prefixes tags with kb-nexus-ota-.
  const releaseBase = 'https://github.com/seemarajput13011988-coder/K-B-Management-App-By-Ai-s/releases/latest/download';
  const manifestResponse = await fetch(releaseBase + '/ota-manifest.json', {
    headers: { Accept: 'application/json' },
    signal: AbortSignal.timeout(12000),
  });
  if (!manifestResponse.ok) {
    throw new Error('The latest OTA release manifest could not be read (HTTP ' + manifestResponse.status + ').');
  }
  const manifest = await manifestResponse.json();
  if (!isValidOtaManifest(manifest)) throw new Error('The OTA release manifest failed validation.');
  // Serve the archive through this API instead of sending Android directly to
  // GitHub's multi-host release redirect. Some Android networks/WebViews stall
  // on the redirect even when the update-check API itself is reachable.
  const bundleUrl = 'https://kandb-management-nexus-api-zv7f.onrender.com/api/app-updates/bundle/' + manifest.version;
  otaReleaseCache = { expiresAt: Date.now() + 300000, manifest, bundleUrl };
  return otaReleaseCache;
}

app.get('/api/app-updates/bundle/:version', async (req, res) => {
  const version = String(req.params.version || '');
  if (!/^\d+\.\d+\.\d+$/.test(version)) {
    res.status(400).json({ message: 'Invalid OTA bundle version.' });
    return;
  }
  try {
    const release = await getLatestOtaRelease();
    const manifest = release.manifest;
    if (!isValidOtaManifest(manifest) || manifest.version !== version) {
      res.status(404).json({ message: 'This OTA bundle is no longer the current release.' });
      return;
    }
    const sourceUrl = 'https://github.com/seemarajput13011988-coder/K-B-Management-App-By-Ai-s/releases/download/nexus-ota-' + version + '/nexus-update.zip';
    const upstream = await fetch(sourceUrl, {
      headers: { Accept: 'application/octet-stream' },
      redirect: 'follow',
      signal: AbortSignal.timeout(45000),
    });
    if (!upstream.ok) {
      console.error('Nexus OTA archive source failed:', upstream.status);
      res.status(502).json({ message: 'The OTA archive source is temporarily unavailable.' });
      return;
    }
    const archive = Buffer.from(await upstream.arrayBuffer());
    if (!archive.length || archive.length > 25 * 1024 * 1024) {
      res.status(502).json({ message: 'The OTA archive size is invalid.' });
      return;
    }
    const checksum = createHash('sha256').update(archive).digest('hex');
    if (checksum !== manifest.checksum.toLowerCase()) {
      console.error('Nexus OTA archive checksum mismatch for version:', version);
      res.status(502).json({ message: 'The OTA archive failed checksum verification.' });
      return;
    }
    res.setHeader('Content-Type', 'application/zip');
    res.setHeader('Content-Length', String(archive.length));
    res.setHeader('Content-Disposition', 'attachment; filename="nexus-update-' + version + '.zip"');
    res.setHeader('Cache-Control', 'public, max-age=300, immutable');
    res.setHeader('X-Content-Type-Options', 'nosniff');
    res.status(200).end(archive);
  } catch (error) {
    console.error('Nexus OTA archive proxy failed:', error instanceof Error ? error.message : String(error));
    if (!res.headersSent) res.status(502).json({ message: 'The OTA archive could not be downloaded. Please retry.' });
  }
});

app.post('/api/app-updates/check', async (req, res) => {
  res.setHeader('Cache-Control', 'no-store, max-age=0');
  res.setHeader('Vary', 'Content-Type');
  const info = req.body || {};
  if (info.app_id !== 'kandbnet.service2010' || info.platform !== 'android') {
    res.status(400).json({ message: 'Unsupported Nexus app or platform.' });
    return;
  }
  try {
    const release = await getLatestOtaRelease();
    const decision = buildOtaDecision(info.version_name, release.manifest as any, release.bundleUrl);
    res.status(200).json(decision);
  } catch (error) {
    console.error('Nexus OTA check failed:', error instanceof Error ? error.message : String(error));
    res.status(503).json({ message: 'The update service is temporarily unavailable.' });
  }
});
const useFirestoreSessionApi=(path:string)=>
  !/^\/api\/staff\/(?:live-location|[^/]+\/live-location)$/.test(path) &&
  (/^\/api\/(auth|admins|staff|staff-registration-requests|retention|customer-ledger|invoices|audit|visits|subscriptions|notifications|push-tokens|payroll|inventory|installations|personal-notes)(\/|$)/.test(path)||path==='/api/_healthcheck');
app.use((req,res,next)=>{if(!useFirestoreSessionApi(req.path))return next();void apiHandler(req,res,next).catch(next);});
app.post('/internal/jobs/tick', async (req,res) => {
  const expected=process.env.JOB_SECRET||'';
  const received=String(req.header('x-kb-job-secret')||'');
  const a=Buffer.from(expected), b=Buffer.from(received);
  if (!expected || a.length!==b.length || !timingSafeEqual(a,b)) { res.status(401).json({error:'Unauthorized job trigger.'}); return; }
  try { const result=await runScheduledTickForAllNamespaces(); res.status(200).json({ok:true,...result,checkedAt:new Date().toISOString()}); }
  catch (error) { console.error('Scheduled tick failed:',error instanceof Error?error.message:String(error)); res.status(500).json({error:'Scheduled check failed.'}); }
});
app.use(legacyHandler);
app.use((req,res,next)=>{
  void apiHandler(req,res,()=>{
    console.error('[K&B_API_ROUTE_NOT_FOUND]', JSON.stringify({ method: String(req.method || ''), path: String(req.path || ''), originalUrl: String(req.originalUrl || '') }));
    if (!res.headersSent) res.status(404).json({ error: 'API route was not found.', method: String(req.method || ''), path: String(req.path || '') });
  }).catch(next);
});
app.use((error: any, req: any, res: any, next: any) => {
  const code = error && typeof error === 'object' ? error.code : undefined;
  console.error('[K&B_API_REQUEST_FAILED]', JSON.stringify({
    method: String(req.method || ''),
    path: String(req.path || ''),
    code: typeof code === 'string' || typeof code === 'number' ? code : 'unknown',
  }));
  if (res.headersSent) return next(error);
  if (code === 7 || code === 'permission-denied') {
    res.status(503).json({ error: 'K&B database access is unavailable. The administrator must check the Render service account permissions.' });
    return;
  }
  if (code === 8 || code === 'resource-exhausted') {
    res.status(503).json({ error: 'The K&B database has temporarily reached its Firestore quota. Please wait a little and try again; no changes were confirmed as saved.' });
    return;
  }
  res.status(500).json({ error: 'K&B server encountered an error. Please retry.' });
});


const port=Number(process.env.PORT||10000);
startBackgroundJobs();
app.listen(port,'0.0.0.0',()=>console.log('K&B Management Nexus API listening on '+port));
