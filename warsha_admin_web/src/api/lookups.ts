import { apiClient } from './client';

export interface LookupItem { id: string; name: string; hexValue?: string | null; }
export interface BrandItem  { id: string; name: string; logoUrl: string | null; }
export type ColorItem = LookupItem;
export interface ModelItem  { id: string; brandId: string; name: string; imageUrl: string | null; }
export interface AdminVehiclePhotoItem {
  id: string;
  ownerId: string;
  ownerName: string;
  ownerEmail: string;
  brandName: string;
  modelName: string;
  year: number;
  plateNumber: string | null;
  imageUrl: string | null;
  createdAt: string;
}
export interface AdminVehiclePhotosPage { vehicles: AdminVehiclePhotoItem[]; totalCount: number; }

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

export async function uploadBrandLogo(id: string, file: File): Promise<BrandItem> {
  const formData = new FormData();
  formData.append('file', file);
  // See uploadModelPhoto below for why Content-Type must be cleared here.
  const res = await apiClient.post<BrandItem>(`/Admin/brands/${id}/logo`, formData, {
    headers: { 'Content-Type': undefined },
  });
  return res.data;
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
  // apiClient has a default "Content-Type: application/json" header baked in
  // (see client.ts), which axios does NOT auto-strip for FormData bodies —
  // it only auto-detects and sets the multipart boundary header when no
  // Content-Type is already present. Overriding it to undefined here removes
  // the JSON default for this request so the browser can set the correct
  // "multipart/form-data; boundary=..." header itself; without this the
  // server rejects the request with 415 Unsupported Media Type.
  const res = await apiClient.post<ModelItem>(`/Admin/models/${id}/photo`, formData, {
    headers: { 'Content-Type': undefined },
  });
  return res.data;
}

export async function getAdminVehiclePhotos(
  page = 1,
  pageSize = 20,
  search?: string,
  hasPhoto?: boolean,
): Promise<AdminVehiclePhotosPage> {
  const res = await apiClient.get<AdminVehiclePhotoItem[]>('/Admin/vehicles', {
    params: { page, pageSize, search: search || undefined, hasPhoto },
  });
  return {
    vehicles: res.data,
    totalCount: Number.parseInt(res.headers['x-total-count'] ?? '0', 10),
  };
}

export async function uploadAdminVehiclePhoto(id: string, file: File): Promise<void> {
  const formData = new FormData();
  formData.append('file', file);
  await apiClient.post(`/Admin/vehicles/${id}/photo`, formData, {
    headers: { 'Content-Type': undefined },
  });
}

export async function deleteAdminVehiclePhoto(id: string): Promise<void> {
  await apiClient.delete(`/Admin/vehicles/${id}/photo`);
}

// ── Colors ────────────────────────────────────────────────────────────────────

export async function getAdminColors(): Promise<ColorItem[]> {
  const res = await apiClient.get<ColorItem[]>('/Lookup/colors');
  return res.data;
}

export async function createColor(name: string, hexValue?: string): Promise<ColorItem> {
  const res = await apiClient.post<ColorItem>('/Admin/colors', { name, hexValue });
  return res.data;
}

export async function updateColor(id: string, name: string, hexValue?: string): Promise<void> {
  await apiClient.put(`/Admin/colors/${id}`, { name, hexValue });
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
