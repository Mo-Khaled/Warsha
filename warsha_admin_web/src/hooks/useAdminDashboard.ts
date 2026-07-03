import { useQuery } from '@tanstack/react-query';
import { getAdminDashboardStats } from '@/api/dashboard';
import { getPendingWorkshops }    from '@/api/workshops';
import { getAdminUsers }          from '@/api/users';

export function useAdminDashboardStats() {
  return useQuery({
    queryKey: ['admin-dashboard-stats'],
    queryFn:  getAdminDashboardStats,
  });
}

export function usePendingWorkshops() {
  return useQuery({
    queryKey: ['admin-pending-workshops'],
    queryFn:  getPendingWorkshops,
  });
}

export function useRecentUsers() {
  return useQuery({
    queryKey: ['admin-users', { page: 1, pageSize: 5 }],
    queryFn:  () => getAdminUsers(1, 5),
  });
}
