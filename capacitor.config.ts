import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'kandbnet.service2010',
  appName: 'K&B Management Nexus',
  webDir: 'dist',
  android: { allowMixedContent: false, useLegacyBridge: true },
  plugins: {
    CapacitorHttp: { enabled: true },
    CapacitorUpdater: {
      appId: 'kandbnet.service2010',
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
