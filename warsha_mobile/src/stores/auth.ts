/**
 * Session state. Port of warsha_app/lib/features/auth/presentation/bloc/auth_bloc.dart.
 *
 * Differences from the Flutter bloc:
 * - Loading/error state lives in each screen (TanStack mutations). The store
 *   only holds the session: actions resolve on success and throw ApiError.
 * - Admin login is two-step: the backend answers login with
 *   `{ requiresOtp: true }` and emails a code that must go to
 *   /Auth/verify-login-otp. The Flutter app never handled this, so admin
 *   login was broken on mobile. `otp.purpose` tells the OTP screen which
 *   endpoint to call.
 */
import { create } from 'zustand';
import {
  ApiErrorCode,
  getUserMe,
  isApiError,
  postAuthForgotPassword,
  postAuthGoogle,
  postAuthLogin,
  postAuthLogout,
  postAuthRegister,
  postAuthResendOtp,
  postAuthResetPassword,
  postAuthVerifyLoginOtp,
  postAuthVerifyOtp,
  type AuthResponse,
  type RegisterRequest,
  type UserDto,
} from '@warsha/api';
import { googleIdToken } from '@/lib/googleSignIn';
import { secure, SecureKey } from '@/lib/storage';

export const UserRole = {
  Customer: 'CUSTOMER',
  WorkshopOwner: 'WORKSHOP_OWNER',
  Admin: 'ADMIN',
} as const;
export type UserRole = (typeof UserRole)[keyof typeof UserRole];

export interface AuthUser {
  id: string;
  email: string;
  fullName: string;
  nameAr: string | null;
  role: UserRole;
  photoUrl: string | null;
}

export type OtpPurpose = 'signup' | 'login';

export type AuthStatus = 'initial' | 'unauthenticated' | 'otpRequired' | 'authenticated';

interface AuthState {
  status: AuthStatus;
  user: AuthUser | null;
  otp: { email: string; purpose: OtpPurpose } | null;

  /** Restore the session on app start (Flutter: AuthCheckRequested). */
  bootstrap(): Promise<void>;
  login(email: string, password: string): Promise<void>;
  /**
   * Google's account picker, then the API signs in (linking or creating the
   * account; new accounts get `role`). Resolves false if the user cancelled.
   */
  loginWithGoogle(role?: UserRole): Promise<boolean>;
  register(req: RegisterRequest): Promise<void>;
  verifyOtp(code: string): Promise<void>;
  resendOtp(): Promise<void>;
  cancelVerification(): Promise<void>;
  forgotPassword(email: string): Promise<void>;
  resetPassword(email: string, code: string, newPassword: string): Promise<void>;
  logout(): Promise<void>;
  /** After a profile edit, so cached user data stays current. */
  setUser(user: UserDto): Promise<void>;
  /** Called by the API client when the session can't be refreshed. */
  expire(): void;
}

function toRole(role: string | null | undefined): UserRole {
  return role === UserRole.Admin || role === UserRole.WorkshopOwner ? role : UserRole.Customer;
}

export function toAuthUser(u: UserDto): AuthUser {
  return {
    id: u.id ?? '',
    email: u.email ?? '',
    fullName: u.fullName ?? '',
    nameAr: u.nameAr ?? null,
    role: toRole(u.role),
    photoUrl: u.profileImage ?? null,
  };
}

/** Message the backend sends when an unverified account tries to log in. */
const isEmailNotVerified = (e: unknown) =>
  isApiError(e) && e.message.toLowerCase().includes('email not verified');

async function savePendingOtp(email: string, purpose: OtpPurpose) {
  await secure.set(SecureKey.pendingVerificationEmail, email);
  await secure.set(SecureKey.pendingOtpPurpose, purpose);
}

async function clearPendingOtp() {
  await secure.remove(SecureKey.pendingVerificationEmail);
  await secure.remove(SecureKey.pendingOtpPurpose);
}

export const useAuthStore = create<AuthState>()((set, get) => {
  /** Persist tokens + user from a full AuthResponse and mark signed in. */
  const startSession = async (res: AuthResponse) => {
    if (!res.accessToken || !res.refreshToken || !res.user) {
      throw new Error('Incomplete auth response');
    }
    await clearPendingOtp();
    await secure.set(SecureKey.accessToken, res.accessToken);
    await secure.set(SecureKey.refreshToken, res.refreshToken);
    await secure.set(SecureKey.userRole, toRole(res.user.role));
    await secure.set(SecureKey.userInfo, JSON.stringify(res.user));
    set({ status: 'authenticated', user: toAuthUser(res.user), otp: null });
  };

  const requireOtp = async (email: string, purpose: OtpPurpose) => {
    await savePendingOtp(email, purpose);
    set({ status: 'otpRequired', otp: { email, purpose }, user: null });
  };

  const refreshUserInBackground = () => {
    getUserMe()
      .then((user) => (get().status === 'authenticated' ? get().setUser(user) : undefined))
      .catch(() => {
        /* keep the cached user; a 401 is handled by the API client */
      });
  };

  return {
    status: 'initial',
    user: null,
    otp: null,

    async bootstrap() {
      const pendingEmail = await secure.get(SecureKey.pendingVerificationEmail);
      if (pendingEmail) {
        const purpose = (await secure.get(SecureKey.pendingOtpPurpose)) === 'login' ? 'login' : 'signup';
        set({ status: 'otpRequired', otp: { email: pendingEmail, purpose } });
        return;
      }

      const token = await secure.get(SecureKey.accessToken);
      if (!token) {
        set({ status: 'unauthenticated' });
        return;
      }

      const cached = await secure.get(SecureKey.userInfo);
      if (cached) {
        try {
          const user = JSON.parse(cached) as UserDto;
          set({ status: 'authenticated', user: toAuthUser(user) });
          refreshUserInBackground();
          return;
        } catch {
          /* fall through to a network check */
        }
      }

      try {
        const user = await getUserMe();
        await secure.set(SecureKey.userInfo, JSON.stringify(user));
        set({ status: 'authenticated', user: toAuthUser(user) });
      } catch {
        await secure.clearAll();
        set({ status: 'unauthenticated', user: null });
      }
    },

    async login(email, password) {
      let res: AuthResponse;
      try {
        res = await postAuthLogin({ email, password });
      } catch (e) {
        if (isEmailNotVerified(e)) {
          await requireOtp(email, 'signup');
          return;
        }
        throw e;
      }
      if (res.requiresOtp) {
        await requireOtp(email, 'login');
        return;
      }
      await startSession(res);
    },

    async loginWithGoogle(role) {
      const idToken = await googleIdToken();
      if (!idToken) return false;
      await startSession(await postAuthGoogle({ idToken, role }));
      return true;
    },

    async register(req) {
      await postAuthRegister(req);
      await requireOtp(req.email, 'signup');
    },

    async verifyOtp(code) {
      const otp = get().otp;
      if (!otp) throw new Error('No verification in progress');
      const body = { email: otp.email, code };
      const res = otp.purpose === 'login' ? await postAuthVerifyLoginOtp(body) : await postAuthVerifyOtp(body);
      await startSession(res);
    },

    async resendOtp() {
      const otp = get().otp;
      if (!otp) return;
      if (otp.purpose === 'login') {
        // The backend has no resend for login codes; a fresh login sends a new one.
        throw new Error('RESEND_REQUIRES_LOGIN');
      }
      await postAuthResendOtp({ email: otp.email });
    },

    async cancelVerification() {
      await clearPendingOtp();
      set({ status: 'unauthenticated', otp: null });
    },

    async forgotPassword(email) {
      await postAuthForgotPassword({ email });
    },

    async resetPassword(email, code, newPassword) {
      await postAuthResetPassword({ email, code, newPassword });
    },

    async logout() {
      const refreshToken = await secure.get(SecureKey.refreshToken);
      if (refreshToken) {
        await postAuthLogout({ refreshToken }).catch(() => {
          /* log out locally even if the server call fails */
        });
      }
      await secure.clearAll();
      set({ status: 'unauthenticated', user: null, otp: null });
    },

    async setUser(user) {
      await secure.set(SecureKey.userInfo, JSON.stringify(user));
      set({ user: toAuthUser(user) });
    },

    expire() {
      if (get().status === 'authenticated') set({ status: 'unauthenticated', user: null });
    },
  };
});

/** True for the backend's disabled-account error (Flutter routes it to /account-disabled). */
export const isAccountDisabled = (e: unknown) => isApiError(e) && e.is(ApiErrorCode.AccountDisabled);
