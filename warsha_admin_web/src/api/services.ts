import { apiClient } from './client';

export interface ServiceCategory {
  id:   string;
  name: string;
}

export interface AdminService {
  id:          string;
  categoryId:  string;
  name:        string;
  description: string | null;
}

export async function getServiceCategories(): Promise<ServiceCategory[]> {
  const res = await apiClient.get<ServiceCategory[]>('/Lookup/service-categories');
  return res.data;
}

export async function createServiceCategory(name: string): Promise<ServiceCategory> {
  const res = await apiClient.post<ServiceCategory>('/Admin/service-categories', { name });
  return res.data;
}

export async function updateServiceCategory(id: string, name: string): Promise<void> {
  await apiClient.put(`/Admin/service-categories/${id}`, { name });
}

export async function deleteServiceCategory(id: string): Promise<void> {
  await apiClient.delete(`/Admin/service-categories/${id}`);
}

export async function getServices(): Promise<AdminService[]> {
  // GET /Lookup/services returns services grouped; we flatten to a list
  const res = await apiClient.get<AdminService[]>('/Lookup/services');
  return res.data;
}

export async function createService(req: { categoryId: string; name: string; description?: string }): Promise<AdminService> {
  const res = await apiClient.post<AdminService>('/Admin/services', req);
  return res.data;
}

export async function updateService(id: string, req: { categoryId: string; name: string; description?: string }): Promise<void> {
  await apiClient.put(`/Admin/services/${id}`, req);
}

export async function deleteService(id: string): Promise<void> {
  await apiClient.delete(`/Admin/services/${id}`);
}
