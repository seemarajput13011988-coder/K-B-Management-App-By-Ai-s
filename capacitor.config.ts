import type { CapacitorConfig } from '@capacitor/cli';

const config: CapacitorConfig = {
  appId: 'kandbnet.designlab',
  appName: 'K&B Nexus Design Lab',
  webDir: 'dist',
  android: {
    allowMixedContent: false,
    useLegacyBridge: true,
  },
  plugins: {
    CapacitorHttp: { enabled: true },
    CapacitorUpdater: {
      appId: 'kandbnet.designlab',
      version: '1.0.0',
      autoUpdate: 'off',
      updateUrl: 'https://kb-design-test-ota.onrender.com/api/app-updates/check',
      statsUrl: '',
      httpsOnly: true,
      appReadyTimeout: 60000,
      responseTimeout: 20000,
      autoDeletePrevious: false,
      autoDeleteFailed: true,
    },
  },
};

export default config;
