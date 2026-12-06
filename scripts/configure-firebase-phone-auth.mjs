import { readFile } from 'node:fs/promises';
import { sign as rsaSign } from 'node:crypto';

const projectId = 'kandb-net-sevice';
const portalDomain = 'kb-customer-nexus-migration-staging.onrender.com';
const credentialPath = process.env.GOOGLE_APPLICATION_CREDENTIALS;
if (!credentialPath) throw new Error('Google service-account credentials were not configured.');

const credential = JSON.parse(await readFile(credentialPath, 'utf8'));
if (credential.type !== 'service_account' || credential.project_id !== projectId) {
  throw new Error('The configured service account does not belong to the expected Firebase project.');
}

const base64url = value => Buffer.from(value).toString('base64url');
const issuedAt = Math.floor(Date.now() / 1000);
const jwtHeader = base64url(JSON.stringify({ alg: 'RS256', typ: 'JWT' }));
const jwtClaims = base64url(JSON.stringify({
  iss: credential.client_email,
  scope: 'https://www.googleapis.com/auth/cloud-platform',
  aud: 'https://oauth2.googleapis.com/token',
  iat: issuedAt,
  exp: issuedAt + 3600,
}));
const unsignedJwt = jwtHeader + '.' + jwtClaims;
const assertion = unsignedJwt + '.' + rsaSign('RSA-SHA256', Buffer.from(unsignedJwt), credential.private_key).toString('base64url');

const tokenResponse = await fetch('https://oauth2.googleapis.com/token', {
  method: 'POST',
  headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
  body: new URLSearchParams({
    grant_type: 'urn:ietf:params:oauth:grant-type:jwt-bearer',
    assertion,
  }),
});
const tokenData = await tokenResponse.json();
if (!tokenResponse.ok || !tokenData.access_token) {
  throw new Error('Could not obtain a Google access token for Firebase configuration. HTTP ' + tokenResponse.status);
}

const endpoint = 'https://identitytoolkit.googleapis.com/admin/v2/projects/' + projectId + '/config';
const authHeaders = { Authorization: 'Bearer ' + tokenData.access_token };
const configResponse = await fetch(endpoint, { headers: authHeaders });
const config = await configResponse.json();
if (!configResponse.ok) {
  throw new Error('Could not read Firebase Authentication configuration. HTTP ' + configResponse.status + ': ' + (config.error?.message || 'permission or API error'));
}

const currentDomains = Array.isArray(config.authorizedDomains) ? config.authorizedDomains : [];
const domains = [...new Set([...currentDomains, portalDomain])];
const phoneEnabled = config.signIn?.phoneNumber?.enabled === true;
let smsRegionConfig = config.smsRegionConfig;
let regionChanged = false;

if (smsRegionConfig?.allowlistOnly && Array.isArray(smsRegionConfig.allowlistOnly.allowedRegions)) {
  const allowed = new Set(smsRegionConfig.allowlistOnly.allowedRegions);
  if (!allowed.has('IN')) {
    allowed.add('IN');
    smsRegionConfig = { ...smsRegionConfig, allowlistOnly: { ...smsRegionConfig.allowlistOnly, allowedRegions: [...allowed] } };
    regionChanged = true;
  }
} else if (smsRegionConfig?.allowByDefault && Array.isArray(smsRegionConfig.allowByDefault.disallowedRegions)) {
  const blocked = smsRegionConfig.allowByDefault.disallowedRegions.filter(region => region !== 'IN');
  if (blocked.length !== smsRegionConfig.allowByDefault.disallowedRegions.length) {
    smsRegionConfig = { ...smsRegionConfig, allowByDefault: { ...smsRegionConfig.allowByDefault, disallowedRegions: blocked } };
    regionChanged = true;
  }
}

const domainsChanged = domains.length !== currentDomains.length;
const updates = [];
const updateMask = [];
if (!phoneEnabled) {
  updates.push('signIn.phoneNumber.enabled');
  updateMask.push('signIn.phoneNumber.enabled');
}
if (domainsChanged) {
  updates.push('authorizedDomains');
  updateMask.push('authorizedDomains');
}
if (regionChanged) {
  updates.push('smsRegionConfig');
  updateMask.push('smsRegionConfig');
}

if (updateMask.length) {
  const body = { name: 'projects/' + projectId + '/config' };
  if (!phoneEnabled) body.signIn = { phoneNumber: { enabled: true } };
  if (domainsChanged) body.authorizedDomains = domains;
  if (regionChanged) body.smsRegionConfig = smsRegionConfig;

  const updateResponse = await fetch(endpoint + '?updateMask=' + encodeURIComponent(updateMask.join(',')), {
    method: 'PATCH',
    headers: { ...authHeaders, 'Content-Type': 'application/json' },
    body: JSON.stringify(body),
  });
  const updated = await updateResponse.json();
  if (!updateResponse.ok) {
    throw new Error('Firebase Authentication settings could not be updated. HTTP ' + updateResponse.status + ': ' + (updated.error?.message || 'permission error'));
  }
  console.log('Firebase Phone Authentication settings updated.');
} else {
  console.log('Firebase Phone Authentication, portal domain and India SMS region policy are already configured.');
}

const verificationResponse = await fetch(endpoint, { headers: authHeaders });
const verifiedConfig = await verificationResponse.json();
if (!verificationResponse.ok) {
  throw new Error('Firebase Authentication settings could not be verified after update. HTTP ' + verificationResponse.status + ': ' + (verifiedConfig.error?.message || 'verification error'));
}
const phoneProviderEnabled = verifiedConfig.signIn?.phoneNumber?.enabled === true;
const portalDomainAuthorized = Array.isArray(verifiedConfig.authorizedDomains) && verifiedConfig.authorizedDomains.includes(portalDomain);
if (!phoneProviderEnabled || !portalDomainAuthorized) {
  throw new Error('Firebase post-update verification failed: phoneProviderEnabled=' + phoneProviderEnabled + ', portalDomainAuthorized=' + portalDomainAuthorized);
}
const verifiedRegion = verifiedConfig.smsRegionConfig;
let indiaSmsAllowed = null;
if (verifiedRegion?.allowlistOnly && Array.isArray(verifiedRegion.allowlistOnly.allowedRegions)) {
  indiaSmsAllowed = verifiedRegion.allowlistOnly.allowedRegions.includes('IN');
} else if (verifiedRegion?.allowByDefault && Array.isArray(verifiedRegion.allowByDefault.disallowedRegions)) {
  indiaSmsAllowed = !verifiedRegion.allowByDefault.disallowedRegions.includes('IN');
}
if (indiaSmsAllowed === false) throw new Error('Firebase SMS region policy still blocks India (+91).');
console.log('Firebase Phone Authentication settings were read back and verified.');
console.log(JSON.stringify({ phoneProviderEnabled, portalDomainAuthorized, indiaSmsAllowed, changedSettings: updates }));
