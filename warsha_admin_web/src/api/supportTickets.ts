import { apiClient } from './client';

export interface SupportTicket {
  id:            string;
  userId:        string;
  userName:      string;
  userEmail:     string;
  category:      string;
  subject:       string;
  message:       string;
  status:        string;
  adminResponse: string | null;
  resolvedAt:    string | null;
  createdAt:     string;
}

export interface SupportTicketsPage {
  tickets:    SupportTicket[];
  totalCount: number;
}

export async function getSupportTickets(
  page = 1, pageSize = 20, status?: string,
): Promise<SupportTicketsPage> {
  const res = await apiClient.get<SupportTicket[]>('/Admin/support-tickets', {
    params: { page, pageSize, status: status || undefined },
  });
  const totalCount = parseInt(res.headers['x-total-count'] ?? '0', 10);
  return { tickets: res.data, totalCount };
}

export async function resolveSupportTicket(
  id: string, status: string, adminResponse?: string,
): Promise<SupportTicket> {
  const res = await apiClient.put<SupportTicket>(`/Admin/support-tickets/${id}`, { status, adminResponse });
  return res.data;
}
