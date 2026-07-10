import { apiClient } from './client';

export interface Announcement {
  id:           string;
  type:         string;
  title:        string;
  body:         string;
  workshopName: string | null;
  validUntil:   string | null;
  isActive:     boolean;
  displayOrder: number;
  createdAt:    string;
}

export interface AnnouncementRequest {
  type:         string;
  title:        string;
  body:         string;
  workshopName?: string;
  validUntil?:  string;
  isActive:     boolean;
  displayOrder: number;
}

export async function getAnnouncements(): Promise<Announcement[]> {
  const res = await apiClient.get<Announcement[]>('/Admin/announcements');
  return res.data;
}

export async function createAnnouncement(req: AnnouncementRequest): Promise<Announcement> {
  const res = await apiClient.post<Announcement>('/Admin/announcements', req);
  return res.data;
}

export async function updateAnnouncement(id: string, req: AnnouncementRequest): Promise<Announcement> {
  const res = await apiClient.put<Announcement>(`/Admin/announcements/${id}`, req);
  return res.data;
}

export async function deleteAnnouncement(id: string): Promise<void> {
  await apiClient.delete(`/Admin/announcements/${id}`);
}
