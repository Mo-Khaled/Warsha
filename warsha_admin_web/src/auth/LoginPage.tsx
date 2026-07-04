import { useState, type FormEvent } from 'react';
import { useNavigate } from 'react-router';
import { useAuth } from './AuthContext';
import { C } from '@/components/ui/tokens';

export function LoginPage() {
  const { login, verifyLoginOtp } = useAuth();
  const navigate = useNavigate();
  const [step, setStep] = useState<'credentials' | 'otp'>('credentials');
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [code, setCode] = useState('');
  const [error, setError] = useState('');
  const [loading, setLoading] = useState(false);

  async function handleCredentialsSubmit(e: FormEvent) {
    e.preventDefault();
    if (!email.trim() || !password) return;

    setError('');
    setLoading(true);
    try {
      const { requiresOtp } = await login(email.trim(), password);
      if (requiresOtp) {
        setStep('otp');
        return;
      }
      navigate('/admin/dashboard', { replace: true });
    } catch {
      setError('Invalid email or password.');
    } finally {
      setLoading(false);
    }
  }

  async function handleOtpSubmit(e: FormEvent) {
    e.preventDefault();
    if (!code.trim()) return;

    setError('');
    setLoading(true);
    try {
      await verifyLoginOtp(email.trim(), code.trim());
      navigate('/admin/dashboard', { replace: true });
    } catch {
      setError('Invalid or expired code.');
    } finally {
      setLoading(false);
    }
  }

  return (
    <div
      className="flex h-screen items-center justify-center"
      style={{ backgroundColor: C.bg, fontFamily: 'var(--font-warsha)' }}
    >
      <div
        className="w-full max-w-105 rounded-2xl bg-white p-8"
        style={{ boxShadow: C.shadowLg }}
      >
        {/* Logo */}
        <div className="mb-8 flex items-center gap-2.5">
          <div
            className="flex h-8 w-8 items-center justify-center rounded-lg"
            style={{ backgroundColor: '#111111' }}
          >
            <span style={{ color: '#FFFFFF', fontSize: 14, fontWeight: 800 }}>W</span>
          </div>
          <span style={{ color: C.text, fontSize: 20, fontWeight: 800, letterSpacing: '-0.02em' }}>
            Warsha
          </span>
          <span
            className="rounded px-1.5 py-0.5"
            style={{ backgroundColor: 'rgba(124,58,237,0.1)', color: '#7C3AED', fontSize: 10, fontWeight: 700 }}
          >
            ADMIN
          </span>
        </div>

        {step === 'credentials' ? (
          <>
            <h1 style={{ color: C.text, fontSize: 22, fontWeight: 700, marginBottom: 4 }}>
              Sign in
            </h1>
            <p style={{ color: C.textSecond, fontSize: 14, marginBottom: 24 }}>
              Admin access only
            </p>

            <form onSubmit={handleCredentialsSubmit} className="flex flex-col gap-4">
              <div className="flex flex-col gap-1.5">
                <label style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>Email</label>
                <input
                  type="email"
                  value={email}
                  onChange={(e) => setEmail(e.target.value)}
                  placeholder="admin@warsha.app"
                  required
                  className="w-full rounded-lg border px-3 outline-none"
                  style={{ height: 40, borderColor: C.border, fontSize: 14, color: C.text }}
                />
              </div>

              <div className="flex flex-col gap-1.5">
                <label style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>Password</label>
                <input
                  type="password"
                  value={password}
                  onChange={(e) => setPassword(e.target.value)}
                  placeholder="••••••••"
                  required
                  className="w-full rounded-lg border px-3 outline-none"
                  style={{ height: 40, borderColor: C.border, fontSize: 14, color: C.text }}
                />
              </div>

              {error && (
                <p style={{ color: C.error, fontSize: 13 }}>{error}</p>
              )}

              <button
                type="submit"
                disabled={loading || !email || !password}
                className="flex h-10 w-full items-center justify-center rounded-lg transition-opacity"
                style={{
                  backgroundColor: loading || !email || !password ? '#93B4FB' : C.accent,
                  color: '#FFFFFF',
                  fontSize: 14,
                  fontWeight: 600,
                  cursor: loading || !email || !password ? 'not-allowed' : 'pointer',
                }}
              >
                {loading ? (
                  <div className="h-4 w-4 animate-spin rounded-full border-2 border-white border-t-transparent" />
                ) : (
                  'Sign in'
                )}
              </button>
            </form>
          </>
        ) : (
          <>
            <h1 style={{ color: C.text, fontSize: 22, fontWeight: 700, marginBottom: 4 }}>
              Enter verification code
            </h1>
            <p style={{ color: C.textSecond, fontSize: 14, marginBottom: 24 }}>
              We sent a 6-digit code to {email}
            </p>

            <form onSubmit={handleOtpSubmit} className="flex flex-col gap-4">
              <div className="flex flex-col gap-1.5">
                <label style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>Code</label>
                <input
                  type="text"
                  inputMode="numeric"
                  value={code}
                  onChange={(e) => setCode(e.target.value)}
                  placeholder="123456"
                  maxLength={6}
                  required
                  className="w-full rounded-lg border px-3 outline-none"
                  style={{ height: 40, borderColor: C.border, fontSize: 14, color: C.text }}
                />
              </div>

              {error && (
                <p style={{ color: C.error, fontSize: 13 }}>{error}</p>
              )}

              <button
                type="submit"
                disabled={loading || !code}
                className="flex h-10 w-full items-center justify-center rounded-lg transition-opacity"
                style={{
                  backgroundColor: loading || !code ? '#93B4FB' : C.accent,
                  color: '#FFFFFF',
                  fontSize: 14,
                  fontWeight: 600,
                  cursor: loading || !code ? 'not-allowed' : 'pointer',
                }}
              >
                {loading ? (
                  <div className="h-4 w-4 animate-spin rounded-full border-2 border-white border-t-transparent" />
                ) : (
                  'Verify'
                )}
              </button>

              <button
                type="button"
                onClick={() => {
                  setStep('credentials');
                  setCode('');
                  setError('');
                }}
                style={{ color: C.textSecond, fontSize: 13, textAlign: 'center' }}
              >
                Back to sign in
              </button>
            </form>
          </>
        )}
      </div>
    </div>
  );
}
