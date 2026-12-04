/**
 * Port of warsha_app/test/features/auth/presentation/bloc/auth_bloc_test.dart,
 * plus the admin login-OTP flow the Flutter app never handled.
 */
import * as api from '@warsha/api';
import { ApiError, ApiErrorCode, type UserDto } from '@warsha/api';
import { isAccountDisabled, useAuthStore, UserRole } from '../auth';

const mockStore = new Map<string, string>();
jest.mock('expo-secure-store', () => ({
  getItemAsync: jest.fn(async (k: string) => mockStore.get(k) ?? null),
  setItemAsync: jest.fn(async (k: string, v: string) => void mockStore.set(k, v)),
  deleteItemAsync: jest.fn(async (k: string) => void mockStore.delete(k)),
}));
jest.mock('expo-sqlite/kv-store', () => ({
  __esModule: true,
  default: { getItemSync: jest.fn(() => null), setItemSync: jest.fn(), removeItemSync: jest.fn() },
}));
jest.mock('@warsha/api', () => {
  const actual = jest.requireActual('@warsha/api');
  return {
    ...actual,
    getUserMe: jest.fn(),
    postAuthLogin: jest.fn(),
    postAuthLogout: jest.fn(),
    postAuthRegister: jest.fn(),
    postAuthResendOtp: jest.fn(),
    postAuthVerifyOtp: jest.fn(),
    postAuthVerifyLoginOtp: jest.fn(),
    postAuthForgotPassword: jest.fn(),
    postAuthResetPassword: jest.fn(),
  };
});

const mocked = api as jest.Mocked<typeof api>;

const user: UserDto = { id: 'u1', email: 'a@b.com', fullName: 'Ali', role: 'CUSTOMER' };
const session = { accessToken: 'at', refreshToken: 'rt', user };

beforeEach(() => {
  mockStore.clear();
  jest.clearAllMocks();
  useAuthStore.setState({ status: 'initial', user: null, otp: null });
});

describe('bootstrap', () => {
  it('is unauthenticated without a token', async () => {
    await useAuthStore.getState().bootstrap();
    expect(useAuthStore.getState().status).toBe('unauthenticated');
  });

  it('restores the cached user when a token exists', async () => {
    mockStore.set('access_token', 'at');
    mockStore.set('user_info', JSON.stringify({ ...user, role: 'WORKSHOP_OWNER' }));
    mocked.getUserMe.mockResolvedValue(user as never);
    await useAuthStore.getState().bootstrap();
    const s = useAuthStore.getState();
    expect(s.status).toBe('authenticated');
    expect(s.user?.role).toBe(UserRole.WorkshopOwner);
  });

  it('fetches the user when nothing is cached, and clears storage if that fails', async () => {
    mockStore.set('access_token', 'at');
    mocked.getUserMe.mockRejectedValue(new ApiError('unauthorized', 'nope', { status: 401 }));
    await useAuthStore.getState().bootstrap();
    expect(useAuthStore.getState().status).toBe('unauthenticated');
    expect(mockStore.size).toBe(0);
  });

  it('resumes a pending verification', async () => {
    mockStore.set('pending_verification_email', 'a@b.com');
    mockStore.set('pending_otp_purpose', 'login');
    await useAuthStore.getState().bootstrap();
    expect(useAuthStore.getState()).toMatchObject({ status: 'otpRequired', otp: { email: 'a@b.com', purpose: 'login' } });
  });
});

describe('login', () => {
  it('stores tokens and signs in', async () => {
    mocked.postAuthLogin.mockResolvedValue(session as never);
    await useAuthStore.getState().login('a@b.com', 'Passw0rd!');
    expect(useAuthStore.getState().status).toBe('authenticated');
    expect(mockStore.get('access_token')).toBe('at');
    expect(mockStore.get('refresh_token')).toBe('rt');
    expect(mockStore.get('user_role')).toBe('CUSTOMER');
  });

  it('asks for the signup code when the email is not verified', async () => {
    mocked.postAuthLogin.mockRejectedValue(new ApiError('validation', 'Email not verified', { status: 400 }));
    await useAuthStore.getState().login('a@b.com', 'x');
    expect(useAuthStore.getState()).toMatchObject({ status: 'otpRequired', otp: { purpose: 'signup' } });
    expect(mockStore.get('pending_verification_email')).toBe('a@b.com');
  });

  it('asks for a login code when the backend requires one (admins)', async () => {
    mocked.postAuthLogin.mockResolvedValue({ requiresOtp: true } as never);
    await useAuthStore.getState().login('admin@b.com', 'x');
    expect(useAuthStore.getState()).toMatchObject({ status: 'otpRequired', otp: { email: 'admin@b.com', purpose: 'login' } });
  });

  it('rethrows other errors and stays signed out', async () => {
    const err = new ApiError('unauthorized', 'Invalid credentials', { status: 401 });
    mocked.postAuthLogin.mockRejectedValue(err);
    useAuthStore.setState({ status: 'unauthenticated' });
    await expect(useAuthStore.getState().login('a@b.com', 'x')).rejects.toBe(err);
    expect(useAuthStore.getState().status).toBe('unauthenticated');
  });

  it('flags a disabled account', () => {
    expect(isAccountDisabled(new ApiError('forbidden', 'x', { status: 403, code: ApiErrorCode.AccountDisabled }))).toBe(true);
    expect(isAccountDisabled(new ApiError('forbidden', 'x', { status: 403 }))).toBe(false);
  });
});

describe('register and verification', () => {
  it('register moves to the signup code', async () => {
    mocked.postAuthRegister.mockResolvedValue(undefined as never);
    await useAuthStore.getState().register({ email: 'a@b.com', password: 'p', fullName: 'Ali' } as never);
    expect(useAuthStore.getState()).toMatchObject({ status: 'otpRequired', otp: { purpose: 'signup' } });
  });

  it('verifies a signup code against /Auth/verify-otp', async () => {
    useAuthStore.setState({ status: 'otpRequired', otp: { email: 'a@b.com', purpose: 'signup' } });
    mockStore.set('pending_verification_email', 'a@b.com');
    mocked.postAuthVerifyOtp.mockResolvedValue(session as never);
    await useAuthStore.getState().verifyOtp('123456');
    expect(mocked.postAuthVerifyOtp).toHaveBeenCalledWith({ email: 'a@b.com', code: '123456' });
    expect(mocked.postAuthVerifyLoginOtp).not.toHaveBeenCalled();
    expect(useAuthStore.getState().status).toBe('authenticated');
    expect(mockStore.has('pending_verification_email')).toBe(false);
  });

  it('verifies a login code against /Auth/verify-login-otp', async () => {
    useAuthStore.setState({ status: 'otpRequired', otp: { email: 'admin@b.com', purpose: 'login' } });
    mocked.postAuthVerifyLoginOtp.mockResolvedValue({ ...session, user: { ...user, role: 'ADMIN' } } as never);
    await useAuthStore.getState().verifyOtp('654321');
    expect(mocked.postAuthVerifyLoginOtp).toHaveBeenCalledWith({ email: 'admin@b.com', code: '654321' });
    expect(useAuthStore.getState().user?.role).toBe(UserRole.Admin);
  });

  it('resends only signup codes', async () => {
    useAuthStore.setState({ status: 'otpRequired', otp: { email: 'a@b.com', purpose: 'signup' } });
    await useAuthStore.getState().resendOtp();
    expect(mocked.postAuthResendOtp).toHaveBeenCalledWith({ email: 'a@b.com' });

    useAuthStore.setState({ otp: { email: 'a@b.com', purpose: 'login' } });
    await expect(useAuthStore.getState().resendOtp()).rejects.toThrow('RESEND_REQUIRES_LOGIN');
  });

  it('cancel clears the pending verification', async () => {
    mockStore.set('pending_verification_email', 'a@b.com');
    useAuthStore.setState({ status: 'otpRequired', otp: { email: 'a@b.com', purpose: 'signup' } });
    await useAuthStore.getState().cancelVerification();
    expect(useAuthStore.getState()).toMatchObject({ status: 'unauthenticated', otp: null });
    expect(mockStore.size).toBe(0);
  });
});

describe('logout and expiry', () => {
  it('logs out locally even when the server call fails', async () => {
    mockStore.set('refresh_token', 'rt');
    mockStore.set('access_token', 'at');
    mocked.postAuthLogout.mockRejectedValue(new Error('offline'));
    useAuthStore.setState({ status: 'authenticated', user: { id: 'u1' } as never });
    await useAuthStore.getState().logout();
    expect(mocked.postAuthLogout).toHaveBeenCalledWith({ refreshToken: 'rt' });
    expect(useAuthStore.getState()).toMatchObject({ status: 'unauthenticated', user: null });
    expect(mockStore.size).toBe(0);
  });

  it('expire signs out an authenticated session only', () => {
    useAuthStore.setState({ status: 'otpRequired' });
    useAuthStore.getState().expire();
    expect(useAuthStore.getState().status).toBe('otpRequired');

    useAuthStore.setState({ status: 'authenticated' });
    useAuthStore.getState().expire();
    expect(useAuthStore.getState().status).toBe('unauthenticated');
  });
});
