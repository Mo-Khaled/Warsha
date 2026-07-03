import { apiClient } from './client';

export interface BroadcastRequest {
  type:    string;
  title:   string;
  message: string;
}

export async function sendBroadcast(req: BroadcastRequest): Promise<void> {
  await apiClient.post('/Admin/notifications/broadcast', req);
}
