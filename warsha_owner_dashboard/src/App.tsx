import { Navigate, createBrowserRouter, RouterProvider } from 'react-router';
import { useAuth } from '@/features/auth/useAuth';
import { LoginPage } from '@/features/auth/LoginPage';
import { OwnerShell } from '@/features/layout/OwnerShell';
import { WORKSHOP_OWNER_ROLE } from '@/features/shared/types';
import { DashboardPage } from '@/features/owner/DashboardPage';
import { BookingsPage } from '@/features/owner/BookingsPage';
import { WorkshopPage } from '@/features/owner/WorkshopPage';
import { ReviewsPage } from '@/features/owner/ReviewsPage';
import { SettingsPage } from '@/features/owner/SettingsPage';

function ProtectedOwnerRoute() {
  const { user, isLoading } = useAuth();
  if (isLoading) return <div className="page-loading">Loading your workspace…</div>;
  return user?.role === WORKSHOP_OWNER_ROLE ? <OwnerShell /> : <Navigate to="/login" replace />;
}

const router = createBrowserRouter([
  { path: '/login', element: <LoginPage /> },
  {
    element: <ProtectedOwnerRoute />,
    children: [
      { path: '/dashboard', element: <DashboardPage /> },
      { path: '/bookings', element: <BookingsPage /> },
      { path: '/workshop', element: <WorkshopPage /> },
      { path: '/reviews', element: <ReviewsPage /> },
      { path: '/settings', element: <SettingsPage /> },
    ],
  },
  { path: '*', element: <Navigate to="/dashboard" replace /> },
]);

export function App() {
  return <RouterProvider router={router} />;
}
