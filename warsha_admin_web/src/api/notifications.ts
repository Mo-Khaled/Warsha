import { apiClient } from './client';

export interface AdminNotification {
  id:        string;
  type:      string;
  title:     string;
  message:   string;
  isRead:    boolean;
  createdAt: string;
}

export async function getNotifications(): Promise<AdminNotification[]> {
  const res = await apiClient.get<AdminNotification[]>('/Notification');
  return res.data;
}

export async function markNotificationAsRead(id: string): Promise<void> {
  await apiClient.post(`/Notification/${id}/read`);
}

export async function markAllNotificationsAsRead(): Promise<void> {
  await apiClient.post('/Notification/read-all');
}
