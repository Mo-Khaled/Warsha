import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { getAdminUsers, disableUser, enableUser } from '@/api/users';

export function useAdminUsers(page: number, pageSize = 10) {
  return useQuery({
    queryKey: ['admin-users', { page, pageSize }],
    queryFn: () => getAdminUsers(page, pageSize),
  });
}

export function useDisableUser() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: disableUser,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-users'] }),
  });
}

export function useEnableUser() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: enableUser,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-users'] }),
  });
}
