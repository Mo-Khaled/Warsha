import { useState, type FormEvent } from 'react';
import { Navigate, useNavigate } from 'react-router';
import { AlertCircle, ArrowRight, Eye, EyeOff, Wrench } from 'lucide-react';
import { extractErrorMessage } from '@/api/client';
import { WORKSHOP_OWNER_ROLE } from '@/features/shared/types';
import { useAuth } from './useAuth';

export function LoginPage() {
  const { login, user } = useAuth();
  const navigate = useNavigate();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [isPasswordVisible, setIsPasswordVisible] = useState(false);
  const [rememberMe, setRememberMe] = useState(true);
  const [error, setError] = useState('');
  const [isSubmitting, setIsSubmitting] = useState(false);

  if (user) return <Navigate to="/dashboard" replace />;

  async function submit(event: FormEvent) {
    event.preventDefault();
    setError('');
    setIsSubmitting(true);
    try {
      const response = await login(email, password, rememberMe);
      if (response.requiresOtp) {
        setError('This account requires OTP verification. Complete it in the Warsha mobile app.');
      } else if (response.user?.role !== WORKSHOP_OWNER_ROLE) {
        setError('This dashboard is available only to workshop owners.');
      } else {
        navigate('/dashboard');
      }
    } catch (submitError) {
      setError(
        extractErrorMessage(
          submitError,
          'We could not sign you in. Check your email and password, then try again.',
        ),
      );
    } finally {
      setIsSubmitting(false);
    }
  }

  return (
    <main className="login-page">
      <section className="login-panel">
        <div className="brand">
          <span className="brand-mark">
            <Wrench size={21} />
          </span>
          <span>Warsha</span>
          <em>OWNER</em>
        </div>
        <div className="login-copy">
          <h1>Run your workshop with clarity.</h1>
          <p>Manage incoming bookings, business details, availability, and customer feedback in one place.</p>
        </div>
      </section>
      <section className="login-form-area">
        <form className="login-form" onSubmit={submit}>
          <div>
            <p className="form-kicker">WORKSHOP OWNER</p>
            <h2>Welcome back</h2>
            <p className="muted">Sign in to access your workshop operations.</p>
          </div>
          <label>
            Email address
            <input
              type="email"
              value={email}
              onChange={(event) => setEmail(event.target.value)}
              autoComplete="email"
              required
            />
          </label>
          <label>
            Password
            <span className="password-field"><input type={isPasswordVisible ? 'text' : 'password'} value={password} onChange={(event) => setPassword(event.target.value)} autoComplete="current-password" required /><button type="button" onClick={() => setIsPasswordVisible((visible) => !visible)} aria-label={isPasswordVisible ? 'Hide password' : 'Show password'} aria-pressed={isPasswordVisible}>{isPasswordVisible ? <EyeOff size={18} /> : <Eye size={18} />}</button></span>
          </label>
          <label className="remember-me"><input type="checkbox" checked={rememberMe} onChange={(event) => setRememberMe(event.target.checked)} /> <span>Remember me on this device</span></label>
          {error && (
            <p className="form-error">
              <AlertCircle size={16} />
              {error}
            </p>
          )}
          <button className="primary-button" disabled={isSubmitting}>
            {isSubmitting ? (
              'Signing in…'
            ) : (
              <>
                Sign in <ArrowRight size={17} />
              </>
            )}
          </button>
        </form>
      </section>
    </main>
  );
}
