import { apiClient } from './client';

export interface AdminDashboardStats {
  totalUsers:       number;
  totalWorkshops:   number;
  pendingApprovals: number;
  pendingUpdates:   number;
  activeBookings:   number;
  totalReviews:     number;
}

export async function getAdminDashboardStats(): Promise<AdminDashboardStats> {
  const res = await apiClient.get<AdminDashboardStats>('/Dashboard/admin');
  return res.data;
}
