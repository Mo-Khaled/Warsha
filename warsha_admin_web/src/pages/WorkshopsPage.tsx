import { useState } from 'react';
import { MoreHorizontal, Star, Wrench } from 'lucide-react';
import { useNavigate } from 'react-router';
import { AdminTopbar }    from '@/components/layout/AdminTopbar';
import { AdminCard }      from '@/components/ui/AdminCard';
import { SearchInput }    from '@/components/ui/SearchInput';
import { FilterSelect }   from '@/components/ui/FilterSelect';
import { FilterRow }      from '@/components/ui/FilterRow';
import { TablePagination }from '@/components/ui/TablePagination';
import { Skeleton }       from '@/components/ui/Skeleton';
import { EmptyState }     from '@/components/ui/EmptyState';
import { ToastStack }     from '@/components/ui/ToastStack';
import { WorkshopStatusBadge } from '@/components/badges/WorkshopStatusBadge';
import { useToast }       from '@/hooks/useToast';
import {
  useAdminWorkshops,
  useApproveWorkshop, useRejectWorkshop, useSuspendWorkshop, useRestoreWorkshop,
  useToggleFeaturedWorkshop,
} from '@/hooks/useWorkshops';
import type { AdminWorkshop } from '@/api/workshops';
import { formatDate }     from '@/lib/utils';
import { mapWorkshopStatus } from '@/lib/workshopStatus';
import { C, TH }          from '@/components/ui/tokens';

// ─── Helpers ──────────────────────────────────────────────────────────────────

const AVATAR_COLORS = ['#2563EB', '#22C55E', '#F59E0B', '#7C3AED', '#EF4444', '#0EA5E9', '#EC4899', '#14B8A6'];

const PAGE_SIZE = 10;

// ─── Skeleton row ─────────────────────────────────────────────────────────────

function SkeletonRow() {
  return (
    <tr className="border-t" style={{ borderColor: C.border }}>
      <td className="px-5 py-3"><div className="flex items-center gap-3"><Skeleton w={36} h={36} className="rounded-lg shrink-0" /><div><Skeleton w={130} h={14} /><Skeleton w={100} h={11} className="mt-1" /></div></div></td>
      <td className="px-3 py-3"><Skeleton w={100} h={14} /><Skeleton w={140} h={11} className="mt-1" /></td>
      <td className="px-3 py-3"><Skeleton w={60} h={13} /></td>
      <td className="px-3 py-3"><Skeleton w={70} h={13} /></td>
      <td className="px-3 py-3"><Skeleton w={70} h={22} className="rounded-md" /></td>
      <td className="px-5 py-3 text-right"><Skeleton w={28} h={28} className="ml-auto rounded-md" /></td>
    </tr>
  );
}

// ─── Component ────────────────────────────────────────────────────────────────

export function WorkshopsPage() {
  const navigate = useNavigate();
  const [page,    setPage]    = useState(1);
  const [search,  setSearch]  = useState('');
  const [statusF, setStatusF] = useState('');
  const [sortF,   setSortF]   = useState('');
  const [menuId,  setMenuId]  = useState<string | null>(null);
  const [toasts, toast, dismiss] = useToast();

  const { data, isLoading, isError, refetch } = useAdminWorkshops(page, PAGE_SIZE);
  const approve = useApproveWorkshop();
  const reject  = useRejectWorkshop();
  const suspend = useSuspendWorkshop();
  const restore = useRestoreWorkshop();
  const toggleFeatured = useToggleFeaturedWorkshop();

  const workshops  = data?.workshops  ?? [];
  const totalCount = data?.totalCount ?? 0;

  // Client-side filter on current page
  let filtered = workshops.filter((w) => {
    const q  = search.toLowerCase();
    const mQ = !q      || w.name.toLowerCase().includes(q) || w.ownerName.toLowerCase().includes(q);
    const mS = !statusF || mapWorkshopStatus(w.approvalStatus) === statusF;
    return mQ && mS;
  });

  if (sortF === 'rating') filtered = [...filtered].sort((a, b) => b.ratingAverage - a.ratingAverage);
  if (sortF === 'name')   filtered = [...filtered].sort((a, b) => a.name.localeCompare(b.name));

  const totalPages = Math.max(1, Math.ceil(totalCount / PAGE_SIZE));

  function handleSearch(v: string) { setSearch(v);  setPage(1); }
  function handleStatus(v: string) { setStatusF(v); setPage(1); }

  // ── Actions ────────────────────────────────────────────────────────────────

  async function handleApprove(w: AdminWorkshop) {
    setMenuId(null);
    try {
      await approve.mutateAsync(w.id);
      toast('success', `${w.name} has been approved.`);
    } catch { toast('error', 'Action failed. Please try again.'); }
  }

  async function handleReject(w: AdminWorkshop) {
    setMenuId(null);
    try {
      await reject.mutateAsync({ id: w.id });
      toast('warning', `${w.name} has been rejected.`);
    } catch { toast('error', 'Action failed. Please try again.'); }
  }

  async function handleSuspend(w: AdminWorkshop) {
    setMenuId(null);
    try {
      await suspend.mutateAsync(w.id);
      toast('warning', `${w.name} has been suspended.`);
    } catch { toast('error', 'Action failed. Please try again.'); }
  }

  async function handleRestore(w: AdminWorkshop) {
    setMenuId(null);
    try {
      await restore.mutateAsync(w.id);
      toast('success', `${w.name} has been restored.`);
    } catch { toast('error', 'Action failed. Please try again.'); }
  }

  async function handleToggleFeatured(w: AdminWorkshop) {
    setMenuId(null);
    try {
      const result = await toggleFeatured.mutateAsync(w.id);
      toast('success', `${w.name} is ${result.isAdminFeatured ? 'now' : 'no longer'} featured.`);
    } catch { toast('error', 'Action failed. Please try again.'); }
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col" onClick={() => setMenuId(null)}>
      <AdminTopbar
        title="Workshops"
        action={
          isLoading ? undefined : (
            <span style={{ color: C.textSecond, fontSize: 14 }}>{totalCount} workshops</span>
          )
        }
      />

      <div className="flex-1 overflow-y-auto p-8">

        {/* Filter row */}
        <FilterRow
          right={
            (search || statusF) ? (
              <button
                onClick={() => { setSearch(''); setStatusF(''); setPage(1); }}
                style={{ color: C.textSecond, fontSize: 13, fontWeight: 500 }}
              >
                Clear
              </button>
            ) : undefined
          }
        >
          <SearchInput value={search} onChange={handleSearch} placeholder="Search workshops…" width={300} />
          <FilterSelect
            value={statusF} onChange={handleStatus} placeholder="All Statuses" width={155}
            options={[
              { label: 'Approved',  value: 'Approved'  },
              { label: 'Pending',   value: 'Pending'   },
              { label: 'Rejected',  value: 'Rejected'  },
              { label: 'Suspended', value: 'Suspended' },
            ]}
          />
          <FilterSelect
            value={sortF} onChange={setSortF} placeholder="Newest" width={145}
            options={[
              { label: 'Rating',   value: 'rating' },
              { label: 'Name A–Z', value: 'name'   },
            ]}
          />
        </FilterRow>

        {/* Table */}
        <AdminCard className="mt-5">

          {isError && (
            <div className="flex items-center justify-between px-5 py-5">
              <span style={{ color: C.error, fontSize: 14 }}>Failed to load workshops.</span>
              <button onClick={() => void refetch()} className="rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>
                Retry
              </button>
            </div>
          )}

          {!isError && (
            <table className="w-full">
              <thead>
                <tr style={{ backgroundColor: '#F9FAFB' }}>
                  <th className="px-5 py-3" style={{ ...TH, width: '28%' }}>Workshop</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '20%' }}>Owner</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '10%' }}>Services</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '12%' }}>Rating</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '11%' }}>Status</th>
                  <th className="px-5 py-3" style={{ ...TH, width: '9%', textAlign: 'right' as const }}>Actions</th>
                </tr>
              </thead>

              <tbody>
                {isLoading && Array.from({ length: PAGE_SIZE }).map((_, i) => <SkeletonRow key={i} />)}

                {!isLoading && filtered.length === 0 && (
                  <tr><td colSpan={6}>
                    <EmptyState
                      icon={<Wrench size={28} color={C.textMuted} strokeWidth={2} />}
                      heading="No workshops found"
                      body="Try adjusting your filters."
                    />
                  </td></tr>
                )}

                {!isLoading && filtered.map((w, idx) => {
                  const status = mapWorkshopStatus(w.approvalStatus);
                  return (
                    <tr
                      key={w.id}
                      onClick={() => navigate(`/admin/workshops/${w.id}`)}
                      className="cursor-pointer border-t hover:bg-[#F9FAFB]"
                      style={{ borderColor: C.border }}
                    >
                      <td className="px-5 py-3">
                        <div className="flex items-center gap-3">
                          <div className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg" style={{ backgroundColor: AVATAR_COLORS[idx % AVATAR_COLORS.length] }}>
                            <Wrench size={16} color="#FFFFFF" strokeWidth={2} />
                          </div>
                          <div className="min-w-0">
                            <div className="flex items-center gap-1.5">
                              <span style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{w.name}</span>
                              {w.isAdminFeatured && (
                                <Star size={13} color={C.warning} fill={C.warning} strokeWidth={0} />
                              )}
                            </div>
                            <div className="truncate" style={{ color: C.textMuted, fontSize: 12 }}>{[w.street, w.city].filter(Boolean).join(', ') || '—'}</div>
                          </div>
                        </div>
                      </td>

                      <td className="px-3 py-3">
                        <div style={{ color: C.text, fontSize: 14 }}>{w.ownerName}</div>
                        <div style={{ color: C.textMuted, fontSize: 12 }}>{formatDate(w.createdAt)}</div>
                      </td>

                      <td className="px-3 py-3" style={{ color: C.textSecond, fontSize: 13 }}>
                        {w.services.length} services
                      </td>

                      <td className="px-3 py-3">
                        <span className="inline-flex items-center gap-1.5">
                          <Star size={13} color={C.warning} fill={C.warning} strokeWidth={0} />
                          <span style={{ color: C.text, fontSize: 13, fontWeight: 600 }}>
                            {w.ratingAverage > 0 ? w.ratingAverage.toFixed(1) : '—'}
                          </span>
                          <span style={{ color: C.textMuted, fontSize: 12 }}>({w.reviewCount})</span>
                        </span>
                      </td>

                      <td className="px-3 py-3"><WorkshopStatusBadge status={status} /></td>

                      <td className="px-5 py-3 text-right">
                        <div className="relative inline-block" onClick={(e) => e.stopPropagation()}>
                          <button
                            onClick={() => setMenuId(menuId === w.id ? null : w.id)}
                            className="flex h-8 w-8 items-center justify-center rounded-md hover:bg-[#F3F4F6]"
                          >
                            <MoreHorizontal size={17} color={C.textSecond} strokeWidth={2} />
                          </button>

                          {menuId === w.id && (
                            <div className="absolute right-0 z-30 mt-1 w-40 rounded-xl border bg-white py-1.5" style={{ borderColor: C.border, boxShadow: C.shadowMd }}>
                              {status === 'Pending' && (
                                <>
                                  <button onClick={() => void handleApprove(w)} className="block w-full px-4 py-2 text-left hover:bg-[#F9FAFB]" style={{ color: C.success, fontSize: 13, fontWeight: 500 }}>Approve</button>
                                  <button onClick={() => void handleReject(w)}  className="block w-full px-4 py-2 text-left hover:bg-[#F9FAFB]" style={{ color: C.error,   fontSize: 13, fontWeight: 500 }}>Reject</button>
                                </>
                              )}
                              {status === 'Approved' && (
                                <button onClick={() => void handleSuspend(w)} className="block w-full px-4 py-2 text-left hover:bg-[#F9FAFB]" style={{ color: C.error, fontSize: 13, fontWeight: 500 }}>Suspend</button>
                              )}
                              {status === 'Suspended' && (
                                <button onClick={() => void handleRestore(w)} className="block w-full px-4 py-2 text-left hover:bg-[#F9FAFB]" style={{ color: C.success, fontSize: 13, fontWeight: 500 }}>Restore</button>
                              )}
                              {status === 'Approved' && (
                                <button onClick={() => void handleToggleFeatured(w)} className="block w-full px-4 py-2 text-left hover:bg-[#F9FAFB]" style={{ color: C.warning, fontSize: 13, fontWeight: 500 }}>
                                  {w.isAdminFeatured ? 'Remove from Featured' : 'Feature Workshop'}
                                </button>
                              )}
                              <div className="mx-3 my-1 h-px" style={{ backgroundColor: C.borderLight }} />
                              <button onClick={() => { setMenuId(null); navigate(`/admin/workshops/${w.id}`); }} className="block w-full px-4 py-2 text-left hover:bg-[#F9FAFB]" style={{ color: C.textSecond, fontSize: 13 }}>View</button>
                            </div>
                          )}
                        </div>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          )}

          {!isError && !isLoading && (
            <TablePagination page={page} totalPages={totalPages} totalItems={totalCount} pageSize={PAGE_SIZE} onPage={setPage} />
          )}
        </AdminCard>
      </div>

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
