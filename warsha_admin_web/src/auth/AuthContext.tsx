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
  login: (email: string, password: string) => Promise<void>;
  logout: () => Promise<void>;
}

type AuthContextValue = AuthState & AuthActions;

// ── Dev bypass ────────────────────────────────────────────────────────────────
// DEV BYPASS — remove before production.
// Initialise state directly so useEffect never calls setState synchronously.
const DEV_USER: AdminUser | null = import.meta.env.DEV
  ? { id: 'dev', email: 'dev@warsha.app', fullName: 'Dev Admin', role: 'ADMIN', profileImage: null }
  : null;

// ── Context ──────────────────────────────────────────────────────────────────

const AuthContext = createContext<AuthContextValue | null>(null);

// ── Provider ─────────────────────────────────────────────────────────────────

export function AuthProvider({ children }: { children: ReactNode }) {
  const [user, setUser] = useState<AdminUser | null>(DEV_USER);

  // isLoading is true only when we have a token to validate (production only).
  // Initialised lazily so it reads localStorage once on mount, not every render.
  const [isLoading, setIsLoading] = useState<boolean>(() => {
    if (import.meta.env.DEV) return false;
    return !!localStorage.getItem(TOKEN_STORAGE_KEY);
  });

  // On mount: validate the stored token against the API (production only).
  // All setState calls here happen inside async callbacks, not synchronously.
  useEffect(() => {
    if (import.meta.env.DEV) return;

    const token = localStorage.getItem(TOKEN_STORAGE_KEY);
    if (!token) return; // isLoading already false (no token → never true)

    apiClient
      .get<AdminUser>('/User/me')
      .then((res) => setUser(res.data))
      .catch(() => localStorage.removeItem(TOKEN_STORAGE_KEY))
      .finally(() => setIsLoading(false));
  }, []);

  const login = useCallback(async (email: string, password: string) => {
    const res = await apiClient.post<{ accessToken: string; refreshToken: string; user: AdminUser }>(
      '/Auth/login',
      { email, password },
    );
    localStorage.setItem(TOKEN_STORAGE_KEY, res.data.accessToken);
    localStorage.setItem(REFRESH_TOKEN_STORAGE_KEY, res.data.refreshToken);
    setUser(res.data.user);
  }, []);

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
    <AuthContext.Provider value={{ user, isLoading, login, logout }}>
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
