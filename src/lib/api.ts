import { Capacitor, CapacitorHttp } from '@capacitor/core';

const API_BASE = import.meta.env.VITE_API_BASE_URL || 'https://kandb-management-nexus-api-zv7f.onrender.com';

const namespaceHeaders = (): Record<string,string> =>
  import.meta.env.VITE_QA_MODE === 'true' ? { 'X-KB-Data-Namespace': 'preview' } : {};

type ApiResult<T = any> = { data: T };
type LocalSession = { token: string; expiresAt: number; user: { id: string; userId: string; displayName: string; role: 'admin'|'staff'; active: boolean; canManageAdmins?: boolean; isSuperAdmin?: boolean } };

function storedToken(): string {
  try {
    const raw = sessionStorage.getItem('kb-customer-session') || localStorage.getItem('kb-customer-session') || 'null';
    return (JSON.parse(raw) as LocalSession | null)?.token || '';
  } catch { return ''; }
}

async function sendRequest<T = any>(path: string, method: string, payload?: Record<string, unknown>): Promise<{status:number;data:T}> {
  const url = new URL(path, API_BASE);
  url.searchParams.delete('sessionToken');
  const token = storedToken();
  const headers: Record<string,string> = { ...namespaceHeaders() };
  const safePayload = payload ? { ...payload } : undefined;
  if (safePayload) {
    delete safePayload.sessionToken;
    headers['Content-Type'] = 'application/json';
  }
  if (token) headers.Authorization = 'Bearer ' + token;

  if (Capacitor.isNativePlatform()) {
    const response = await CapacitorHttp.request({
      url: url.toString(),
      method,
      headers,
      ...(safePayload ? { data: safePayload } : {}),
      connectTimeout: 15000,
      readTimeout: 30000,
    });
    let data: any = response.data ?? {};
    if (typeof data === 'string') { try { data = data ? JSON.parse(data) : {}; } catch { data = {}; } }
    return { status: response.status, data: data as T };
  }

  const response = await fetch(url.toString(), {
    method, headers,
    ...(safePayload ? { body: JSON.stringify(safePayload) } : {}),
    cache: 'no-store',
  });
  const responseText = await response.text();
  let data: any = {};
  try { data = responseText ? JSON.parse(responseText) : {}; } catch { data = {}; }
  return { status: response.status, data: data as T };
}

async function request<T = any>(path: string, method: string, payload?: Record<string, unknown>): Promise<ApiResult<T>> {
  const response = await sendRequest<T>(path, method, payload);
  if (response.status < 200 || response.status >= 300) {
    const message = (response.data as any)?.error;
    throw new Error(typeof message === 'string' && message.trim()
      ? message
      : `K&B server returned HTTP ${response.status}. Check the K&B Render API and internet connection.`);
  }
  if (method !== 'GET' && typeof window !== 'undefined') {
    window.dispatchEvent(new CustomEvent('kb:data-changed', { detail: { method, path } }));
  }
  return { data: response.data };
}

export async function nativeApiPost<T = any>(path: string, payload: Record<string, unknown>): Promise<ApiResult<T>> {
  if (!storedToken()) throw new Error('Please sign in again to continue location sharing.');
  const response = await sendRequest<T>(path, 'POST', payload);
  if (response.status < 200 || response.status >= 300) {
    const error = new Error((response.data as any)?.error || 'The location update could not be sent.') as Error & { status?: number };
    error.status = response.status;
    throw error;
  }
  return { data: response.data };
}

export async function submitStaffRegistrationRequest(input: { userId: string; displayName: string; phone?: string; reason?: string }) {
  const url = new URL('/api/staff-registration-requests', API_BASE);
  let responseData: any = {};
  let status = 0;
  if (Capacitor.isNativePlatform()) {
    const response = await CapacitorHttp.post({ url: url.toString(), headers: { ...namespaceHeaders(), 'Content-Type': 'application/json' }, data: input, connectTimeout: 15000, readTimeout: 20000 });
    status = response.status; responseData = response.data || {};
  } else {
    const response = await fetch(url.toString(), { method: 'POST', headers: { ...namespaceHeaders(), 'Content-Type': 'application/json' }, body: JSON.stringify(input), cache: 'no-store' });
    status = response.status; try { responseData = await response.json(); } catch { responseData = {}; }
  }
  if (status < 200 || status >= 300) throw new Error(typeof responseData.error === 'string' ? responseData.error : 'Could not submit your staff registration request.');
  return responseData as { id: string; trackingCode: string; status: 'pending'; message: string };
}

export async function getStaffRegistrationStatus(requestId: string, trackingCode: string) {
  const url = new URL('/api/staff-registration-requests/status', API_BASE);
  url.searchParams.set('requestId', requestId);
  url.searchParams.set('trackingCode', trackingCode);
  let status = 0, data: any = {};
  if (Capacitor.isNativePlatform()) {
    const response = await CapacitorHttp.get({ url: url.toString(), headers: namespaceHeaders(), connectTimeout: 15000, readTimeout: 20000 });
    status = response.status; data = response.data || {};
  } else {
    const response = await fetch(url.toString(), { method: 'GET', headers: namespaceHeaders(), cache: 'no-store' });
    status = response.status; try { data = await response.json(); } catch { data = {}; }
  }
  if (status < 200 || status >= 300) throw new Error(typeof data.error === 'string' ? data.error : 'Could not check registration status.');
  return data as { status: 'pending'|'approved'|'rejected'; createdAt: string; reviewedAt?: string | null; reviewedByName?: string | null };
}

export function subscribeToApiChanges(callback: () => void) {
  if (typeof window === 'undefined') return () => undefined;
  let timer: number | null = null;
  const listener = () => {
    if (timer !== null) window.clearTimeout(timer);
    timer = window.setTimeout(() => { timer = null; callback(); }, 180);
  };
  window.addEventListener('kb:data-changed', listener);
  return () => {
    window.removeEventListener('kb:data-changed', listener);
    if (timer !== null) window.clearTimeout(timer);
  };
}

export const api = {
  get: <T = any>(path: string) => request<T>(path, 'GET'),
  post: <T = any>(path: string, payload?: Record<string, unknown>) => request<T>(path, 'POST', payload),
  put: <T = any>(path: string, payload?: Record<string, unknown>) => request<T>(path, 'PUT', payload),
  delete: <T = any>(path: string) => request<T>(path, 'DELETE'),
};

export async function signInAppUser(userId: string, password: string, _rememberDevice = true) {
  const identifier = userId.trim();
  if (!identifier || !password) throw new Error('Enter your user ID and password.');
  const response = await sendRequest<LocalSession>('/api/auth/login', 'POST', { userId: identifier, password });
  if (response.status < 200 || response.status >= 300) {
    const message = (response.data as any)?.error;
    throw new Error(typeof message === 'string' ? message : 'Sign-in failed. Check your user ID and password.');
  }
  const result: any = response.data;
  if (!result?.token || !result?.user || !['admin','staff'].includes(result.user.role)) {
    throw new Error('The K&B server returned an incomplete sign-in session. Please retry; no account data was changed.');
  }
  return result as LocalSession;
}

export async function recoverPrimaryAdminPassword(recoveryCode: string, newPassword: string) {
  const code = recoveryCode.trim();
  if (!code) throw new Error('Enter the primary administrator recovery code.');
  if (newPassword.length < 10) throw new Error('Choose a new password with at least 10 characters.');
  const response = await sendRequest('/api/auth/recover-admin', 'POST', {
    userId: 'Brajraj',
    recoveryCode: code,
    newPassword,
  });
  if (response.status < 200 || response.status >= 300) {
    const message = (response.data as any)?.error;
    throw new Error(typeof message === 'string' ? message : 'Could not recover the primary administrator account.');
  }
  if (!(response.data as any)?.reset) throw new Error('The recovery service did not confirm the password reset.');
}

export async function changeAppUserId(currentPassword: string, newUserId: string) {
  const userId = newUserId.trim();
  if (!/^[a-zA-Z0-9_-]{3,32}$/.test(userId)) throw new Error('Use 3–32 letters, numbers, underscores or hyphens.');
  await api.post('/api/auth/change-user-id', { currentPassword, userId });
  sessionStorage.removeItem('kb-customer-session');
  localStorage.removeItem('kb-customer-session');
}

export async function changeAppPassword(currentPassword: string, newPassword: string) {
  if (newPassword.length < 10) throw new Error('Choose a password with at least 10 characters.');
  await api.post('/api/auth/change-password', { currentPassword, newPassword });
  sessionStorage.removeItem('kb-customer-session');
  localStorage.removeItem('kb-customer-session');
}

export async function signOutAppUser() {
  const token = storedToken();
  if (!token) return;
  const response = await sendRequest('/api/auth/logout', 'POST', { sessionToken: token });
  if (response.status === 401) return;
  if (response.status < 200 || response.status >= 300) {
    throw new Error((response.data as any)?.error || 'Could not sign out. Your current work shift may still be active.');
  }
}

