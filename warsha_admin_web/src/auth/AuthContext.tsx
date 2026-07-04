import {
  createContext,
  useCallback,
  useContext,
  useEffect,
  useState,
  type ReactNode,
} from 'react';
import { apiClient, TOKEN_STORAGE_KEY, REFRESH_TOKEN_STORAGE_KEY } from '@/api/client';

// ── Types ────────────────────────────────────────────────────────────────────

export interface AdminUser {
  id: string;
  email: string;
  fullName: string;
  role: string;
  profileImage: string | null;
}

interface AuthState {
  user: AdminUser | null;
  isLoading: boolean;
}

interface AuthActions {
  login: (email: string, password: string) => Promise<{ requiresOtp: boolean }>;
  verifyLoginOtp: (email: string, code: string) => Promise<void>;
  logout: () => Promise<void>;
}

type AuthContextValue = AuthState & AuthActions;

// ── Context ──────────────────────────────────────────────────────────────────

const AuthContext = createContext<AuthContextValue | null>(null);

// ── Provider ─────────────────────────────────────────────────────────────────

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AdminUser | null>(null);

  // isLoading is true when a token is stored and we need to validate it.
  const [isLoading, setIsLoading] = useState<boolean>(
    () => !!localStorage.getItem(TOKEN_STORAGE_KEY),
  );

  // On mount: validate the stored token against the API.
  useEffect(() => {
    const token = localStorage.getItem(TOKEN_STORAGE_KEY);
    if (!token) return;

    apiClient
      .get<AdminUser>('/User/me')
      .then((res) => setUser(res.data))
      .catch(() => {
        localStorage.removeItem(TOKEN_STORAGE_KEY);
        localStorage.removeItem(REFRESH_TOKEN_STORAGE_KEY);
      })
      .finally(() => setIsLoading(false));
  }, []);

  const applyAuthResult = useCallback(
    (data: { accessToken: string; refreshToken: string; user: AdminUser }) => {
      localStorage.setItem(TOKEN_STORAGE_KEY, data.accessToken);
      localStorage.setItem(REFRESH_TOKEN_STORAGE_KEY, data.refreshToken);
      setUser(data.user);
    },
    [],
  );

  const login = useCallback(
    async (email: string, password: string) => {
      const res = await apiClient.post<{
        requiresOtp: boolean;
        accessToken: string;
        refreshToken: string;
        user: AdminUser;
      }>('/Auth/login', { email, password });

      if (res.data.requiresOtp) return { requiresOtp: true };

      applyAuthResult(res.data);
      return { requiresOtp: false };
    },
    [applyAuthResult],
  );

  const verifyLoginOtp = useCallback(
    async (email: string, code: string) => {
      const res = await apiClient.post<{ accessToken: string; refreshToken: string; user: AdminUser }>(
        '/Auth/verify-login-otp',
        { email, code },
      );
      applyAuthResult(res.data);
    },
    [applyAuthResult],
  );

  const logout = useCallback(async () => {
    const refreshToken = localStorage.getItem(REFRESH_TOKEN_STORAGE_KEY) ?? '';
    try {
      await apiClient.post('/Auth/logout', { refreshToken });
    } finally {
      localStorage.removeItem(TOKEN_STORAGE_KEY);
      localStorage.removeItem(REFRESH_TOKEN_STORAGE_KEY);
      setUser(null);
    }
  }, []);

  return (
    <AuthContext.Provider value={{ user, isLoading, login, verifyLoginOtp, logout }}>
      {children}
    </AuthContext.Provider>
  );
}

// ── Hook ─────────────────────────────────────────────────────────────────────
// eslint-disable-next-line react-refresh/only-export-components
export function useAuth(): AuthContextValue {
  const ctx = useContext(AuthContext);
  if (!ctx) throw new Error('useAuth must be used within AuthProvider');
  return ctx;
}
