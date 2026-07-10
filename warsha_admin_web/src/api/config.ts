import { apiClient } from './client';

export interface PlatformConfig {
  isPlatformActive:    boolean;
  maintenanceMessage:  string | null;
}

export async function getPlatformConfig(): Promise<PlatformConfig> {
  const res = await apiClient.get<PlatformConfig>('/Config');
  return res.data;
}

export async function updatePlatformConfig(config: PlatformConfig): Promise<PlatformConfig> {
  const res = await apiClient.put<PlatformConfig>('/Admin/config', config);
  return res.data;
}
