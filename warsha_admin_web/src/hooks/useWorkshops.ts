import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import {
  getAdminWorkshops, getWorkshop, getWorkshopWorkingHours,
  approveWorkshop, rejectWorkshop, requestWorkshopChanges, suspendWorkshop, restoreWorkshop, toggleFeaturedWorkshop,
} from '@/api/workshops';

export function useAdminWorkshops(page: number, pageSize = 10) {
  return useQuery({
    queryKey: ['admin-workshops', { page, pageSize }],
    queryFn: () => getAdminWorkshops(page, pageSize),
  });
}

export function useWorkshop(id: string) {
  return useQuery({
    queryKey: ['admin-workshop', id],
    queryFn: () => getWorkshop(id),
    enabled: !!id,
  });
}

export function useWorkshopWorkingHours(id: string) {
  return useQuery({
    queryKey: ['workshop-hours', id],
    queryFn: () => getWorkshopWorkingHours(id),
    enabled: !!id,
  });
}

function useWorkshopMutation(fn: (id: string) => Promise<void>) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: fn,
    onSuccess: (_data, id) => {
      void qc.invalidateQueries({ queryKey: ['admin-workshops'] });
      void qc.invalidateQueries({ queryKey: ['admin-workshop', id] });
      void qc.invalidateQueries({ queryKey: ['admin-pending-workshops'] });
    },
  });
}

export function useApproveWorkshop() {
  return useWorkshopMutation(approveWorkshop);
}

export function useRejectWorkshop() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, notes }: { id: string; notes?: string }) => rejectWorkshop(id, notes),
    onSuccess: (_data, { id }) => {
      void qc.invalidateQueries({ queryKey: ['admin-workshops'] });
      void qc.invalidateQueries({ queryKey: ['admin-workshop', id] });
      void qc.invalidateQueries({ queryKey: ['admin-pending-workshops'] });
    },
  });
}

export function useRequestWorkshopChanges() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, notes }: { id: string; notes: string }) => requestWorkshopChanges(id, notes),
    onSuccess: (_data, { id }) => {
      void qc.invalidateQueries({ queryKey: ['admin-workshops'] });
      void qc.invalidateQueries({ queryKey: ['admin-workshop', id] });
      void qc.invalidateQueries({ queryKey: ['admin-pending-workshops'] });
    },
  });
}

export function useSuspendWorkshop() {
  return useWorkshopMutation(suspendWorkshop);
}

export function useRestoreWorkshop() {
  return useWorkshopMutation(restoreWorkshop);
}

export function useToggleFeaturedWorkshop() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: toggleFeaturedWorkshop,
    onSuccess: (_data, id) => {
      void qc.invalidateQueries({ queryKey: ['admin-workshops'] });
      void qc.invalidateQueries({ queryKey: ['admin-workshop', id] });
    },
  });
}
