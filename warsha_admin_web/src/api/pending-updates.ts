import { apiClient } from './client';

export interface PendingUpdate {
  id:           string;
  workshopId:   string;
  workshopName: string;
  fieldName:    string;
  oldValue:     string | null;
  newValue:     string | null;
  createdAt:    string;
}

export async function getPendingUpdates(): Promise<PendingUpdate[]> {
  const res = await apiClient.get<PendingUpdate[]>('/Admin/workshops/pending-updates');
  return res.data;
}

export async function approvePendingUpdate(id: string): Promise<void> {
  await apiClient.post(`/Admin/workshops/pending-updates/${id}/approve`);
}

export async function rejectPendingUpdate(id: string): Promise<void> {
  await apiClient.post(`/Admin/workshops/pending-updates/${id}/reject`);
}
