import { useState } from 'react';
import { Megaphone, Pencil, Trash2 } from 'lucide-react';
import { AdminTopbar }    from '@/components/layout/AdminTopbar';
import { AdminCard }      from '@/components/ui/AdminCard';
import { FilterRow }      from '@/components/ui/FilterRow';
import { FilterSelect }   from '@/components/ui/FilterSelect';
import { EmptyState }     from '@/components/ui/EmptyState';
import { Skeleton }       from '@/components/ui/Skeleton';
import { FormModal }      from '@/components/ui/FormModal';
import { ConfirmModal }   from '@/components/ui/ConfirmModal';
import { BtnPrimary }     from '@/components/ui/BtnPrimary';
import { BtnSecondary }   from '@/components/ui/BtnSecondary';
import { ToastStack }     from '@/components/ui/ToastStack';
import { useToast }       from '@/hooks/useToast';
import {
  useAnnouncements, useCreateAnnouncement, useUpdateAnnouncement, useDeleteAnnouncement,
} from '@/hooks/useAnnouncements';
import type { Announcement, AnnouncementRequest } from '@/api/announcements';
import { C, TH }          from '@/components/ui/tokens';
import { formatDate }     from '@/lib/utils';

const TYPE_OPTIONS = [
  { label: 'Promotion', value: 'PROMOTION' },
  { label: 'News',      value: 'NEWS'      },
];

type SourceFilter = 'ALL' | 'ADMIN' | 'WORKSHOP';

const SOURCE_OPTIONS: { label: string; value: SourceFilter }[] = [
  { label: 'All',                value: 'ALL' },
  { label: 'Admin',              value: 'ADMIN' },
  { label: 'Workshop-submitted', value: 'WORKSHOP' },
];

const emptyForm: AnnouncementRequest = {
  type: 'PROMOTION', title: '', body: '', workshopName: '', validUntil: '', isActive: true, displayOrder: 0,
};

// ─── Create/Edit modal ────────────────────────────────────────────────────────

function AnnouncementFormModal({ initial, onClose, onSaved }: {
  initial:  Announcement | null;
  onClose:  () => void;
  onSaved:  () => void;
}) {
  const [form, setForm] = useState<AnnouncementRequest>(
    initial
      ? {
          type: initial.type, title: initial.title, body: initial.body,
          workshopName: initial.workshopName ?? '', validUntil: initial.validUntil ?? '',
          isActive: initial.isActive, displayOrder: initial.displayOrder,
        }
      : emptyForm,
  );
  const create = useCreateAnnouncement();
  const update = useUpdateAnnouncement();
  const saving = create.isPending || update.isPending;

  async function handleSubmit() {
    const req: AnnouncementRequest = {
      ...form,
      workshopName: form.workshopName || undefined,
      validUntil: form.validUntil || undefined,
    };
    if (initial) {
      await update.mutateAsync({ id: initial.id, req });
    } else {
      await create.mutateAsync(req);
    }
    onSaved();
  }

  function set<K extends keyof AnnouncementRequest>(key: K, value: AnnouncementRequest[K]) {
    setForm((f) => ({ ...f, [key]: value }));
  }

  return (
    <FormModal
      title={initial ? 'Edit Announcement' : 'New Announcement'}
      onClose={onClose}
      width={560}
      footer={
        <>
          <BtnSecondary onClick={onClose}>Cancel</BtnSecondary>
          <BtnPrimary onClick={() => void handleSubmit()} disabled={saving || !form.title || !form.body}>
            {saving ? 'Saving…' : 'Save'}
          </BtnPrimary>
        </>
      }
    >
      <div className="grid grid-cols-2 gap-4">
        <div>
          <label style={{ color: C.textSecond, fontSize: 12, fontWeight: 600 }}>Type</label>
          <div className="mt-1.5">
            <FilterSelect value={form.type} onChange={(v) => set('type', v)} options={TYPE_OPTIONS} placeholder="Type" width={200} />
          </div>
        </div>
        <div>
          <label style={{ color: C.textSecond, fontSize: 12, fontWeight: 600 }}>Display order</label>
          <input
            type="number"
            value={form.displayOrder}
            onChange={(e) => set('displayOrder', parseInt(e.target.value) || 0)}
            className="mt-1.5 h-10 w-full rounded-lg border px-3 outline-none"
            style={{ borderColor: C.border, color: C.text, fontSize: 13 }}
          />
        </div>
      </div>

      <div className="mt-4">
        <label style={{ color: C.textSecond, fontSize: 12, fontWeight: 600 }}>Title</label>
        <input
          value={form.title}
          onChange={(e) => set('title', e.target.value)}
          className="mt-1.5 h-10 w-full rounded-lg border px-3 outline-none"
          style={{ borderColor: C.border, color: C.text, fontSize: 13 }}
        />
      </div>

      <div className="mt-4">
        <label style={{ color: C.textSecond, fontSize: 12, fontWeight: 600 }}>Body</label>
        <textarea
          value={form.body}
          onChange={(e) => set('body', e.target.value)}
          rows={3}
          className="mt-1.5 w-full rounded-lg border p-3 outline-none"
          style={{ borderColor: C.border, color: C.text, fontSize: 13 }}
        />
      </div>

      {form.type === 'PROMOTION' && (
        <div className="mt-4 grid grid-cols-2 gap-4">
          <div>
            <label style={{ color: C.textSecond, fontSize: 12, fontWeight: 600 }}>Workshop name</label>
            <input
              value={form.workshopName}
              onChange={(e) => set('workshopName', e.target.value)}
              className="mt-1.5 h-10 w-full rounded-lg border px-3 outline-none"
              style={{ borderColor: C.border, color: C.text, fontSize: 13 }}
            />
          </div>
          <div>
            <label style={{ color: C.textSecond, fontSize: 12, fontWeight: 600 }}>Valid until</label>
            <input
              type="date"
              value={form.validUntil?.slice(0, 10) ?? ''}
              onChange={(e) => set('validUntil', e.target.value)}
              className="mt-1.5 h-10 w-full rounded-lg border px-3 outline-none"
              style={{ borderColor: C.border, color: C.text, fontSize: 13 }}
            />
          </div>
        </div>
      )}

      <label className="mt-4 flex items-center gap-2">
        <input type="checkbox" checked={form.isActive} onChange={(e) => set('isActive', e.target.checked)} />
        <span style={{ color: C.textSecond, fontSize: 13 }}>Active (visible to users)</span>
      </label>
    </FormModal>
  );
}

// ─── Main page ────────────────────────────────────────────────────────────────

export function AnnouncementsPage() {
  const [typeFilter, setTypeFilter] = useState('');
  const [sourceFilter, setSourceFilter] = useState<SourceFilter>('ALL');
  const [editing, setEditing] = useState<Announcement | 'new' | null>(null);
  const [confirmDelete, setConfirmDelete] = useState<Announcement | null>(null);
  const [toasts, toast, dismiss] = useToast();

  const { data, isLoading, isError, refetch } = useAnnouncements();
  const remove = useDeleteAnnouncement();

  const announcements = (data ?? [])
    .filter((a) => !typeFilter || a.type === typeFilter)
    .filter((a) => {
      if (sourceFilter === 'ADMIN') return a.workshopName == null;
      if (sourceFilter === 'WORKSHOP') return a.workshopName != null;
      return true;
    });

  async function handleDelete() {
    if (!confirmDelete) return;
    try {
      await remove.mutateAsync(confirmDelete.id);
      toast('success', `"${confirmDelete.title}" deleted.`);
    } catch {
      toast('error', 'Failed to delete. Please try again.');
    }
    setConfirmDelete(null);
  }

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar
        title="Announcements"
        action={<BtnPrimary onClick={() => setEditing('new')}>New Announcement</BtnPrimary>}
      />

      <div className="flex-1 overflow-y-auto p-8">
        <p style={{ color: C.textSecond, fontSize: 14 }}>
          Manage the Promotions and Warsha News content shown on the customer app's home screen.
        </p>

        <FilterRow>
          <FilterSelect value={typeFilter} onChange={setTypeFilter} placeholder="All Types" width={170} options={TYPE_OPTIONS} />
          <FilterSelect
            value={sourceFilter === 'ALL' ? '' : sourceFilter}
            onChange={(v) => setSourceFilter((v || 'ALL') as SourceFilter)}
            placeholder="All Sources"
            width={190}
            options={SOURCE_OPTIONS.filter((o) => o.value !== 'ALL')}
          />
        </FilterRow>

        <AdminCard className="mt-5">
          {isError && (
            <div className="flex items-center justify-between px-5 py-5">
              <span style={{ color: C.error, fontSize: 14 }}>Failed to load announcements.</span>
              <button onClick={() => void refetch()} className="rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>Retry</button>
            </div>
          )}

          {!isError && (
            <table className="w-full">
              <thead>
                <tr style={{ backgroundColor: '#F9FAFB' }}>
                  <th className="px-5 py-3" style={{ ...TH, width: '12%' }}>Type</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '30%' }}>Title</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '15%' }}>Workshop</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '10%' }}>Order</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '10%' }}>Active</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '13%' }}>Created</th>
                  <th className="px-5 py-3" style={{ ...TH, width: '10%', textAlign: 'right' as const }}>Actions</th>
                </tr>
              </thead>
              <tbody>
                {isLoading && Array.from({ length: 6 }).map((_, i) => (
                  <tr key={i} style={{ borderTop: `1px solid ${C.border}`, height: 56 }}>
                    {[70, 200, 100, 50, 50, 80, 70].map((w, j) => (
                      <td key={j} className="px-4 py-3"><Skeleton w={w} /></td>
                    ))}
                  </tr>
                ))}

                {!isLoading && announcements.length === 0 && (
                  <tr>
                    <td colSpan={7}>
                      <EmptyState
                        icon={<Megaphone size={28} color={C.textMuted} strokeWidth={2} />}
                        heading="No announcements yet"
                        body="Create a promotion or news item to display it on the customer home screen."
                      />
                    </td>
                  </tr>
                )}

                {!isLoading && announcements.map((a) => (
                  <tr key={a.id} className="border-t hover:bg-[#F9FAFB]" style={{ borderColor: C.border }}>
                    <td className="px-5 py-3" style={{ color: C.textSecond, fontSize: 13 }}>{a.type}</td>
                    <td className="px-3 py-3" style={{ color: C.text, fontSize: 13, fontWeight: 500 }}>{a.title}</td>
                    <td className="px-3 py-3" style={{ color: C.textSecond, fontSize: 13 }}>{a.workshopName ?? '—'}</td>
                    <td className="px-3 py-3" style={{ color: C.textSecond, fontSize: 13 }}>{a.displayOrder}</td>
                    <td className="px-3 py-3">
                      <span
                        className="rounded-md px-2 py-0.5"
                        style={{
                          backgroundColor: a.isActive ? C.successBg : C.borderLight,
                          color: a.isActive ? C.success : C.textMuted,
                          fontSize: 12, fontWeight: 600,
                        }}
                      >
                        {a.isActive ? 'Active' : 'Hidden'}
                      </span>
                    </td>
                    <td className="px-3 py-3" style={{ color: C.textSecond, fontSize: 13 }}>{formatDate(a.createdAt)}</td>
                    <td className="px-5 py-3 text-right">
                      <div className="flex items-center justify-end gap-2">
                        <button
                          onClick={() => setEditing(a)}
                          className="flex h-8 items-center gap-1 rounded-md px-2 hover:bg-[#EFF4FF]"
                          style={{ color: C.accent, fontSize: 12, fontWeight: 600 }}
                        >
                          <Pencil size={13} strokeWidth={2} /> Edit
                        </button>
                        <button
                          onClick={() => setConfirmDelete(a)}
                          className="flex h-8 items-center gap-1 rounded-md px-2 hover:bg-[#FEF2F2]"
                          style={{ color: C.error, fontSize: 12, fontWeight: 600 }}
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
      </div>

      {editing && (
        <AnnouncementFormModal
          initial={editing === 'new' ? null : editing}
          onClose={() => setEditing(null)}
          onSaved={() => {
            setEditing(null);
            toast('success', 'Announcement saved.');
          }}
        />
      )}

      {confirmDelete && (
        <ConfirmModal
          icon={<Trash2 size={26} color={C.error} strokeWidth={2} />}
          iconBg={C.errorBg}
          heading="Delete Announcement?"
          body={`This will permanently remove "${confirmDelete.title}" from the customer app.`}
          note="This action cannot be undone."
          confirmLabel="Delete"
          confirmColor={C.error}
          destructive
          onConfirm={() => void handleDelete()}
          onClose={() => setConfirmDelete(null)}
        />
      )}

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
