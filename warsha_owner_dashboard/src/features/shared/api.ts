import { apiClient } from '@/api/client';
import type { Booking, Brand, Dashboard, Notification, Review, WorkingHours, Workshop } from './types';

export interface UpdateWorkshopPayload extends Pick<Workshop, 'name' | 'description' | 'city' | 'street' | 'mapsUrl'> {
  brandIds: string[];
  servesAllBrands: boolean;
}

export const ownerApi = {
  dashboard: () => apiClient.get<Dashboard>('/Dashboard/workshop').then(({ data }) => data),
  workshop: () => apiClient.get<Workshop>('/Workshop/my').then(({ data }) => data),
  bookings: () => apiClient.get<Booking[]>('/Booking/workshop/requests').then(({ data }) => data),
  confirmBooking: (id: string) => apiClient.post(`/Booking/${id}/confirm`),
  rejectBooking: (id: string) => apiClient.post(`/Booking/${id}/reject`),
  reviews: (workshopId: string) => apiClient.get<Review[]>(`/Review/workshop/${workshopId}`).then(({ data }) => data),
  replyToReview: (id: string, content: string) => apiClient.post(`/Review/${id}/reply`, { content }),
  notifications: () => apiClient.get<Notification[]>('/Notification').then(({ data }) => data),
  markRead: (id: string) => apiClient.post(`/Notification/${id}/read`),
  markAllRead: () => apiClient.post('/Notification/read-all'),
  toggleOpen: (id: string) => apiClient.post(`/Workshop/${id}/toggle-open`),
  updateWorkshop: (id: string, payload: UpdateWorkshopPayload) => apiClient.put(`/Workshop/${id}`, payload),
  setWorkingHours: (id: string, hours: WorkingHours[]) => apiClient.put(`/Workshop/${id}/working-hours`, hours),
  exportBookings: () => apiClient.get('/Export/bookings', { responseType: 'blob' }),
  getBrands: () => apiClient.get<Brand[]>('/Lookup/brands').then(({ data }) => data),
};
