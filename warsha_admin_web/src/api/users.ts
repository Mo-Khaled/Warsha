import { apiClient } from './client';

export interface AdminUserSummary {
  id:           string;
  email:        string;
  fullName:     string;
  phone:        string | null;
  profileImage: string | null;
  role:         string;
  emailVerified:boolean;
  isActive:     boolean;
  createdAt:    string;
}

export interface AdminUsersPage {
  users:      AdminUserSummary[];
  totalCount: number;
}

export async function getAdminUsers(page = 1, pageSize = 20): Promise<AdminUsersPage> {
  const res = await apiClient.get<AdminUserSummary[]>('/Admin/users', {
    params: { page, pageSize },
  });
  const totalCount = parseInt(res.headers['x-total-count'] ?? '0', 10);
  return { users: res.data, totalCount };
}

export async function disableUser(id: string): Promise<void> {
  await apiClient.post(`/Admin/users/${id}/disable`);
}

export async function enableUser(id: string): Promise<void> {
  await apiClient.post(`/Admin/users/${id}/enable`);
}
