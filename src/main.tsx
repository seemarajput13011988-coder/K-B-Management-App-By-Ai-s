import { StrictMode, useEffect } from 'react';
import { createRoot } from 'react-dom/client';
import { Capacitor } from '@capacitor/core';
import { CapacitorUpdater } from '@capgo/capacitor-updater';
import App from './App';
import './index.css';
import './design-lab.css';
import './nexus-2026.css';

const rootElement = document.getElementById('root');
if (!rootElement) throw new Error('Nexus root element is missing.');
const appRoot: HTMLElement = rootElement;
const OTA_CHECK_URL = 'https://kandb-management-nexus-api-zv7f.onrender.com/api/app-updates/check';

function loadBrandFonts() {
  if (document.querySelector('link[data-nexus-brand-fonts]')) return;
  const link = document.createElement('link');
  link.rel = 'stylesheet';
  link.href = 'https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&family=Manrope:wght@400;500;600;700;800&display=swap';
  link.dataset.nexusBrandFonts = 'true';
  document.head.append(link);
}

function NativeReadinessSignal() {
  useEffect(() => {
    void CapacitorUpdater.notifyAppReady().catch(error => {
      console.error('Nexus app readiness confirmation failed:', error);
    });
  }, []);
  return null;
}

function mountApp(native = false) {
  loadBrandFonts();
  createRoot(appRoot).render(
    <StrictMode>
      <App />
      {native ? <NativeReadinessSignal /> : null}
    </StrictMode>,
  );
}

function showUpdateChecking() {
  appRoot.innerHTML = '';
  const screen = document.createElement('main');
  screen.className = 'nexus-update-screen';
  screen.setAttribute('role', 'status');
  screen.setAttribute('aria-live', 'polite');
  screen.setAttribute('aria-busy', 'true');
  const mark = document.createElement('div');
  mark.className = 'nexus-update-mark';
  mark.textContent = 'K&B';
  const progress = document.createElement('div');
  progress.className = 'nexus-update-progress';
  progress.setAttribute('role', 'progressbar');
  progress.setAttribute('aria-label', 'Update check');
  progress.setAttribute('aria-valuetext', 'Checking for updates');
  const title = document.createElement('h1');
  title.className = 'nexus-update-title';
  title.textContent = 'Checking for updates';
  const detail = document.createElement('p');
  detail.className = 'nexus-update-detail';
  detail.textContent = 'Please wait while K&B Nexus checks for the latest version.';
  screen.append(mark, progress, title, detail);
  appRoot.append(screen);
}

function showUpdateRequired(message: string, retry: () => void, retryEnabled = true) {
  appRoot.innerHTML = '';
  const screen = document.createElement('main');
  screen.className = 'nexus-update-screen';
  screen.setAttribute('role', 'status');
  screen.setAttribute('aria-live', 'polite');
  screen.setAttribute('aria-busy', String(!retryEnabled));
  const mark = document.createElement('div');
  mark.className = 'nexus-update-mark';
  mark.textContent = 'K&B';
  const progress = document.createElement('div');
  progress.className = 'nexus-update-progress';
  progress.setAttribute('role', 'progressbar');
  progress.setAttribute('aria-label', 'Update download progress');
  progress.setAttribute('aria-valuemin', '0');
  progress.setAttribute('aria-valuemax', '100');
  progress.setAttribute('aria-valuenow', '0');
  progress.setAttribute('aria-valuetext', 'Waiting for download to start');
  const progressFill = document.createElement('span');
  progressFill.className = 'nexus-update-progress-fill';
  progress.append(progressFill);
  const percentage = document.createElement('strong');
  percentage.className = 'nexus-update-percent';
  percentage.textContent = 'Waiting for download…';
  const title = document.createElement('h1');
  title.className = 'nexus-update-title';
  title.textContent = 'Updating K&B Nexus';
  const detail = document.createElement('p');
  detail.className = 'nexus-update-detail';
  detail.textContent = message;
  const button = document.createElement('button');
  button.type = 'button';
  button.className = 'nexus-update-button';
  button.textContent = retryEnabled ? 'Retry update' : 'Downloading update…';
  button.disabled = !retryEnabled;
  button.addEventListener('click', () => {
    button.disabled = true;
    button.textContent = 'Checking…';
    screen.setAttribute('aria-busy', 'true');
    retry();
  });
  screen.append(mark, progress, percentage, title, detail, button);
  appRoot.append(screen);
}

type OtaCheckResult = {
  version?: string;
  url?: string;
  checksum?: string;
  message?: string;
};

async function requestLatestOta(): Promise<OtaCheckResult> {
  let currentVersion = 'builtin';
  try {
    const current = await CapacitorUpdater.current();
    currentVersion = current.bundle?.version || current.native || 'builtin';
  } catch (error) {
    console.warn('Could not read the active Nexus bundle version; checking from builtin version.', error);
  }

  const response = await fetch(OTA_CHECK_URL, {
    method: 'POST',
    headers: {
      Accept: 'application/json',
      'Content-Type': 'application/json',
    },
    body: JSON.stringify({
      app_id: 'kandbnet.service2010',
      platform: 'android',
      version_name: currentVersion,
    }),
    signal: AbortSignal.timeout(20000),
    cache: 'no-store',
  });
  if (!response.ok) {
    throw new Error('Nexus update server returned HTTP ' + response.status + '.');
  }
  return await response.json() as OtaCheckResult;
}

async function runRequiredUpdate(updateWasPreviouslyRequired = false): Promise<void> {
  let updateWasAdvertised = updateWasPreviouslyRequired;
  try {
    showUpdateChecking();
    const latest = await requestLatestOta();
    if (!latest?.url || !latest.version) {
      mountApp(true);
      return;
    }
    updateWasAdvertised = true;
    showUpdateRequired('A required update is available. Please keep the app open while it downloads and installs.', () => {
      void runRequiredUpdate(true);
    }, false);
    await CapacitorUpdater.notifyAppReady();
    let downloadListener: { remove: () => Promise<void> } | undefined;
    try {
      downloadListener = await CapacitorUpdater.addListener('download', ({ percent }) => {
        const safePercent = Math.max(0, Math.min(100, Math.round(Number(percent) || 0)));
        const progress = appRoot.querySelector<HTMLElement>('.nexus-update-progress');
        const fill = appRoot.querySelector<HTMLElement>('.nexus-update-progress-fill');
        const percentage = appRoot.querySelector<HTMLElement>('.nexus-update-percent');
        const detail = appRoot.querySelector<HTMLElement>('.nexus-update-detail');
        if (progress) {
          progress.setAttribute('aria-valuenow', String(safePercent));
          progress.setAttribute('aria-valuetext', safePercent + '% downloaded');
        }
        if (fill) fill.style.width = safePercent + '%';
        if (percentage) percentage.textContent = safePercent + '% downloaded';
        if (detail) detail.textContent = safePercent >= 100
          ? 'Download complete. Preparing the update…'
          : 'Downloading the update. Keep K&B Nexus open.';
      });
    } catch (listenerError) {
      console.warn('Nexus OTA progress listener could not be attached:', listenerError);
    }
    let bundle: Awaited<ReturnType<typeof CapacitorUpdater.download>>;
    try {
      bundle = await CapacitorUpdater.download({
        url: latest.url,
        version: latest.version,
        ...(latest.checksum ? { checksum: latest.checksum } : {}),
      });
    } finally {
      if (downloadListener) await downloadListener.remove().catch(error => {
        console.warn('Nexus OTA progress listener cleanup failed:', error);
      });
    }
    await CapacitorUpdater.set(bundle);
  } catch (error) {
    console.error('Nexus OTA update check/install failed:', error);
    if (updateWasAdvertised) {
      showUpdateRequired('The update could not be installed. Check your internet connection and retry. The previous app version is kept safely.', () => {
        void runRequiredUpdate(true);
      });
      return;
    }
    mountApp(true);
  }
}

async function bootstrap() {
  if (!Capacitor.isNativePlatform()) {
    mountApp();
    return;
  }
  await runRequiredUpdate();
}

void bootstrap();
