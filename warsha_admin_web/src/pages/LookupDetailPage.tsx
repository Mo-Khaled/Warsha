import { useState } from 'react';
import { useParams } from 'react-router';
import { Palette, Settings2, Bell, LayoutGrid, Plus, Pencil, Trash2, List, AlertTriangle } from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { useQuery, useMutation, useQueryClient } from '@tanstack/react-query';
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
import { useToast } from '@/hooks/useToast';
import {
  getAdminColors, createColor, updateColor, deleteColor,
  getAdminTransmissionTypes, createTransmissionType, updateTransmissionType, deleteTransmissionType,
  getAdminReminderTypes, createReminderType, updateReminderType, deleteReminderType,
} from '@/api/lookups';
import type { LookupItem } from '@/api/lookups';
import {
  getServiceCategories, createServiceCategory, updateServiceCategory, deleteServiceCategory,
} from '@/api/services';
import { C, TH } from '@/components/ui/tokens';

// ─── Per-type configuration ───────────────────────────────────────────────────

interface TypeConfig {
  title:      string;
  breadcrumb: string;
  addLabel:   string;
  icon:       LucideIcon;
  tint:       string;
  bg:         string;
  queryKey:   string;
  queryFn:    () => Promise<LookupItem[]>;
  createFn:   (name: string, hexValue?: string) => Promise<LookupItem>;
  updateFn:   (id: string, name: string, hexValue?: string) => Promise<void>;
  deleteFn:   (id: string) => Promise<void>;
  seedPlaceholder: string;
  hasHexField?: boolean;
}

const TYPE_CONFIG: Record<string, TypeConfig> = {
  colors: {
    title:      'Vehicle Colors',
    breadcrumb: 'Lookups  ›  Vehicle Colors',
    addLabel:   'Add Color',
    icon:       Palette,
    tint:       '#EC4899',
    bg:         '#FDF2F8',
    queryKey:   'admin-colors',
    queryFn:    getAdminColors,
    createFn:   createColor,
    updateFn:   updateColor,
    deleteFn:   deleteColor,
    seedPlaceholder: 'e.g. White',
    hasHexField: true,
  },
  transmission: {
    title:      'Transmission Types',
    breadcrumb: 'Lookups  ›  Transmission Types',
    addLabel:   'Add Transmission Type',
    icon:       Settings2,
    tint:       '#22C55E',
    bg:         '#ECFDF3',
    queryKey:   'admin-transmission-types',
    queryFn:    getAdminTransmissionTypes,
    createFn:   createTransmissionType,
    updateFn:   updateTransmissionType,
    deleteFn:   deleteTransmissionType,
    seedPlaceholder: 'e.g. Automatic',
  },
  reminders: {
    title:      'Reminder Types',
    breadcrumb: 'Lookups  ›  Reminder Types',
    addLabel:   'Add Reminder Type',
    icon:       Bell,
    tint:       '#F59E0B',
    bg:         '#FFFBEB',
    queryKey:   'admin-reminder-types',
    queryFn:    getAdminReminderTypes,
    createFn:   createReminderType,
    updateFn:   updateReminderType,
    deleteFn:   deleteReminderType,
    seedPlaceholder: 'e.g. Oil Change Due',
  },
  categories: {
    title:      'Service Categories',
    breadcrumb: 'Lookups  ›  Service Categories',
    addLabel:   'Add Category',
    icon:       LayoutGrid,
    tint:       '#7C3AED',
    bg:         '#F5F3FF',
    queryKey:   'service-categories',
    queryFn:    getServiceCategories,
    createFn:   createServiceCategory,
    updateFn:   updateServiceCategory,
    deleteFn:   deleteServiceCategory,
    seedPlaceholder: 'e.g. Engine Repair',
  },
};

// ─── Modal union ──────────────────────────────────────────────────────────────

type ModalState =
  | { kind: 'add' }
  | { kind: 'edit';   item: LookupItem }
  | { kind: 'delete'; item: LookupItem };

// ─── Color hex field (colors config only) ─────────────────────────────────────

function ColorHexField({ value, onChange }: { value: string; onChange: (v: string) => void }) {
  return (
    <div className="mt-4 flex flex-col gap-1.5">
      <label style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>Swatch Color</label>
      <div className="flex items-center gap-2.5">
        <input
          type="color"
          value={value}
          onChange={(e) => onChange(e.target.value)}
          className="h-10 w-12 shrink-0 cursor-pointer rounded-lg border p-1"
          style={{ borderColor: C.border }}
        />
        <input
          value={value}
          onChange={(e) => onChange(e.target.value)}
          placeholder="#94A3B8"
          className="w-full rounded-lg border px-3 outline-none"
          style={{ height: 40, borderColor: C.border, fontSize: 14, color: C.text }}
        />
      </div>
    </div>
  );
}

// ─── Unsupported type ─────────────────────────────────────────────────────────

function UnsupportedType({ typeName }: { typeName: string }) {
  return (
    <div className="flex h-full flex-col">
      <AdminTopbar title="Lookups" breadcrumb="Lookups" />
      <div className="flex flex-1 flex-col items-center justify-center gap-3">
        <div className="flex h-14 w-14 items-center justify-center rounded-full" style={{ backgroundColor: C.warningBg }}>
          <AlertTriangle size={26} color={C.warning} strokeWidth={2} />
        </div>
        <p style={{ color: C.text, fontSize: 16, fontWeight: 600 }}>
          "{typeName}" is not supported by the backend.
        </p>
        <p style={{ color: C.textMuted, fontSize: 13 }}>
          This lookup type has no API endpoint.
        </p>
      </div>
    </div>
  );
}

// ─── Component ────────────────────────────────────────────────────────────────

export function LookupDetailPage() {
  const { type = 'colors' } = useParams<{ type: string }>();
  const config = TYPE_CONFIG[type];

  if (!config) return <UnsupportedType typeName={type} />;

  return <LookupDetailInner config={config} />;
}

const DEFAULT_SWATCH_HEX = '#94A3B8';

function LookupDetailInner({ config }: { config: TypeConfig }) {
  const qc = useQueryClient();
  const [modal, setModal]        = useState<ModalState | null>(null);
  const [formVal, setFormVal]    = useState('');
  const [hexVal, setHexVal]      = useState(DEFAULT_SWATCH_HEX);
  const [toasts, toast, dismiss] = useToast();

  const { data: items = [], isLoading, isError, refetch } = useQuery({
    queryKey: [config.queryKey],
    queryFn:  config.queryFn,
  });

  const createMut = useMutation({
    mutationFn: ({ name, hexValue }: { name: string; hexValue?: string }) =>
      config.createFn(name, hexValue),
    onSuccess:  () => void qc.invalidateQueries({ queryKey: [config.queryKey] }),
  });
  const updateMut = useMutation({
    mutationFn: ({ id, name, hexValue }: { id: string; name: string; hexValue?: string }) =>
      config.updateFn(id, name, hexValue),
    onSuccess:  () => void qc.invalidateQueries({ queryKey: [config.queryKey] }),
  });
  const deleteMut = useMutation({
    mutationFn: (id: string) => config.deleteFn(id),
    onSuccess:  () => void qc.invalidateQueries({ queryKey: [config.queryKey] }),
  });

  const Icon          = config.icon;
  const singularLabel = config.addLabel.replace('Add ', '');

  function openAdd() {
    setFormVal('');
    setHexVal(DEFAULT_SWATCH_HEX);
    setModal({ kind: 'add' });
  }
  function openEdit(item: LookupItem) {
    setFormVal(item.name);
    setHexVal(item.hexValue ?? DEFAULT_SWATCH_HEX);
    setModal({ kind: 'edit', item });
  }
  function openDelete(item: LookupItem) { setFormVal('');         setModal({ kind: 'delete', item }); }
  function closeModal()                 { setModal(null); setFormVal(''); }

  async function handleAdd() {
    const name = formVal.trim();
    if (!name) return;
    try {
      await createMut.mutateAsync({ name, hexValue: config.hasHexField ? hexVal : undefined });
      toast('success', `"${name}" added.`);
      closeModal();
    } catch { toast('error', 'Failed to add. Please try again.'); }
  }

  async function handleEdit() {
    if (modal?.kind !== 'edit') return;
    const name = formVal.trim();
    if (!name) return;
    try {
      await updateMut.mutateAsync({
        id: modal.item.id,
        name,
        hexValue: config.hasHexField ? hexVal : undefined,
      });
      toast('success', `Renamed to "${name}".`);
      closeModal();
    } catch { toast('error', 'Failed to update. Please try again.'); }
  }

  async function handleDelete() {
    if (modal?.kind !== 'delete') return;
    try {
      await deleteMut.mutateAsync(modal.item.id);
      toast('success', `"${modal.item.name}" deleted.`);
      closeModal();
    } catch { toast('error', 'Failed to delete. Please try again.'); }
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar
        title={config.title}
        breadcrumb={config.breadcrumb}
        action={
          <BtnPrimary onClick={openAdd}>
            <Plus size={15} strokeWidth={2.4} /> {config.addLabel}
          </BtnPrimary>
        }
      />

      <div className="flex-1 overflow-y-auto p-8">
        <p style={{ color: C.textSecond, fontSize: 14 }}>
          {isLoading ? '' : `${items.length} ${singularLabel.toLowerCase()}${items.length !== 1 ? 's' : ''} configured.`}
        </p>

        {/* Error state */}
        {isError && (
          <AdminCard className="mt-5 p-5">
            <div className="flex items-center justify-between">
              <span style={{ color: C.error, fontSize: 14 }}>Failed to load data.</span>
              <button onClick={() => void refetch()} className="rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>Retry</button>
            </div>
          </AdminCard>
        )}

        {!isError && (
          <AdminCard className="mt-5">
            {isLoading ? (
              <div className="flex flex-col">
                {Array.from({ length: 6 }).map((_, i) => (
                  <div key={i} className="flex items-center justify-between border-t px-5 py-3" style={{ borderColor: C.border }}>
                    <Skeleton w={160} h={14} />
                    <Skeleton w={100} h={14} />
                  </div>
                ))}
              </div>
            ) : items.length === 0 ? (
              <EmptyState
                icon={<List size={28} color={C.textMuted} strokeWidth={2} />}
                heading={`No ${singularLabel.toLowerCase()}s yet`}
                body="Add the first one using the button above."
              />
            ) : (
              <table className="w-full">
                <thead>
                  <tr style={{ backgroundColor: '#F9FAFB' }}>
                    <th scope="col" className="px-5 py-3" style={{ ...TH, width: '80%' }}>Name</th>
                    <th scope="col" className="px-5 py-3" style={{ ...TH, width: '20%', textAlign: 'right' as const }}>Actions</th>
                  </tr>
                </thead>
                <tbody>
                  {items.map((item) => (
                    <tr
                      key={item.id}
                      className="border-t hover:bg-[#F9FAFB]"
                      style={{ borderColor: C.border }}
                    >
                      <td className="px-5 py-3">
                        <div className="flex items-center gap-3">
                          {config.hasHexField && item.hexValue ? (
                            <span
                              className="h-8 w-8 shrink-0 rounded-lg"
                              style={{ backgroundColor: item.hexValue, border: `1px solid ${C.border}` }}
                            />
                          ) : (
                            <span
                              className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg"
                              style={{ backgroundColor: config.bg }}
                            >
                              <Icon size={15} color={config.tint} strokeWidth={2} />
                            </span>
                          )}
                          <span style={{ color: C.text, fontSize: 14, fontWeight: 500 }}>{item.name}</span>
                        </div>
                      </td>
                      <td className="px-5 py-3 text-right">
                        <div className="flex items-center justify-end gap-2">
                          <button
                            aria-label={`Edit ${item.name}`}
                            onClick={() => openEdit(item)}
                            className="flex items-center gap-1.5 rounded-md px-2.5 py-1.5 hover:bg-[#EFF4FF]"
                            style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}
                          >
                            <Pencil size={13} strokeWidth={2} /> Edit
                          </button>
                          <button
                            aria-label={`Delete ${item.name}`}
                            onClick={() => openDelete(item)}
                            className="flex items-center gap-1.5 rounded-md px-2.5 py-1.5 hover:bg-[#FEF2F2]"
                            style={{ color: C.error, fontSize: 13, fontWeight: 600 }}
                          >
                            <Trash2 size={13} strokeWidth={2} /> Delete
                          </button>
                        </div>
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            )}
          </AdminCard>
        )}
      </div>

      {/* Add modal */}
      {modal?.kind === 'add' && (
        <FormModal title={config.addLabel} onClose={closeModal} width={440}
          footer={
            <>
              <BtnSecondary onClick={closeModal}>Cancel</BtnSecondary>
              <BtnPrimary onClick={() => void handleAdd()} disabled={!formVal.trim() || createMut.isPending}>
                {createMut.isPending ? 'Saving…' : 'Save'}
              </BtnPrimary>
            </>
          }
        >
          <NameField label="Name" value={formVal} onChange={setFormVal} placeholder={config.seedPlaceholder} />
          {config.hasHexField && <ColorHexField value={hexVal} onChange={setHexVal} />}
        </FormModal>
      )}

      {/* Edit modal */}
      {modal?.kind === 'edit' && (
        <FormModal title={`Edit ${singularLabel}`} onClose={closeModal} width={440}
          footer={
            <>
              <BtnSecondary onClick={closeModal}>Cancel</BtnSecondary>
              <BtnPrimary onClick={() => void handleEdit()} disabled={!formVal.trim() || updateMut.isPending}>
                {updateMut.isPending ? 'Saving…' : 'Save Changes'}
              </BtnPrimary>
            </>
          }
        >
          <NameField label="Name" value={formVal} onChange={setFormVal} placeholder={config.seedPlaceholder} />
          {config.hasHexField && <ColorHexField value={hexVal} onChange={setHexVal} />}
        </FormModal>
      )}

      {/* Delete confirm */}
      {modal?.kind === 'delete' && (
        <ConfirmModal
          icon={<Trash2 size={26} color={C.error} strokeWidth={2} />}
          iconBg={C.errorBg}
          heading={`Delete ${singularLabel}?`}
          body={`"${modal.item.name}" will be permanently removed. This action cannot be undone.`}
          confirmLabel={`Delete ${singularLabel}`}
          confirmColor={C.error}
          destructive
          onConfirm={() => void handleDelete()}
          onClose={closeModal}
        />
      )}

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
