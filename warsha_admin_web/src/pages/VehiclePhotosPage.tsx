import { useRef, useState } from 'react';
import type { ChangeEvent } from 'react';
import { Camera, ImageOff, Search } from 'lucide-react';
import { AdminTopbar } from '@/components/layout/AdminTopbar';
import { AdminCard } from '@/components/ui/AdminCard';
import { ConfirmModal } from '@/components/ui/ConfirmModal';
import { EmptyState } from '@/components/ui/EmptyState';
import { FilterRow } from '@/components/ui/FilterRow';
import { FilterSelect } from '@/components/ui/FilterSelect';
import { SearchInput } from '@/components/ui/SearchInput';
import { Skeleton } from '@/components/ui/Skeleton';
import { TablePagination } from '@/components/ui/TablePagination';
import { ToastStack } from '@/components/ui/ToastStack';
import { C, TH } from '@/components/ui/tokens';
import { useDeleteAdminVehiclePhoto, useAdminVehiclePhotos, useUploadAdminVehiclePhoto } from '@/hooks/useLookups';
import { useToast } from '@/hooks/useToast';
import type { AdminVehiclePhotoItem } from '@/api/lookups';
import { formatDate } from '@/lib/utils';

const pageSize = 15;

export function VehiclePhotosPage() {
  const [page, setPage] = useState(1);
  const [search, setSearch] = useState('');
  const [photoFilter, setPhotoFilter] = useState('all');
  const [selectedVehicle, setSelectedVehicle] = useState<AdminVehiclePhotoItem | null>(null);
  const [removeVehicle, setRemoveVehicle] = useState<AdminVehiclePhotoItem | null>(null);
  const inputRef = useRef<HTMLInputElement>(null);
  const { data, isLoading, isError, refetch } = useAdminVehiclePhotos(
    page,
    pageSize,
    search,
    photoFilter === 'all' ? undefined : photoFilter === 'with-photo',
  );
  const upload = useUploadAdminVehiclePhoto();
  const remove = useDeleteAdminVehiclePhoto();
  const [toasts, toast, dismiss] = useToast();
  const vehicles = data?.vehicles ?? [];
  const totalPages = Math.max(1, Math.ceil((data?.totalCount ?? 0) / pageSize));

  function updateSearch(value: string) { setSearch(value); setPage(1); }
  function updateFilter(value: string) { setPhotoFilter(value); setPage(1); }
  function selectFile(vehicle: AdminVehiclePhotoItem) {
    setSelectedVehicle(vehicle);
    inputRef.current?.click();
  }
  async function uploadSelectedPhoto(event: ChangeEvent<HTMLInputElement>) {
    const file = event.target.files?.[0];
    if (!file || !selectedVehicle) return;
    try {
      await upload.mutateAsync({ id: selectedVehicle.id, file });
      toast('success', `Photo updated for ${selectedVehicle.brandName} ${selectedVehicle.modelName}.`);
    } catch {
      toast('error', 'Failed to upload vehicle photo. Use a JPG, PNG, or WebP under 5 MB.');
    } finally {
      event.target.value = '';
      setSelectedVehicle(null);
    }
  }
  async function confirmRemove() {
    if (!removeVehicle) return;
    try {
      await remove.mutateAsync(removeVehicle.id);
      toast('success', 'Vehicle photo removed.');
    } catch {
      toast('error', 'Failed to remove vehicle photo.');
    } finally {
      setRemoveVehicle(null);
    }
  }

  return <div className="flex h-full flex-col">
    <AdminTopbar title="Vehicle Photos" breadcrumb="Lookups  ›  Vehicle Photos" />
    <div className="flex-1 overflow-y-auto p-8">
      <p style={{ color: C.textSecond, fontSize: 14 }}>Manage photos uploaded by customers for their individual vehicles.</p>
      <FilterRow>
        <SearchInput value={search} onChange={updateSearch} placeholder="Search owner, vehicle, or plate…" width={320} />
        <FilterSelect value={photoFilter} onChange={updateFilter} placeholder="Photo status" options={[{ value: 'all', label: 'All vehicles' }, { value: 'with-photo', label: 'With photo' }, { value: 'without-photo', label: 'Without photo' }]} />
      </FilterRow>
      <input ref={inputRef} type="file" accept="image/jpeg,image/png,image/webp" className="hidden" onChange={(event) => void uploadSelectedPhoto(event)} />
      <AdminCard className="mt-5 overflow-hidden">
        {isLoading ? <div className="space-y-3 p-5">{Array.from({ length: 5 }, (_, i) => <Skeleton key={i} w="100%" h={54} />)}</div>
          : isError ? <EmptyState icon={<ImageOff size={28} color={C.error} />} heading="Vehicle photos are unavailable" body="Try loading the page again." action={<button onClick={() => void refetch()} style={{ color: C.accent, fontWeight: 600 }}>Retry</button>} />
          : vehicles.length === 0 ? <EmptyState icon={<Search size={28} color={C.textMuted} />} heading="No vehicles found" body="Try changing the search or photo filter." />
          : <table className="w-full text-left"><thead><tr style={{ backgroundColor: C.borderLight }}><th className="px-5 py-3" style={TH}>Photo</th><th className="px-3 py-3" style={TH}>Vehicle</th><th className="px-3 py-3" style={TH}>Owner</th><th className="px-3 py-3" style={TH}>Added</th><th className="px-5 py-3 text-right" style={TH}>Actions</th></tr></thead>
            <tbody>{vehicles.map((vehicle) => <tr key={vehicle.id} className="border-t" style={{ borderColor: C.border }}>
              <td className="px-5 py-3">{vehicle.imageUrl ? <img src={vehicle.imageUrl} alt="Vehicle" className="h-12 w-16 rounded-md object-cover" /> : <div className="flex h-12 w-16 items-center justify-center rounded-md" style={{ backgroundColor: C.borderLight }}><ImageOff size={18} color={C.textMuted} /></div>}</td>
              <td className="px-3 py-3"><div style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{vehicle.brandName} {vehicle.modelName}</div><div style={{ color: C.textMuted, fontSize: 12 }}>{vehicle.year}{vehicle.plateNumber ? ` · ${vehicle.plateNumber}` : ''}</div></td>
              <td className="px-3 py-3"><div style={{ color: C.text, fontSize: 13 }}>{vehicle.ownerName}</div><div style={{ color: C.textMuted, fontSize: 12 }}>{vehicle.ownerEmail}</div></td>
              <td className="px-3 py-3" style={{ color: C.textSecond, fontSize: 13 }}>{formatDate(vehicle.createdAt)}</td>
              <td className="px-5 py-3"><div className="flex justify-end gap-2"><button onClick={() => selectFile(vehicle)} className="flex items-center gap-1 rounded-md px-2.5 py-1.5 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 12, fontWeight: 600 }}><Camera size={14} />{vehicle.imageUrl ? 'Replace' : 'Add photo'}</button>{vehicle.imageUrl && <button onClick={() => setRemoveVehicle(vehicle)} className="rounded-md px-2.5 py-1.5 hover:bg-red-50" style={{ color: C.error, fontSize: 12, fontWeight: 600 }}>Remove</button>}</div></td>
            </tr>)}</tbody></table>}
      </AdminCard>
      <TablePagination page={page} totalPages={totalPages} totalItems={data?.totalCount ?? 0} pageSize={pageSize} onPage={setPage} />
    </div>
    {removeVehicle && <ConfirmModal
      icon={<ImageOff size={24} color={C.error} />}
      iconBg={C.errorBg}
      heading="Remove vehicle photo?"
      body={`This will permanently remove the photo for ${removeVehicle.brandName} ${removeVehicle.modelName}.`}
      confirmLabel="Remove Photo"
      confirmColor={C.error}
      destructive
      onClose={() => setRemoveVehicle(null)}
      onConfirm={() => void confirmRemove()}
    />}
    <ToastStack toasts={toasts} dismiss={dismiss} />
  </div>;
}
