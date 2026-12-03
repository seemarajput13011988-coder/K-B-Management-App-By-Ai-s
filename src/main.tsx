import { StrictMode, useEffect } from 'react';
import { createRoot } from 'react-dom/client';
import { Capacitor } from '@capacitor/core';
import { CapacitorUpdater } from '@capgo/capacitor-updater';
import CustomerNexusDesignLab from './CustomerNexusDesignLab';
import StartupIntro from './StartupIntro';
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
  // Load optional brand fonts only after the native OTA gate has allowed the app to mount.
  // A slow third-party font request must never delay or interfere with update startup.
  loadBrandFonts();
  createRoot(appRoot).render(
    <StrictMode>
      <CustomerNexusDesignLab />
      <StartupIntro />
      {native ? <NativeReadinessSignal /> : null}
    </StrictMode>,
  );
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
  progress.setAttribute('aria-label', 'Update progress');
  progress.setAttribute('aria-valuetext', 'Update in progress');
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
  screen.append(mark, progress, title, detail, button);
  appRoot.append(screen);
}

async function runRequiredUpdate(updateWasPreviouslyRequired = false): Promise<void> {
  let updateWasAdvertised = updateWasPreviouslyRequired;
  try {
    const latest = await CapacitorUpdater.getLatest();
    if (!latest?.url || !latest.version) {
      mountApp(true);
      return;
    }
    updateWasAdvertised = true;
    showUpdateRequired('A required update is available. Please keep the app open while it downloads and installs.', () => {
      void runRequiredUpdate(true);
    }, false);
    // Mark the currently running bundle healthy before switching to the new one.
    // The newly installed bundle is acknowledged only after the actual App mounts.
    await CapacitorUpdater.notifyAppReady();
    const bundle = await CapacitorUpdater.download({
      url: latest.url,
      version: latest.version,
      ...(latest.checksum ? { checksum: latest.checksum } : {}),
    });
    await CapacitorUpdater.set(bundle);
    // set() reloads the WebView. Do not mount the old app after this point.
  } catch (error) {
    console.error('Nexus OTA update check/install failed:', error);
    if (updateWasAdvertised) {
      showUpdateRequired('The update could not be installed. Check your internet connection and retry. The previous app version is kept safely.', () => {
        void runRequiredUpdate(true);
      });
      return;
    }
    // If the update server itself is temporarily unreachable, preserve access to
    // the last known-good app rather than locking staff out without evidence of an update.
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
