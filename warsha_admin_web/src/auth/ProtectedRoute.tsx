import { Navigate, Outlet } from 'react-router';
import { useAuth } from './AuthContext';
import { C } from '@/components/ui/tokens';

export function ProtectedRoute() {
  const { user, isLoading } = useAuth();

  if (isLoading) {
    return (
      <div
        className="flex h-screen items-center justify-center"
        style={{ backgroundColor: C.bg }}
      >
        <div
          className="h-8 w-8 animate-spin rounded-full border-2 border-t-transparent"
          style={{ borderColor: C.border, borderTopColor: C.accent }}
        />
      </div>
    );
  }

  if (!user) {
    return <Navigate to="/login" replace />;
  }

  if (user.role !== 'ADMIN') {
    return (
      <div
        className="flex h-screen flex-col items-center justify-center gap-3"
        style={{ backgroundColor: C.bg }}
      >
        <p style={{ color: C.text, fontSize: 18, fontWeight: 600 }}>Access Denied</p>
        <p style={{ color: C.textSecond, fontSize: 14 }}>
          This panel requires an ADMIN account.
        </p>
        <button
          onClick={() => { localStorage.clear(); window.location.href = '/login'; }}
          style={{ color: C.accent, fontSize: 14, fontWeight: 600 }}
        >
          Sign out
        </button>
      </div>
    );
  }

  return <Outlet />;
}
