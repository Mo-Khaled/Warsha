import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import {
  getServiceCategories, getServices,
  createService, updateService, deleteService,
} from '@/api/services';

export function useServiceCategories() {
  return useQuery({ queryKey: ['service-categories'], queryFn: getServiceCategories });
}

export function useServices() {
  return useQuery({ queryKey: ['admin-services'], queryFn: getServices });
}

export function useCreateService() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: createService,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-services'] }),
  });
}

export function useUpdateService() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, ...req }: { id: string; categoryId: string; name: string; description?: string }) =>
      updateService(id, req),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-services'] }),
  });
}

export function useDeleteService() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: deleteService,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-services'] }),
  });
}
