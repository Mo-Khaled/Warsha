import { useCallback, useEffect, useState, type ReactNode } from 'react';
import { apiClient, tokenStorage } from '@/api/client';
import { WORKSHOP_OWNER_ROLE, type User } from '@/features/shared/types';
import { AuthContext } from './authContext';

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<User | null>(null);
  const [isLoading, setIsLoading] = useState(Boolean(localStorage.getItem(tokenStorage.accessTokenKey)));

  useEffect(() => {
    if (!localStorage.getItem(tokenStorage.accessTokenKey)) return;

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

  const login = useCallback(async (email: string, password: string) => {
    const { data } = await apiClient.post('/Auth/login', { email, password });

    // Only persist a session for workshop owners — this dashboard has no use
    // for other roles, and storing their tokens here would leave a live
    // session sitting in this origin's localStorage for an account that can
    // never actually use it.
    if (!data.requiresOtp && data.user?.role === WORKSHOP_OWNER_ROLE) {
      localStorage.setItem(tokenStorage.accessTokenKey, data.accessToken);
      localStorage.setItem(tokenStorage.refreshTokenKey, data.refreshToken);
      setUser(data.user);
    }

    return data;
  }, []);

  const logout = useCallback(async () => {
    try {
      await apiClient.post('/Auth/logout');
    } finally {
      localStorage.clear();
      setUser(null);
    }
  }, []);

  return <AuthContext.Provider value={{ user, isLoading, login, logout }}>{children}</AuthContext.Provider>;
}
