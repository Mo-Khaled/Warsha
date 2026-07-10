import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import {
  getAnnouncements, createAnnouncement, updateAnnouncement, deleteAnnouncement,
} from '@/api/announcements';
import type { AnnouncementRequest } from '@/api/announcements';

export function useAnnouncements() {
  return useQuery({ queryKey: ['admin-announcements'], queryFn: getAnnouncements });
}

export function useCreateAnnouncement() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: createAnnouncement,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-announcements'] }),
  });
}

export function useUpdateAnnouncement() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, req }: { id: string; req: AnnouncementRequest }) => updateAnnouncement(id, req),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-announcements'] }),
  });
}

export function useDeleteAnnouncement() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: deleteAnnouncement,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-announcements'] }),
  });
}
