import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { getPendingUpdates, approvePendingUpdate, rejectPendingUpdate } from '@/api/pending-updates';

export function usePendingUpdates() {
  return useQuery({ queryKey: ['admin-pending-updates'], queryFn: getPendingUpdates });
}

export function useApprovePendingUpdate() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: approvePendingUpdate,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-pending-updates'] }),
  });
}

export function useRejectPendingUpdate() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: rejectPendingUpdate,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-pending-updates'] }),
  });
}
