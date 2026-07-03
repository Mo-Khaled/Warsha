import { useState, useMemo } from 'react';
import {
  Plus, Pencil, MoreHorizontal,
  Wrench, Search, Trash2,
} from 'lucide-react';
import { AdminTopbar } from '@/components/layout/AdminTopbar';
import { AdminCard }      from '@/components/ui/AdminCard';
import { BtnPrimary }     from '@/components/ui/BtnPrimary';
import { BtnSecondary }   from '@/components/ui/BtnSecondary';
import { SearchInput }    from '@/components/ui/SearchInput';
import { FilterSelect }   from '@/components/ui/FilterSelect';
import { FilterRow }      from '@/components/ui/FilterRow';
import { TablePagination }from '@/components/ui/TablePagination';
import { EmptyState }     from '@/components/ui/EmptyState';
import { Skeleton }       from '@/components/ui/Skeleton';
import { FormModal }      from '@/components/ui/FormModal';
import { FormField }      from '@/components/ui/FormField';
import { ConfirmModal }   from '@/components/ui/ConfirmModal';
import { ToastStack }     from '@/components/ui/ToastStack';
import { useToast }       from '@/hooks/useToast';
import { useServices, useServiceCategories, useCreateService, useUpdateService, useDeleteService } from '@/hooks/useServices';
import type { AdminService, ServiceCategory } from '@/api/services';
import { C, TH }          from '@/components/ui/tokens';

// ─── Category badge ───────────────────────────────────────────────────────────

const CAT_COLORS = [
  { color: '#2563EB', bg: '#EFF4FF' },
  { color: '#F59E0B', bg: '#FFFBEB' },
  { color: '#0EA5E9', bg: '#F0F9FF' },
  { color: '#22C55E', bg: '#ECFDF3' },
  { color: '#EAB308', bg: '#FEFCE8' },
  { color: '#EC4899', bg: '#FDF2F8' },
  { color: '#7C3AED', bg: '#F5F3FF' },
];

function CategoryBadge({ name, index }: { name: string; index: number }) {
  const c = CAT_COLORS[index % CAT_COLORS.length];
  return (
    <span
      className="inline-flex items-center rounded-md px-2 py-0.5"
      style={{ backgroundColor: c.bg, color: c.color, fontSize: 12, fontWeight: 600 }}
    >
      {name}
    </span>
  );
}

// ─── Service form modal ───────────────────────────────────────────────────────

interface ServiceForm {
  name:        string;
  categoryId:  string;
  description: string;
}

const EMPTY_FORM: ServiceForm = { name: '', categoryId: '', description: '' };

function ServiceFormModal({ mode, initial, categories, onSave, onClose, saving }: {
  mode:       'add' | 'edit';
  initial?:   AdminService;
  categories: ServiceCategory[];
  onSave:     (f: ServiceForm) => void;
  onClose:    () => void;
  saving:     boolean;
}) {
  const [form, setForm] = useState<ServiceForm>(() =>
    initial
      ? { name: initial.name, categoryId: initial.categoryId, description: initial.description ?? '' }
      : EMPTY_FORM,
  );

  const [touched, setTouched] = useState<Set<string>>(new Set());
  const touch = (k: string) => setTouched((p) => new Set([...p, k]));
  const set   = <K extends keyof ServiceForm>(k: K, v: ServiceForm[K]) =>
    setForm((f) => ({ ...f, [k]: v }));

  const nameErr = touched.has('name')       && !form.name.trim() ? 'Service name is required' : '';
  const catErr  = touched.has('categoryId') && !form.categoryId  ? 'Please select a category' : '';
  const valid   = !!form.name.trim() && !!form.categoryId;

  return (
    <FormModal
      title={mode === 'add' ? 'Add New Service' : 'Edit Service'}
      onClose={onClose}
      footer={
        <>
          <BtnSecondary onClick={onClose}>Cancel</BtnSecondary>
          <BtnPrimary onClick={() => valid && onSave(form)} disabled={!valid || saving}>
            {saving ? (
              <>
                <div className="h-4 w-4 animate-spin rounded-full border-2 border-white border-t-transparent" />
                Saving…
              </>
            ) : mode === 'add' ? 'Save Service' : 'Save Changes'}
          </BtnPrimary>
        </>
      }
    >
      <div className="flex flex-col gap-5">

        {/* Service Name */}
        <FormField label="Service Name" required error={nameErr}>
          <input
            value={form.name}
            onChange={(e) => set('name', e.target.value)}
            onBlur={() => touch('name')}
            placeholder="e.g. Full Oil Change"
            className="w-full rounded-lg border px-3 outline-none"
            style={{ height: 40, fontSize: 14, color: C.text, borderColor: nameErr ? C.error : C.border }}
          />
        </FormField>

        {/* Category */}
        <FormField label="Category" required error={catErr}>
          <div className="relative">
            <select
              value={form.categoryId}
              onChange={(e) => { set('categoryId', e.target.value); touch('categoryId'); }}
              className="w-full appearance-none rounded-lg border bg-white pl-3 pr-8 outline-none"
              style={{ height: 40, fontSize: 14, color: form.categoryId ? C.text : C.textMuted, borderColor: catErr ? C.error : C.border }}
            >
              <option value="">Select a category</option>
              {categories.map((c) => <option key={c.id} value={c.id}>{c.name}</option>)}
            </select>
            <svg className="pointer-events-none absolute right-3 top-3" width="14" height="14" viewBox="0 0 14 14" fill="none">
              <path d="M3 5l4 4 4-4" stroke={C.textMuted} strokeWidth="2" strokeLinecap="round" />
            </svg>
          </div>
        </FormField>

        {/* Description */}
        <FormField label="Description">
          <div>
            <textarea
              value={form.description}
              onChange={(e) => set('description', e.target.value.slice(0, 300))}
              rows={3}
              placeholder="Brief description shown to workshop owners and customers…"
              className="w-full resize-none rounded-lg border bg-white px-3 py-2.5 outline-none"
              style={{ fontSize: 14, color: C.text, borderColor: C.border }}
            />
            <div className="mt-1 text-right" style={{ color: C.textMuted, fontSize: 11 }}>
              {form.description.length} / 300
            </div>
          </div>
        </FormField>

      </div>
    </FormModal>
  );
}

// ─── Main page ────────────────────────────────────────────────────────────────

const PAGE_SIZE = 8;

export function ServicesPage() {
  const [search,  setSearch]  = useState('');
  const [catF,    setCatF]    = useState('');
  const [page,    setPage]    = useState(1);
  const [sortAsc, setSortAsc] = useState(true);
  const [dialog,  setDialog]  = useState<{ mode: 'add' | 'edit'; svc?: AdminService } | null>(null);
  const [confirm, setConfirm] = useState<AdminService | null>(null);
  const [menuId,  setMenuId]  = useState<string | null>(null);
  const [toasts, toast, dismiss] = useToast();

  const { data: services = [], isLoading: servicesLoading, isError: servicesError, refetch } = useServices();
  const { data: categories = [], isLoading: catsLoading } = useServiceCategories();
  const createService = useCreateService();
  const updateService = useUpdateService();
  const deleteService = useDeleteService();

  const isLoading = servicesLoading || catsLoading;

  const catIndexMap = useMemo(() => {
    const m = new Map<string, number>();
    categories.forEach((c, i) => m.set(c.id, i));
    return m;
  }, [categories]);

  function getCategoryName(categoryId: string): string {
    return categories.find((c) => c.id === categoryId)?.name ?? categoryId;
  }

  // ── Filtered + sorted list ────────────────────────────────────────────────

  const filtered = useMemo(() => {
    let list = services.filter((s) => {
      const q = search.toLowerCase();
      return (
        (!q   || s.name.toLowerCase().includes(q) || (s.description ?? '').toLowerCase().includes(q)) &&
        (!catF || s.categoryId === catF)
      );
    });
    list = [...list].sort((a, b) =>
      sortAsc ? a.name.localeCompare(b.name) : b.name.localeCompare(a.name),
    );
    return list;
  }, [services, search, catF, sortAsc]);

  const totalPages = Math.max(1, Math.ceil(filtered.length / PAGE_SIZE));
  const pageData   = filtered.slice((page - 1) * PAGE_SIZE, page * PAGE_SIZE);
  const hasFilters = !!(search || catF);

  function clearFilters() { setSearch(''); setCatF(''); setPage(1); }

  // ── Save handler ──────────────────────────────────────────────────────────

  async function handleSave(form: ServiceForm) {
    try {
      if (dialog?.mode === 'add') {
        await createService.mutateAsync({
          categoryId: form.categoryId,
          name: form.name.trim(),
          description: form.description.trim() || undefined,
        });
        toast('success', `"${form.name.trim()}" added successfully.`);
      } else if (dialog?.svc) {
        await updateService.mutateAsync({
          id: dialog.svc.id,
          categoryId: form.categoryId,
          name: form.name.trim(),
          description: form.description.trim() || undefined,
        });
        toast('success', `"${form.name.trim()}" updated.`);
      }
      setDialog(null);
    } catch { toast('error', 'Failed to save. Please try again.'); }
  }

  // ── Delete handler ────────────────────────────────────────────────────────

  async function handleDelete() {
    if (!confirm) return;
    try {
      await deleteService.mutateAsync(confirm.id);
      toast('success', `"${confirm.name}" deleted.`);
    } catch { toast('error', 'Failed to delete. Please try again.'); }
    setConfirm(null);
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col" onClick={() => setMenuId(null)}>
      <AdminTopbar
        title="Services"
        action={
          <BtnPrimary onClick={() => setDialog({ mode: 'add' })}>
            <Plus size={15} strokeWidth={2.4} /> Add Service
          </BtnPrimary>
        }
      />

      <div className="flex-1 overflow-y-auto p-8">
        <p style={{ color: C.textSecond, fontSize: 14 }}>
          Manage all workshop services available on the platform. Services are grouped by category
          and can be added or removed at any time.
        </p>

        {/* Filter row */}
        <FilterRow
          right={
            <span style={{ color: C.textMuted, fontSize: 13 }}>
              {isLoading ? '' : `${filtered.length} service${filtered.length !== 1 ? 's' : ''}`}
            </span>
          }
        >
          <SearchInput
            value={search}
            onChange={(v) => { setSearch(v); setPage(1); }}
            placeholder="Search services…"
            width={280}
          />
          <FilterSelect
            value={catF}
            onChange={(v) => { setCatF(v); setPage(1); }}
            placeholder="All Categories"
            width={185}
            options={categories.map((c) => ({ label: c.name, value: c.id }))}
          />
          {hasFilters && (
            <button
              onClick={clearFilters}
              style={{ color: C.textSecond, fontSize: 13, fontWeight: 500 }}
            >
              Clear filters
            </button>
          )}
        </FilterRow>

        {/* Error state */}
        {servicesError && (
          <AdminCard className="mt-5 p-5">
            <div className="flex items-center justify-between">
              <span style={{ color: C.error, fontSize: 14 }}>Failed to load services.</span>
              <button onClick={() => void refetch()} className="rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>Retry</button>
            </div>
          </AdminCard>
        )}

        {/* Table */}
        {!servicesError && (
          <AdminCard className="mt-5">
            <table className="w-full">
              <thead>
                <tr style={{ backgroundColor: '#F9FAFB' }}>
                  <th
                    scope="col"
                    className="px-5 py-3"
                    style={{ ...TH, width: '32%', cursor: 'pointer', userSelect: 'none' }}
                    onClick={() => setSortAsc((v) => !v)}
                  >
                    Service Name {sortAsc ? '↑' : '↓'}
                  </th>
                  <th scope="col" className="px-3 py-3" style={{ ...TH, width: '20%' }}>Category</th>
                  <th scope="col" className="px-3 py-3" style={{ ...TH, width: '36%' }}>Description</th>
                  <th scope="col" className="px-5 py-3" style={{ ...TH, width: '12%', textAlign: 'right' as const }}>Actions</th>
                </tr>
              </thead>

              <tbody>
                {/* Loading skeleton */}
                {isLoading && Array.from({ length: 8 }).map((_, i) => (
                  <tr key={i} style={{ borderTop: `1px solid ${C.border}`, height: 56 }}>
                    {[200, 120, 240, 80].map((w, j) => (
                      <td key={j} className="px-4 py-3"><Skeleton w={w} /></td>
                    ))}
                  </tr>
                ))}

                {/* Empty states */}
                {!isLoading && filtered.length === 0 && (
                  <tr>
                    <td colSpan={4}>
                      {services.length === 0 ? (
                        <EmptyState
                          icon={<Wrench size={28} color={C.textMuted} strokeWidth={2} />}
                          heading="No services yet"
                          body="Add your first service to make it available to workshops."
                          action={
                            <BtnPrimary onClick={() => setDialog({ mode: 'add' })}>
                              <Plus size={15} strokeWidth={2} /> Add Service
                            </BtnPrimary>
                          }
                        />
                      ) : (
                        <EmptyState
                          icon={<Search size={24} color={C.textMuted} strokeWidth={2} />}
                          heading="No services found"
                          body="Try adjusting your search or clearing the filters."
                          action={<BtnSecondary onClick={clearFilters}>Clear filters</BtnSecondary>}
                        />
                      )}
                    </td>
                  </tr>
                )}

                {/* Data rows */}
                {!isLoading && pageData.map((s) => (
                  <tr
                    key={s.id}
                    className="border-t"
                    style={{ borderColor: C.border, height: 56 }}
                    onMouseEnter={(e) => (e.currentTarget.style.backgroundColor = '#F9FAFB')}
                    onMouseLeave={(e) => (e.currentTarget.style.backgroundColor = '')}
                  >
                    {/* Service name + description snippet */}
                    <td className="px-5 py-3">
                      <div style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{s.name}</div>
                    </td>

                    {/* Category badge */}
                    <td className="px-3 py-3">
                      <CategoryBadge name={getCategoryName(s.categoryId)} index={catIndexMap.get(s.categoryId) ?? 0} />
                    </td>

                    {/* Description */}
                    <td className="px-3 py-3" style={{ maxWidth: 0 }}>
                      <p
                        className="truncate max-w-[280px]"
                        style={{ color: C.textSecond, fontSize: 13 }}
                      >
                        {s.description ?? '—'}
                      </p>
                    </td>

                    {/* Actions: Edit + kebab */}
                    <td className="px-5 py-3 text-right">
                      <div
                        className="flex items-center justify-end gap-1"
                        onClick={(e) => e.stopPropagation()}
                      >
                        {/* Edit button */}
                        <button
                          onClick={() => setDialog({ mode: 'edit', svc: s })}
                          className="flex h-8 items-center gap-1.5 rounded-md px-2.5 hover:bg-[#EFF4FF]"
                          style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}
                          aria-label={`Edit ${s.name}`}
                        >
                          <Pencil size={13} strokeWidth={2} /> Edit
                        </button>

                        {/* Kebab menu */}
                        <div className="relative">
                          <button
                            onClick={() => setMenuId(menuId === s.id ? null : s.id)}
                            className="flex h-8 w-8 items-center justify-center rounded-md hover:bg-[#F3F4F6]"
                            aria-label={`More actions for ${s.name}`}
                          >
                            <MoreHorizontal size={16} color={C.textSecond} strokeWidth={2} />
                          </button>

                          {menuId === s.id && (
                            <div
                              className="absolute right-0 top-9 z-30 w-36 rounded-xl border bg-white py-1.5"
                              style={{ borderColor: C.border, boxShadow: C.shadowMd }}
                            >
                              <button
                                onClick={() => { setMenuId(null); setConfirm(s); }}
                                className="flex w-full items-center gap-2.5 px-4 py-2.5 hover:bg-[#FEF2F2]"
                                style={{ color: C.error, fontSize: 13, fontWeight: 500 }}
                              >
                                <Trash2 size={14} strokeWidth={2} /> Delete
                              </button>
                            </div>
                          )}
                        </div>
                      </div>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>

            {!isLoading && (
              <TablePagination
                page={page}
                totalPages={totalPages}
                totalItems={filtered.length}
                pageSize={PAGE_SIZE}
                onPage={setPage}
              />
            )}
          </AdminCard>
        )}
      </div>

      {/* Add / Edit modal */}
      {dialog && (
        <ServiceFormModal
          mode={dialog.mode}
          initial={dialog.svc}
          categories={categories}
          onSave={(f) => void handleSave(f)}
          onClose={() => setDialog(null)}
          saving={createService.isPending || updateService.isPending}
        />
      )}

      {/* Confirm delete modal */}
      {confirm && (
        <ConfirmModal
          icon={<Trash2 size={26} color={C.error} strokeWidth={2} />}
          iconBg={C.errorBg}
          heading="Delete Service?"
          body={`This will permanently remove "${confirm.name}". This action cannot be undone.`}
          confirmLabel="Delete Service"
          confirmColor={C.error}
          destructive
          onConfirm={() => void handleDelete()}
          onClose={() => setConfirm(null)}
        />
      )}

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
