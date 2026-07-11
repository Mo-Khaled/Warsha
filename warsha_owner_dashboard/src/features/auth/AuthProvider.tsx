import { useCallback, useEffect, useState, type ReactNode } from 'react';
import { apiClient, tokenStorage } from '@/api/client';
import { WORKSHOP_OWNER_ROLE, type User } from '@/features/shared/types';
import { AuthContext } from './authContext';

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [isLoading, setIsLoading] = useState(tokenStorage.hasAccessToken);

  useEffect(() => {
    if (!tokenStorage.hasAccessToken()) return;

    async function restoreSession() {
      try {
        const { data } = await apiClient.get<User>('/User/me');
        setUser(data);
      } finally {
        setIsLoading(false);
      }
    }
    void restoreSession();
  }, []);

  const login = useCallback(async (email: string, password: string, rememberMe: boolean) => {
    const { data } = await apiClient.post('/Auth/login', { email, password });

    // Only persist a session for workshop owners — this dashboard has no use
    // for other roles, and storing their tokens here would leave a live
    // session sitting in this origin's localStorage for an account that can
    // never actually use it.
    if (!data.requiresOtp && data.user?.role === WORKSHOP_OWNER_ROLE) {
      tokenStorage.store(data.accessToken, data.refreshToken, rememberMe);
      setUser(data.user);
    }

    return data;
  }, []);

  const logout = useCallback(async () => {
    try {
      await apiClient.post('/Auth/logout');
    } finally {
      tokenStorage.clear();
      setUser(null);
    }
  }, []);

  return <AuthContext.Provider value={{ user, isLoading, login, logout }}>{children}</AuthContext.Provider>;
}
