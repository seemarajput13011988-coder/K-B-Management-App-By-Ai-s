import type { CapacitorConfig } from '@capacitor/cli';

// Keep the QA package identity consistent in Capacitor, Gradle and the updater.
// This prevents a preview APK from advertising itself as the production app.
const isQaBuild = process.env.VITE_QA_MODE === 'true';
const appId = isQaBuild ? 'kandbnet.service2010.preview' : 'kandbnet.service2010';

const config: CapacitorConfig = {
  appId,
  appName: isQaBuild ? 'K&B Management Nexus QA' : 'K&B Management Nexus',
  webDir: 'dist',
  android: { allowMixedContent: false, useLegacyBridge: true },
  plugins: {
    CapacitorHttp: { enabled: true },
    CapacitorUpdater: {
      appId,
      version: '1.0.0',
      autoUpdate: 'off',
      updateUrl: 'https://kandb-management-nexus-api-zv7f.onrender.com/api/app-updates/check',
      statsUrl: '',
      httpsOnly: true,
      appReadyTimeout: 60000,
      responseTimeout: 20000,
      autoDeletePrevious: false,
      autoDeleteFailed: true,
      keepUrlPathAfterReload: true,
    },
  },
};

export default config;
