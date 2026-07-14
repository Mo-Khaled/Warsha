import { Fragment, useRef, useState } from 'react';
import axios from 'axios';
import { ChevronDown, ChevronRight, Plus, Pencil, Trash2, Car, Camera } from 'lucide-react';
import { AdminTopbar } from '@/components/layout/AdminTopbar';
import { AdminCard } from '@/components/ui/AdminCard';
import { BtnPrimary } from '@/components/ui/BtnPrimary';
import { BtnSecondary } from '@/components/ui/BtnSecondary';
import { ConfirmModal } from '@/components/ui/ConfirmModal';
import { EmptyState } from '@/components/ui/EmptyState';
import { FormModal } from '@/components/ui/FormModal';
import { NameField } from '@/components/ui/NameField';
import { Skeleton } from '@/components/ui/Skeleton';
import { ToastStack } from '@/components/ui/ToastStack';
import { useToast, type ToastKind } from '@/hooks/useToast';
import {
  useAdminBrands, useCreateBrand, useUpdateBrand, useDeleteBrand, useUploadBrandLogo,
  useAdminModels, useCreateModel, useUpdateModel, useDeleteModel, useUploadModelPhoto,
} from '@/hooks/useLookups';
import type { BrandItem, ModelItem } from '@/api/lookups';
import { C, TH } from '@/components/ui/tokens';

// ─── Types ────────────────────────────────────────────────────────────────────

type ModalKind =
  | { type: 'addBrand' }
  | { type: 'editBrand';   brand: BrandItem }
  | { type: 'deleteBrand'; brand: BrandItem }
  | { type: 'addModel';    brand: BrandItem }
  | { type: 'editModel';   brand: BrandItem; model: ModelItem }
  | { type: 'deleteModel'; brand: BrandItem; model: ModelItem };

// ─── Models section (loaded per brand when expanded) ─────────────────────────

function ModelPhotoButton({
  brandId, model, toast,
}: {
  brandId: string;
  model:   ModelItem;
  toast:   (kind: ToastKind, msg: string) => void;
}) {
  const inputRef = useRef<HTMLInputElement>(null);
  const uploadPhoto = useUploadModelPhoto();

  function handleFileChange(event: React.ChangeEvent<HTMLInputElement>) {
    const file = event.target.files?.[0];
    event.target.value = '';
    if (!file) return;
    uploadPhoto.mutate(
      { id: model.id, file, brandId },
      {
        onError: (error) => {
          const detail = axios.isAxiosError(error)
            ? (error.response?.data as { message?: string } | undefined)?.message
            : undefined;
          toast('error', detail ?? `Failed to upload photo for "${model.name}".`);
        },
      },
    );
  }

  return (
    <>
      <input ref={inputRef} type="file" accept="image/jpeg,image/png,image/webp" hidden onChange={handleFileChange} />
      <button
        aria-label={`Upload photo for ${model.name}`}
        onClick={() => inputRef.current?.click()}
        disabled={uploadPhoto.isPending}
        className="flex items-center gap-1 rounded-md px-2 py-1 hover:bg-[#EFF4FF]"
        style={{ color: C.accent, fontSize: 12 }}
      >
        <Camera size={12} strokeWidth={2} /> {uploadPhoto.isPending ? 'Uploading…' : model.imageUrl ? 'Replace photo' : 'Add photo'}
      </button>
    </>
  );
}

function BrandLogoButton({
  brand, toast,
}: {
  brand: BrandItem;
  toast: (kind: ToastKind, msg: string) => void;
}) {
  const inputRef = useRef<HTMLInputElement>(null);
  const uploadLogo = useUploadBrandLogo();

  function handleFileChange(event: React.ChangeEvent<HTMLInputElement>) {
    const file = event.target.files?.[0];
    event.target.value = '';
    if (!file) return;
    uploadLogo.mutate(
      { id: brand.id, file },
      {
        onError: (error) => {
          const detail = axios.isAxiosError(error)
            ? (error.response?.data as { message?: string } | undefined)?.message
            : undefined;
          toast('error', detail ?? `Failed to upload logo for "${brand.name}".`);
        },
      },
    );
  }

  return (
    <>
      <input ref={inputRef} type="file" accept="image/jpeg,image/png,image/webp" hidden onChange={handleFileChange} />
      <button
        aria-label={`Upload logo for ${brand.name}`}
        onClick={() => inputRef.current?.click()}
        disabled={uploadLogo.isPending}
        className="flex items-center gap-1.5 rounded-md px-2.5 py-1.5 hover:bg-[#EFF4FF]"
        style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}
      >
        <Camera size={13} strokeWidth={2} /> {uploadLogo.isPending ? 'Uploading…' : brand.logoUrl ? 'Replace Logo' : 'Add Logo'}
      </button>
    </>
  );
}

function BrandModels({
  brand,
  onAddModel, onEditModel, onDeleteModel, toast,
}: {
  brand:         BrandItem;
  onAddModel:    (brand: BrandItem) => void;
  onEditModel:   (brand: BrandItem, model: ModelItem) => void;
  onDeleteModel: (brand: BrandItem, model: ModelItem) => void;
  toast:         (kind: ToastKind, msg: string) => void;
}) {
  const { data: models = [], isLoading } = useAdminModels(brand.id);

  if (isLoading) {
    return (
      <tr className="border-t" style={{ borderColor: C.borderLight, backgroundColor: '#FAFAFA' }}>
        <td colSpan={3} className="py-3 pl-16 pr-5">
          <Skeleton w={200} h={13} />
        </td>
      </tr>
    );
  }

  return (
    <>
      {models.map((model) => (
        <tr
          key={model.id}
          className="border-t"
          style={{ borderColor: C.borderLight, backgroundColor: '#FAFAFA' }}
        >
          <td className="py-2.5 pl-16 pr-5">
            <div className="flex items-center gap-2.5">
              {model.imageUrl ? (
                <img
                  src={model.imageUrl}
                  alt={model.name}
                  className="h-8 w-8 shrink-0 rounded-lg object-cover"
                  style={{ border: `1px solid ${C.border}` }}
                />
              ) : (
                <span
                  className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg"
                  style={{ backgroundColor: C.borderLight }}
                >
                  <Car size={14} color={C.textMuted} strokeWidth={2} />
                </span>
              )}
              <span style={{ color: C.text, fontSize: 13 }}>{model.name}</span>
            </div>
          </td>
          <td className="px-3 py-2.5" aria-hidden="true" />
          <td className="px-5 py-2.5 text-right">
            <div className="flex items-center justify-end gap-2">
              <ModelPhotoButton brandId={brand.id} model={model} toast={toast} />
              <button
                aria-label={`Edit model ${model.name}`}
                onClick={() => onEditModel(brand, model)}
                className="flex items-center gap-1 rounded-md px-2 py-1 hover:bg-[#EFF4FF]"
                style={{ color: C.accent, fontSize: 12 }}
              >
                <Pencil size={12} strokeWidth={2} /> Edit
              </button>
              <button
                aria-label={`Delete model ${model.name}`}
                onClick={() => onDeleteModel(brand, model)}
                className="flex items-center gap-1 rounded-md px-2 py-1 hover:bg-[#FEF2F2]"
                style={{ color: C.error, fontSize: 12 }}
              >
                <Trash2 size={12} strokeWidth={2} /> Delete
              </button>
            </div>
          </td>
        </tr>
      ))}
      <tr
        className="border-t"
        style={{ borderColor: C.borderLight, backgroundColor: '#FAFAFA' }}
      >
        <td className="py-2.5 pl-16 pr-5" colSpan={3}>
          <button
            onClick={() => onAddModel(brand)}
            className="flex items-center gap-1.5"
            style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}
          >
            <Plus size={14} strokeWidth={2.4} /> Add Model
          </button>
        </td>
      </tr>
    </>
  );
}

// ─── Component ────────────────────────────────────────────────────────────────

export function LookupBrandsPage() {
  const [expanded, setExpanded]   = useState<string | null>(null);
  const [modal, setModal]         = useState<ModalKind | null>(null);
  const [formVal, setFormVal]     = useState('');
  const [toasts, toast, dismiss]  = useToast();

  const brandsQ    = useAdminBrands();
  const createBrand = useCreateBrand();
  const updateBrand = useUpdateBrand();
  const deleteBrand = useDeleteBrand();
  const createModel = useCreateModel();
  const updateModel = useUpdateModel();
  const deleteModel = useDeleteModel();

  const brands = brandsQ.data ?? [];

  // ── Modal helpers ─────────────────────────────────────────────────────────

  function openModal(m: ModalKind) {
    const prefill =
      m.type === 'editBrand' ? m.brand.name :
      m.type === 'editModel' ? m.model.name : '';
    setFormVal(prefill);
    setModal(m);
  }
  function closeModal() { setModal(null); setFormVal(''); }

  // ── Brand CRUD ────────────────────────────────────────────────────────────

  async function handleAddBrand() {
    const name = formVal.trim();
    if (!name) return;
    try {
      await createBrand.mutateAsync(name);
      toast('success', `Brand "${name}" added.`);
      closeModal();
    } catch { toast('error', 'Failed to add brand.'); }
  }

  async function handleEditBrand() {
    if (modal?.type !== 'editBrand') return;
    const name = formVal.trim();
    if (!name) return;
    try {
      await updateBrand.mutateAsync({ id: modal.brand.id, name });
      toast('success', `Brand renamed to "${name}".`);
      closeModal();
    } catch { toast('error', 'Failed to update brand.'); }
  }

  async function handleDeleteBrand() {
    if (modal?.type !== 'deleteBrand') return;
    try {
      await deleteBrand.mutateAsync(modal.brand.id);
      if (expanded === modal.brand.id) setExpanded(null);
      toast('success', `Brand "${modal.brand.name}" deleted.`);
      closeModal();
    } catch { toast('error', 'Failed to delete brand.'); }
  }

  // ── Model CRUD ────────────────────────────────────────────────────────────

  async function handleAddModel() {
    if (modal?.type !== 'addModel') return;
    const name = formVal.trim();
    if (!name) return;
    try {
      await createModel.mutateAsync({ brandId: modal.brand.id, name });
      toast('success', `Model "${name}" added to ${modal.brand.name}.`);
      closeModal();
    } catch { toast('error', 'Failed to add model.'); }
  }

  async function handleEditModel() {
    if (modal?.type !== 'editModel') return;
    const name = formVal.trim();
    if (!name) return;
    try {
      await updateModel.mutateAsync({ id: modal.model.id, name, brandId: modal.brand.id });
      toast('success', `Model renamed to "${name}".`);
      closeModal();
    } catch { toast('error', 'Failed to update model.'); }
  }

  async function handleDeleteModel() {
    if (modal?.type !== 'deleteModel') return;
    try {
      await deleteModel.mutateAsync({ id: modal.model.id, brandId: modal.brand.id });
      toast('success', `Model "${modal.model.name}" deleted.`);
      closeModal();
    } catch { toast('error', 'Failed to delete model.'); }
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar
        title="Brands & Models"
        breadcrumb="Lookups  ›  Brands & Models"
        action={
          <BtnPrimary onClick={() => openModal({ type: 'addBrand' })}>
            <Plus size={15} strokeWidth={2.4} /> Add Brand
          </BtnPrimary>
        }
      />

      <div className="flex-1 overflow-y-auto p-8">
        <p style={{ color: C.textSecond, fontSize: 14 }}>
          {brandsQ.isLoading ? '' : `${brands.length} brand${brands.length !== 1 ? 's' : ''} total. Click a brand row to manage its models.`}
        </p>

        {/* Error state */}
        {brandsQ.isError && (
          <AdminCard className="mt-5 p-5">
            <div className="flex items-center justify-between">
              <span style={{ color: C.error, fontSize: 14 }}>Failed to load brands.</span>
              <button onClick={() => void brandsQ.refetch()} className="rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>Retry</button>
            </div>
          </AdminCard>
        )}

        {!brandsQ.isError && (
          <AdminCard className="mt-5">
            {brandsQ.isLoading ? (
              <div className="flex flex-col">
                {Array.from({ length: 5 }).map((_, i) => (
                  <div key={i} className="flex items-center justify-between border-t px-5 py-3" style={{ borderColor: C.border }}>
                    <Skeleton w={160} h={14} />
                    <Skeleton w={80} h={14} />
                  </div>
                ))}
              </div>
            ) : brands.length === 0 ? (
              <EmptyState
                icon={<Car size={28} color={C.textMuted} strokeWidth={2} />}
                heading="No brands yet"
                body="Add the first brand using the button above."
              />
            ) : (
              <table className="w-full">
                <thead>
                  <tr style={{ backgroundColor: '#F9FAFB' }}>
                    <th scope="col" className="px-5 py-3" style={{ ...TH, width: '50%' }}>Brand</th>
                    <th scope="col" className="px-3 py-3" style={{ ...TH, width: '20%' }}>Models</th>
                    <th scope="col" className="px-5 py-3" style={{ ...TH, width: '30%', textAlign: 'right' as const }}>Actions</th>
                  </tr>
                </thead>

                <tbody>
                  {brands.map((brand) => {
                    const isExpanded = expanded === brand.id;
                    return (
                      <Fragment key={brand.id}>
                        {/* Brand row */}
                        <tr
                          className="border-t"
                          style={{ borderColor: C.border, backgroundColor: isExpanded ? '#F9FAFB' : undefined }}
                        >
                          <td className="px-5 py-3">
                            <button
                              className="flex items-center gap-2.5"
                              aria-expanded={isExpanded}
                              onClick={() => setExpanded(isExpanded ? null : brand.id)}
                            >
                              {brand.logoUrl ? (
                                <img
                                  src={brand.logoUrl}
                                  alt={brand.name}
                                  className="h-8 w-8 shrink-0 rounded-lg object-cover"
                                  style={{ border: `1px solid ${C.border}` }}
                                />
                              ) : (
                                <span
                                  className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg"
                                  style={{ backgroundColor: C.accentBg }}
                                >
                                  <Car size={16} color={C.accent} strokeWidth={2} />
                                </span>
                              )}
                              <span style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{brand.name}</span>
                              {isExpanded
                                ? <ChevronDown size={15} color={C.textMuted} strokeWidth={2} />
                                : <ChevronRight size={15} color={C.textMuted} strokeWidth={2} />
                              }
                            </button>
                          </td>
                          <td className="px-3 py-3" style={{ color: C.textSecond, fontSize: 13 }}>
                            {isExpanded ? 'Click to collapse' : 'Click to expand'}
                          </td>
                          <td className="px-5 py-3 text-right">
                            <div className="flex items-center justify-end gap-2">
                              <BrandLogoButton brand={brand} toast={toast} />
                              <button
                                aria-label={`Edit ${brand.name}`}
                                onClick={() => openModal({ type: 'editBrand', brand })}
                                className="flex items-center gap-1.5 rounded-md px-2.5 py-1.5 hover:bg-[#EFF4FF]"
                                style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}
                              >
                                <Pencil size={13} strokeWidth={2} /> Edit
                              </button>
                              <button
                                aria-label={`Delete ${brand.name}`}
                                onClick={() => openModal({ type: 'deleteBrand', brand })}
                                className="flex items-center gap-1.5 rounded-md px-2.5 py-1.5 hover:bg-[#FEF2F2]"
                                style={{ color: C.error, fontSize: 13, fontWeight: 600 }}
                              >
                                <Trash2 size={13} strokeWidth={2} /> Delete
                              </button>
                            </div>
                          </td>
                        </tr>

                        {/* Expanded: model rows (fetched lazily) */}
                        {isExpanded && (
                          <BrandModels
                            brand={brand}
                            onAddModel={(b) => openModal({ type: 'addModel', brand: b })}
                            onEditModel={(b, m) => openModal({ type: 'editModel', brand: b, model: m })}
                            onDeleteModel={(b, m) => openModal({ type: 'deleteModel', brand: b, model: m })}
                            toast={toast}
                          />
                        )}
                      </Fragment>
                    );
                  })}
                </tbody>
              </table>
            )}
          </AdminCard>
        )}
      </div>

      {/* ── Modals ── */}

      {modal?.type === 'addBrand' && (
        <FormModal title="Add New Brand" onClose={closeModal} width={440}
          footer={<><BtnSecondary onClick={closeModal}>Cancel</BtnSecondary><BtnPrimary onClick={() => void handleAddBrand()} disabled={!formVal.trim() || createBrand.isPending}>Save Brand</BtnPrimary></>}>
          <NameField label="Brand Name" value={formVal} onChange={setFormVal} placeholder="e.g. Toyota" />
        </FormModal>
      )}

      {modal?.type === 'editBrand' && (
        <FormModal title="Edit Brand" onClose={closeModal} width={440}
          footer={<><BtnSecondary onClick={closeModal}>Cancel</BtnSecondary><BtnPrimary onClick={() => void handleEditBrand()} disabled={!formVal.trim() || updateBrand.isPending}>Save Changes</BtnPrimary></>}>
          <NameField label="Brand Name" value={formVal} onChange={setFormVal} placeholder="e.g. Toyota" />
        </FormModal>
      )}

      {modal?.type === 'deleteBrand' && (
        <ConfirmModal
          icon={<Trash2 size={26} color={C.error} strokeWidth={2} />}
          iconBg={C.errorBg}
          heading="Delete Brand?"
          body={`This will permanently delete "${modal.brand.name}" and all of its models.`}
          note="This action cannot be undone."
          confirmLabel="Delete Brand"
          confirmColor={C.error}
          destructive
          onConfirm={() => void handleDeleteBrand()}
          onClose={closeModal}
        />
      )}

      {modal?.type === 'addModel' && (
        <FormModal title={`Add Model to ${modal.brand.name}`} onClose={closeModal} width={440}
          footer={<><BtnSecondary onClick={closeModal}>Cancel</BtnSecondary><BtnPrimary onClick={() => void handleAddModel()} disabled={!formVal.trim() || createModel.isPending}>Save Model</BtnPrimary></>}>
          <NameField label="Model Name" value={formVal} onChange={setFormVal} placeholder="e.g. Camry" />
        </FormModal>
      )}

      {modal?.type === 'editModel' && (
        <FormModal title="Edit Model" onClose={closeModal} width={440}
          footer={<><BtnSecondary onClick={closeModal}>Cancel</BtnSecondary><BtnPrimary onClick={() => void handleEditModel()} disabled={!formVal.trim() || updateModel.isPending}>Save Changes</BtnPrimary></>}>
          <NameField label="Model Name" value={formVal} onChange={setFormVal} placeholder="e.g. Camry" />
        </FormModal>
      )}

      {modal?.type === 'deleteModel' && (
        <ConfirmModal
          icon={<Trash2 size={26} color={C.error} strokeWidth={2} />}
          iconBg={C.errorBg}
          heading="Delete Model?"
          body={`This will permanently delete "${modal.model.name}" from ${modal.brand.name}.`}
          note="This action cannot be undone."
          confirmLabel="Delete Model"
          confirmColor={C.error}
          destructive
          onConfirm={() => void handleDeleteModel()}
          onClose={closeModal}
        />
      )}

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
