import { createBrowserRouter, Navigate, RouterProvider } from 'react-router';
import { AdminShell } from '@/components/layout/AdminShell';
import { ProtectedRoute } from '@/auth/ProtectedRoute';
import { LoginPage } from '@/auth/LoginPage';
import { DashboardPage } from '@/pages/DashboardPage';
import { UsersPage } from '@/pages/UsersPage';
import { WorkshopsPage } from '@/pages/WorkshopsPage';
import { WorkshopDetailPage } from '@/pages/WorkshopDetailPage';
import { PendingUpdatesPage } from '@/pages/PendingUpdatesPage';
import { LookupsPage } from '@/pages/LookupsPage';
import { LookupBrandsPage } from '@/pages/LookupBrandsPage';
import { LookupDetailPage } from '@/pages/LookupDetailPage';
import { VehiclePhotosPage } from '@/pages/VehiclePhotosPage';
import { ServicesPage } from '@/pages/ServicesPage';
import { ReviewsPage } from '@/pages/ReviewsPage';
import { SupportTicketsPage } from '@/pages/SupportTicketsPage';
import { AnnouncementsPage } from '@/pages/AnnouncementsPage';
import { BroadcastPage } from '@/pages/BroadcastPage';
import { SettingsPage } from '@/pages/SettingsPage';

const router = createBrowserRouter([
  // Root redirect
  { index: true, element: <Navigate to="/admin/dashboard" replace /> },

  // Login (public)
  { path: '/login', element: <LoginPage /> },

  // Admin (protected) — shell layout wraps all admin routes
  {
    element: <ProtectedRoute />,
    children: [
      {
        element: <AdminShell />,
        children: [
          { path: '/admin/dashboard',                    element: <DashboardPage />      },
          { path: '/admin/users',                        element: <UsersPage />          },
          { path: '/admin/workshops',                    element: <WorkshopsPage />      },
          { path: '/admin/workshops/pending-updates',    element: <PendingUpdatesPage /> },
          { path: '/admin/workshops/:id',                element: <WorkshopDetailPage /> },
          { path: '/admin/lookups',                      element: <LookupsPage />        },
          { path: '/admin/lookups/brands',               element: <LookupBrandsPage />   },
          { path: '/admin/lookups/vehicle-photos',       element: <VehiclePhotosPage />  },
          { path: '/admin/lookups/:type',                element: <LookupDetailPage />   },
          { path: '/admin/services',                     element: <ServicesPage />       },
          { path: '/admin/reviews',                      element: <ReviewsPage />        },
          { path: '/admin/support-tickets',              element: <SupportTicketsPage /> },
          { path: '/admin/announcements',                element: <AnnouncementsPage /> },
          { path: '/admin/broadcast',                    element: <BroadcastPage />      },
          { path: '/admin/settings',                     element: <SettingsPage />       },
          { path: '/admin/settings/:section',            element: <SettingsPage />       },
          // Catch-all inside admin → redirect to dashboard
          { path: '/admin/*',                            element: <Navigate to="/admin/dashboard" replace /> },
        ],
      },
    ],
  },

  // Catch-all → redirect to root
  { path: '*', element: <Navigate to="/" replace /> },
]);

export function App() {
  return <RouterProvider router={router} />;
}
