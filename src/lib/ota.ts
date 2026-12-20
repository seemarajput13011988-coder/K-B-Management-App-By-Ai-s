import { Capacitor, CapacitorHttp } from '@capacitor/core';
import { CapacitorUpdater } from '@capgo/capacitor-updater';

const API_BASE = import.meta.env.VITE_API_BASE_URL || 'https://kandb-management-nexus-api-zv7f.onrender.com';
const ENABLE_OTA = import.meta.env.VITE_ENABLE_OTA === 'true';
const APP_ID = 'kandbnet.service2010';
const VERSION_PATTERN = /^\d+\.\d+\.\d+$/;
const SHA256_PATTERN = /^[a-f0-9]{64}$/i;

export type OtaCheckResult =
  | { status: 'disabled' | 'web' | 'up-to-date' }
  | { status: 'downloaded'; version: string }
  | { status: 'unavailable' | 'failed'; message: string };

function decodeResponse(value: unknown): Record<string, unknown> {
  if (typeof value === 'string') {
    try { return JSON.parse(value) as Record<string, unknown>; } catch { return {}; }
  }
  return value && typeof value === 'object' ? value as Record<string, unknown> : {};
}

/** Must be called on every native launch before network requests to confirm
 * the currently running bundle and retain automatic rollback protection. */
export async function acknowledgeOtaBundle(): Promise<void> {
  if (!Capacitor.isNativePlatform()) return;
  try {
    await CapacitorUpdater.notifyAppReady();
  } catch (error) {
    console.warn('K&B OTA readiness acknowledgement failed:', error);
  }
}

/** Checks the self-hosted Render release endpoint and stages a checksum-verified
 * web bundle. Network/update failures are fail-open and keep the current app usable. */
export async function checkForOtaUpdate(): Promise<OtaCheckResult> {
  if (!Capacitor.isNativePlatform()) return { status: 'web' };
  if (!ENABLE_OTA) return { status: 'disabled' };

  try {
    const current = await CapacitorUpdater.current();
    let currentVersion = String(current.bundle?.version || '');
    if (!VERSION_PATTERN.test(currentVersion)) {
      const builtin = await CapacitorUpdater.getBuiltinVersion();
      currentVersion = String(builtin.version || '0.0.0');
    }

    const response = await CapacitorHttp.post({
      url: API_BASE + '/api/app-updates/check',
      headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
      data: { app_id: APP_ID, platform: 'android', version_name: currentVersion },
      connectTimeout: 12000,
      readTimeout: 20000,
    });
    const decision = decodeResponse(response.data);
    if (response.status < 200 || response.status >= 300) {
      return { status: 'unavailable', message: 'Update service is temporarily unavailable.' };
    }
    if (typeof decision.message === 'string') return { status: 'up-to-date' };

    const version = typeof decision.version === 'string' ? decision.version : '';
    const url = typeof decision.url === 'string' ? decision.url : '';
    const checksum = typeof decision.checksum === 'string' ? decision.checksum : '';
    const expectedUrl = API_BASE + '/api/app-updates/bundle/' + version;
    if (!VERSION_PATTERN.test(version) || url !== expectedUrl || !SHA256_PATTERN.test(checksum)) {
      return { status: 'failed', message: 'The update server returned an invalid release manifest.' };
    }

    const bundle = await CapacitorUpdater.download({ url, version, checksum: checksum.toLowerCase() });
    if (!bundle?.id) return { status: 'failed', message: 'The update bundle could not be staged.' };
    await CapacitorUpdater.next({ id: bundle.id });
    return { status: 'downloaded', version };
  } catch (error) {
    console.warn('K&B OTA check failed; keeping the current app bundle:', error);
    return { status: 'unavailable', message: error instanceof Error ? error.message : 'The update service could not be reached.' };
  }
}

export async function reloadForOtaUpdate(): Promise<void> {
  if (Capacitor.isNativePlatform()) await CapacitorUpdater.reload();
}
