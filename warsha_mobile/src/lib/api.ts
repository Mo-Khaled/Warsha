/**
 * Wires the shared @warsha/api client to this app: secure token storage,
 * session expiry -> auth store, and the current language on every request.
 * Imported once from the root layout, before any query runs.
 */
import { QueryClient } from '@tanstack/react-query';
import { configureApiClient, isApiError, DEFAULT_BASE_URL } from '@warsha/api';
import i18n from '@/i18n';
import { prefs, PrefKey, tokenStore } from '@/lib/storage';
import { useAuthStore } from '@/stores/auth';

export const API_BASE_URL = process.env.EXPO_PUBLIC_API_BASE_URL || DEFAULT_BASE_URL;

/** SignalR hubs live at the server root, not under /api. */
export const REALTIME_BASE_URL = API_BASE_URL.replace(/\/api\/?$/, '');

configureApiClient({
  baseURL: API_BASE_URL,
  tokenStore,
  onAuthExpired: () => useAuthStore.getState().expire(),
  getHeaders: () => ({ 'Accept-Language': i18n.language }),
});

export const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      staleTime: 30_000,
      retry: (failureCount, error) => {
        // Don't retry client errors; the backend gave a definitive answer.
        if (isApiError(error) && error.kind !== 'network' && error.kind !== 'server') return false;
        return failureCount < 2;
      },
    },
  },
});

// Signing out (or into another account) drops everything cached for the
// previous one, so the next person on this phone never sees their data.
useAuthStore.subscribe((state, prev) => {
  const signedOut = prev.status === 'authenticated' && state.status !== 'authenticated';
  const switched = !!prev.user && !!state.user && prev.user.id !== state.user.id;
  if (signedOut || switched) {
    queryClient.clear();
    prefs.remove(PrefKey.primaryVehicleId);
  }
});
