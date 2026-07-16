import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
import {
  getAdminBrands, createBrand, updateBrand, deleteBrand, uploadBrandLogo,
  getAdminModels, createModel, updateModel, deleteModel, getModelsCount, uploadModelPhoto,
  getAdminColors, createColor, updateColor, deleteColor,
  getAdminTransmissionTypes, createTransmissionType, updateTransmissionType, deleteTransmissionType,
  getAdminReminderTypes, createReminderType, updateReminderType, deleteReminderType,
  getAdminVehiclePhotos, uploadAdminVehiclePhoto, deleteAdminVehiclePhoto,
} from '@/api/lookups';

function invalidateLookups(qc: ReturnType<typeof useQueryClient>) {
  void qc.invalidateQueries({ queryKey: ['admin-brands'] });
  void qc.invalidateQueries({ queryKey: ['admin-colors'] });
  void qc.invalidateQueries({ queryKey: ['admin-transmission-types'] });
  void qc.invalidateQueries({ queryKey: ['admin-reminder-types'] });
}

// Brands
export function useAdminBrands() {
  return useQuery({ queryKey: ['admin-brands'], queryFn: getAdminBrands });
}
export function useAdminModels(brandId: string) {
  return useQuery({ queryKey: ['admin-models', brandId], queryFn: () => getAdminModels(brandId), enabled: !!brandId });
}
export function useModelsCount() {
  return useQuery({ queryKey: ['admin-models-count'], queryFn: getModelsCount });
}
export function useCreateBrand() {
  const qc = useQueryClient();
  return useMutation({ mutationFn: createBrand, onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-brands'] }) });
}
export function useUpdateBrand() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, name }: { id: string; name: string }) => updateBrand(id, name),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-brands'] }),
  });
}
export function useDeleteBrand() {
  const qc = useQueryClient();
  return useMutation({ mutationFn: deleteBrand, onSuccess: () => invalidateLookups(qc) });
}
export function useUploadBrandLogo() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, file }: { id: string; file: File }) => uploadBrandLogo(id, file),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-brands'] }),
  });
}
export function useCreateModel() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ brandId, name }: { brandId: string; name: string }) => createModel(brandId, name),
    onSuccess: (_data, { brandId }) => {
      void qc.invalidateQueries({ queryKey: ['admin-models', brandId] });
      void qc.invalidateQueries({ queryKey: ['admin-models-count'] });
    },
  });
}
export function useUpdateModel() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, name }: { id: string; name: string; brandId: string }) => updateModel(id, name),
    onSuccess: (_data, { brandId }) => void qc.invalidateQueries({ queryKey: ['admin-models', brandId] }),
  });
}
export function useDeleteModel() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id }: { id: string; brandId: string }) => deleteModel(id),
    onSuccess: (_data, { brandId }) => {
      void qc.invalidateQueries({ queryKey: ['admin-models', brandId] });
      void qc.invalidateQueries({ queryKey: ['admin-models-count'] });
    },
  });
}
export function useUploadModelPhoto() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, file }: { id: string; file: File; brandId: string }) => uploadModelPhoto(id, file),
    onSuccess: (_data, { brandId }) => void qc.invalidateQueries({ queryKey: ['admin-models', brandId] }),
  });
}

export function useAdminVehiclePhotos(page: number, pageSize: number, search?: string, hasPhoto?: boolean) {
  return useQuery({
    queryKey: ['admin-vehicle-photos', page, pageSize, search, hasPhoto],
    queryFn: () => getAdminVehiclePhotos(page, pageSize, search, hasPhoto),
  });
}
export function useUploadAdminVehiclePhoto() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, file }: { id: string; file: File }) => uploadAdminVehiclePhoto(id, file),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-vehicle-photos'] }),
  });
}
export function useDeleteAdminVehiclePhoto() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: (id: string) => deleteAdminVehiclePhoto(id),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-vehicle-photos'] }),
  });
}

// Colors
export function useAdminColors() {
  return useQuery({ queryKey: ['admin-colors'], queryFn: getAdminColors });
}
export function useCreateColor() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ name, hexValue }: { name: string; hexValue?: string }) => createColor(name, hexValue),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-colors'] }),
  });
}
export function useUpdateColor() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, name, hexValue }: { id: string; name: string; hexValue?: string }) =>
      updateColor(id, name, hexValue),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-colors'] }),
  });
}
export function useDeleteColor() {
  const qc = useQueryClient();
  return useMutation({ mutationFn: deleteColor, onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-colors'] }) });
}

// Transmission Types
export function useAdminTransmissionTypes() {
  return useQuery({ queryKey: ['admin-transmission-types'], queryFn: getAdminTransmissionTypes });
}
export function useCreateTransmissionType() {
  const qc = useQueryClient();
  return useMutation({ mutationFn: createTransmissionType, onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-transmission-types'] }) });
}
export function useUpdateTransmissionType() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, name }: { id: string; name: string }) => updateTransmissionType(id, name),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-transmission-types'] }),
  });
}
export function useDeleteTransmissionType() {
  const qc = useQueryClient();
  return useMutation({ mutationFn: deleteTransmissionType, onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-transmission-types'] }) });
}

// Reminder Types
export function useAdminReminderTypes() {
  return useQuery({ queryKey: ['admin-reminder-types'], queryFn: getAdminReminderTypes });
}
export function useCreateReminderType() {
  const qc = useQueryClient();
  return useMutation({ mutationFn: createReminderType, onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-reminder-types'] }) });
}
export function useUpdateReminderType() {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, name }: { id: string; name: string }) => updateReminderType(id, name),
    onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-reminder-types'] }),
  });
}
export function useDeleteReminderType() {
  const qc = useQueryClient();
  return useMutation({ mutationFn: deleteReminderType, onSuccess: () => void qc.invalidateQueries({ queryKey: ['admin-reminder-types'] }) });
}
