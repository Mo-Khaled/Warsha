import { apiClient } from './client';

export interface WorkshopPhoneNumber {
  number: string;
  type:   string;
}

export interface WorkshopBranch {
  id:          string;
  name:        string;
  city:        string | null;
  street:      string | null;
  postalCode:  string | null;
  landmark:    string | null;
  mapsUrl:     string | null;
  latitude:    number | null;
  longitude:   number | null;
  phoneNumber: string | null;
  isActive:    boolean;
}

export interface AdminWorkshop {
  id:             string;
  ownerId:        string;
  ownerName:      string;
  name:           string;
  description:    string | null;
  city:           string | null;
  street:         string | null;
  postalCode:     string | null;
  landmark:       string | null;
  mapsUrl:        string | null;
  phoneNumbers:   WorkshopPhoneNumber[];
  branches:       WorkshopBranch[];
  latitude:       number | null;
  longitude:      number | null;
  ratingAverage:  number;
  reviewCount:    number;
  approvalStatus: string;
  latestApprovalNotes: string | null;
  isActive:       boolean;
  isOpen:         boolean;
  services:       string[];
  brands:         string[];
  servesAllBrands: boolean;
  photos:         string[];
  createdAt:      string;
  isAdminFeatured: boolean;
}

export interface AdminWorkshopsPage {
  workshops:  AdminWorkshop[];
  totalCount: number;
}

export interface WorkingHour {
  dayOfWeek:  number;
  openTime:   string | null;
  closeTime:  string | null;
  isClosed:   boolean;
}

// Alias kept for dashboard hook
export type PendingWorkshop = Pick<AdminWorkshop,
  'id' | 'name' | 'ownerName' | 'city' | 'street' | 'description' | 'phoneNumbers' | 'approvalStatus' | 'createdAt'
>;

export async function getAdminWorkshops(page = 1, pageSize = 20): Promise<AdminWorkshopsPage> {
  const res = await apiClient.get<AdminWorkshop[]>('/Admin/workshops', { params: { page, pageSize } });
  const totalCount = parseInt(res.headers['x-total-count'] ?? '0', 10);
  return { workshops: res.data, totalCount };
}

export async function getPendingWorkshops(): Promise<PendingWorkshop[]> {
  const res = await apiClient.get<PendingWorkshop[]>('/Admin/workshops/pending');
  return res.data;
}

export async function getWorkshop(id: string): Promise<AdminWorkshop> {
  const res = await apiClient.get<AdminWorkshop>(`/Admin/workshops/${id}`);
  return res.data;
}

export async function getWorkshopWorkingHours(id: string): Promise<WorkingHour[]> {
  const res = await apiClient.get<WorkingHour[]>(`/Workshop/${id}/working-hours`);
  return res.data;
}

export async function approveWorkshop(id: string): Promise<void> {
  await apiClient.post(`/Admin/workshops/${id}/approve`);
}

export async function rejectWorkshop(id: string, notes?: string): Promise<void> {
  await apiClient.post(`/Admin/workshops/${id}/reject`, { notes });
}

export async function requestWorkshopChanges(id: string, notes: string): Promise<void> {
  await apiClient.post(`/Admin/workshops/${id}/request-changes`, { notes });
}

export async function suspendWorkshop(id: string): Promise<void> {
  await apiClient.post(`/Admin/workshops/${id}/suspend`);
}

export async function restoreWorkshop(id: string): Promise<void> {
  await apiClient.post(`/Admin/workshops/${id}/restore`);
}

export async function toggleFeaturedWorkshop(id: string): Promise<{ isAdminFeatured: boolean }> {
  const res = await apiClient.post<{ isAdminFeatured: boolean }>(`/Admin/workshops/${id}/toggle-featured`);
  return res.data;
}
