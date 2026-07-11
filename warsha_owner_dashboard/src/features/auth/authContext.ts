import { createContext } from 'react';
import type { AuthResponse, User } from '@/features/shared/types';

export interface AuthContextValue {
  user: User | null;
  isLoading: boolean;
  login(email: string, password: string, rememberMe: boolean): Promise<AuthResponse>;
  logout(): Promise<void>;
}

export const AuthContext = createContext<AuthContextValue | null>(null);
