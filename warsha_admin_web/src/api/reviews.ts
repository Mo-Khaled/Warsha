import { apiClient } from './client';

export interface AdminReview {
  id:           string;
  bookingId:    string;
  customerId:   string;
  customerName: string;
  workshopId:   string;
  workshopName: string;
  rating:       number;
  comment:      string | null;
  reply:        { id: string; content: string; createdAt: string } | null;
  createdAt:    string;
}

export interface AdminReviewsPage {
  reviews:    AdminReview[];
  totalCount: number;
}

export async function getAdminReviews(
  page = 1,
  pageSize = 20,
  workshopId?: string,
  minRating?: number,
  maxRating?: number,
): Promise<AdminReviewsPage> {
  const res = await apiClient.get<AdminReview[]>('/Admin/reviews', {
    params: { page, pageSize, workshopId, minRating, maxRating },
  });
  const totalCount = parseInt(res.headers['x-total-count'] ?? '0', 10);
  return { reviews: res.data, totalCount };
}

export async function deleteAdminReview(id: string): Promise<void> {
  await apiClient.delete(`/Admin/reviews/${id}`);
}
