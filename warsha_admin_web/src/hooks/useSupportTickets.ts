import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { getSupportTickets, resolveSupportTicket } from '@/api/supportTickets';

export function useSupportTickets(page: number, status: string, pageSize = 20) {
  return useQuery({
    queryKey: ['admin-support-tickets', { page, status, pageSize }],
    queryFn: () => getSupportTickets(page, pageSize, status || undefined),
  });
}

export function useResolveSupportTicket() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, status, adminResponse }: { id: string; status: string; adminResponse?: string }) =>
      resolveSupportTicket(id, status, adminResponse),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-support-tickets'] }),
  });
}
