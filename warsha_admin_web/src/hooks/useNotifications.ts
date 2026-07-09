import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { getNotifications, markNotificationAsRead, markAllNotificationsAsRead } from '@/api/notifications';

const POLL_INTERVAL_MS = 20000;

export function useNotifications() {
  return useQuery({
    queryKey: ['admin-notifications'],
    queryFn: getNotifications,
    refetchInterval: POLL_INTERVAL_MS,
  });
}

export function useMarkNotificationRead() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: markNotificationAsRead,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-notifications'] }),
  });
}

export function useMarkAllNotificationsRead() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: markAllNotificationsAsRead,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-notifications'] }),
  });
}
