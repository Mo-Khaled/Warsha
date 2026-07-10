import { useQuery } from '@tanstack/react-query';
import { getAudienceCounts } from '@/api/broadcast';

export function useAudienceCounts() {
  return useQuery({
    queryKey: ['broadcast-audience-counts'],
    queryFn: getAudienceCounts,
  });
}
