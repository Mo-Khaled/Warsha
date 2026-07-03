import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import { getAdminReviews, deleteAdminReview } from '@/api/reviews';

export function useAdminReviews(
  page: number,
  workshopId?: string,
  minRating?: number,
  maxRating?: number,
  pageSize = 20,
) {
  return useQuery({
    queryKey: ['admin-reviews', { page, pageSize, workshopId, minRating, maxRating }],
    queryFn: () => getAdminReviews(page, pageSize, workshopId, minRating, maxRating),
  });
}

export function useDeleteReview() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: deleteAdminReview,
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-reviews'] }),
  });
}
