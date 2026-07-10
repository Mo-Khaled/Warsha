import { apiClient } from './client';

export type Audience = 'all' | 'customers' | 'owners';

export interface BroadcastRequest {
  type:      string;
  title:     string;
  message:   string;
  audience:  Audience;
}

export interface BroadcastResult {
  recipientCount: number;
}

export interface AudienceCounts {
  all:       number;
  customers: number;
  owners:    number;
}

export async function sendBroadcast(req: BroadcastRequest): Promise<BroadcastResult> {
  const res = await apiClient.post<BroadcastResult>('/Admin/notifications/broadcast', req);
  return res.data;
}

export async function getAudienceCounts(): Promise<AudienceCounts> {
  const res = await apiClient.get<AudienceCounts>('/Admin/notifications/audience-counts');
  return res.data;
}
