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

async function requestLatestOta() {
  // Use the native updater's own request path so it sends the complete device,
  // plugin, platform and active-bundle metadata expected by the self-hosted API.
  return await CapacitorUpdater.getLatest();
}

const OTA_CHECK_TIMEOUT_MS = 15000;

async function requestLatestOtaSafely() {
  let timeoutId: ReturnType<typeof setTimeout> | undefined;
  try {
    return await Promise.race([
      requestLatestOta(),
      new Promise<never>((_, reject) => {
        timeoutId = setTimeout(() => {
          reject(new Error('OTA check timed out; opening the last working app version.'));
        }, OTA_CHECK_TIMEOUT_MS);
      }),
    ]);
  } finally {
    if (timeoutId !== undefined) clearTimeout(timeoutId);
  }
}

function compareOtaVersions(left: unknown, right: unknown): number | null {
  if (typeof left !== 'string' || typeof right !== 'string') return null;
  const parse = (value: string) => /^\d+\.\d+\.\d+$/.test(value)
    ? value.split('.').map(Number)
    : null;
  const a = parse(left);
  const b = parse(right);
  if (!a || !b) return null;
  return a[0] - b[0] || a[1] - b[1] || a[2] - b[2];
}

async function runRequiredUpdate(updateWasPreviouslyRequired = false): Promise<void> {
  let updateWasAdvertised = updateWasPreviouslyRequired;
  try {
    showUpdateChecking();
    // The server also receives the native app version, which can remain unchanged
    // across OTA releases. Always inspect the active Capgo bundle so an OTA that
    // has already been installed is never offered again on every app launch.
    const active = await CapacitorUpdater.current();
    const activeBundleVersion = active?.bundle?.version;
    const latest = await requestLatestOtaSafely();
    if (!latest?.url || !latest.version) {
      if (updateWasPreviouslyRequired) {
        showUpdateRequired('K&B Nexus could not confirm that the required update is ready. Check your internet connection and try again.', () => {
          void runRequiredUpdate(true);
        });
        return;
      }
      mountApp(true);
      return;
    }

    const activeVersionComparison = compareOtaVersions(activeBundleVersion, latest.version);
    if (activeVersionComparison !== null && activeVersionComparison >= 0) {
      // This exact release (or a newer one) is already active. Open the app
      // normally instead of repeating the download/install prompt.
      mountApp(true);
      return;
    }

    updateWasAdvertised = true;
    // Required updates install automatically. The app remains on this screen
    // until the newest bundle is downloaded, verified and activated.
    showUpdateRequired('A required update (' + latest.version + ') is downloading automatically. Please keep K&B Nexus open.', () => {
      void runRequiredUpdate(true);
    }, false);

    // Mark the currently running bundle as healthy before attempting the new one,
    // so a failed download never leaves the app without its previous working version.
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
          : 'Downloading the required update. Keep K&B Nexus open.';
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
    await CapacitorUpdater.set({ id: bundle.id });
  } catch (error) {
    console.error('Nexus OTA update check/install failed:', error);
    if (!updateWasAdvertised) {
      // A failed check is not proof that an update exists. Preserve access to
      // the last known-good app during temporary API, DNS or network failures.
      // Once the server advertises a release, installation remains mandatory.
      mountApp(true);
      return;
    }
    showUpdateRequired(
      'The required update could not be installed. Check your internet connection and retry. Your previous app version is safely kept.',
      () => { void runRequiredUpdate(true); },
    );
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
