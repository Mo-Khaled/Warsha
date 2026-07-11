import { apiClient } from './client';

export interface LookupItem { id: string; name: string; }
export interface BrandItem  { id: string; name: string; }
export interface ModelItem  { id: string; brandId: string; name: string; imageUrl: string | null; }

// ── Brands ────────────────────────────────────────────────────────────────────

export async function getAdminBrands(): Promise<BrandItem[]> {
  const res = await apiClient.get<BrandItem[]>('/Admin/brands');
  return res.data;
}

export async function createBrand(name: string): Promise<BrandItem> {
  const res = await apiClient.post<BrandItem>('/Admin/brands', { name });
  return res.data;
}

export async function updateBrand(id: string, name: string): Promise<void> {
  await apiClient.put(`/Admin/brands/${id}`, { name });
}

export async function deleteBrand(id: string): Promise<void> {
  await apiClient.delete(`/Admin/brands/${id}`);
}

// ── Models ────────────────────────────────────────────────────────────────────

export async function getAdminModels(brandId: string): Promise<ModelItem[]> {
  const res = await apiClient.get<ModelItem[]>(`/Admin/brands/${brandId}/models`);
  return res.data;
}

export async function createModel(brandId: string, name: string): Promise<ModelItem> {
  const res = await apiClient.post<ModelItem>(`/Admin/brands/${brandId}/models`, { name });
  return res.data;
}

export async function updateModel(id: string, name: string): Promise<void> {
  await apiClient.put(`/Admin/models/${id}`, { name });
}

export async function deleteModel(id: string): Promise<void> {
  await apiClient.delete(`/Admin/models/${id}`);
}

export async function getModelsCount(): Promise<number> {
  const res = await apiClient.get<{ count: number }>('/Admin/models/count');
  return res.data.count;
}

export async function uploadModelPhoto(id: string, file: File): Promise<ModelItem> {
  const formData = new FormData();
  formData.append('file', file);
  // Deliberately no explicit Content-Type: axios strips the instance default
  // and lets the browser set "multipart/form-data; boundary=..." itself when
  // the body is a FormData — setting it manually here would omit the
  // boundary and the server would fail to parse the request.
  const res = await apiClient.post<ModelItem>(`/Admin/models/${id}/photo`, formData);
  return res.data;
}

// ── Colors ────────────────────────────────────────────────────────────────────

export async function getAdminColors(): Promise<LookupItem[]> {
  const res = await apiClient.get<LookupItem[]>('/Lookup/colors');
  return res.data;
}

export async function createColor(name: string): Promise<LookupItem> {
  const res = await apiClient.post<LookupItem>('/Admin/colors', { name });
  return res.data;
}

export async function updateColor(id: string, name: string): Promise<void> {
  await apiClient.put(`/Admin/colors/${id}`, { name });
}

export async function deleteColor(id: string): Promise<void> {
  await apiClient.delete(`/Admin/colors/${id}`);
}

// ── Transmission Types ────────────────────────────────────────────────────────

export async function getAdminTransmissionTypes(): Promise<LookupItem[]> {
  const res = await apiClient.get<LookupItem[]>('/Lookup/transmission-types');
  return res.data;
}

export async function createTransmissionType(name: string): Promise<LookupItem> {
  const res = await apiClient.post<LookupItem>('/Admin/transmission-types', { name });
  return res.data;
}

export async function updateTransmissionType(id: string, name: string): Promise<void> {
  await apiClient.put(`/Admin/transmission-types/${id}`, { name });
}

export async function deleteTransmissionType(id: string): Promise<void> {
  await apiClient.delete(`/Admin/transmission-types/${id}`);
}

// ── Reminder Types ────────────────────────────────────────────────────────────

export async function getAdminReminderTypes(): Promise<LookupItem[]> {
  const res = await apiClient.get<LookupItem[]>('/Lookup/reminder-types');
  return res.data;
}

export async function createReminderType(name: string): Promise<LookupItem> {
  const res = await apiClient.post<LookupItem>('/Admin/reminder-types', { name });
  return res.data;
}

export async function updateReminderType(id: string, name: string): Promise<void> {
  await apiClient.put(`/Admin/reminder-types/${id}`, { name });
}

export async function deleteReminderType(id: string): Promise<void> {
  await apiClient.delete(`/Admin/reminder-types/${id}`);
}
