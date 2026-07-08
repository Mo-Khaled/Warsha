import { useState, useMemo } from 'react';
import {
  Star, Eye, Trash2,
  ArrowUpDown, ChevronUp, ChevronDown,
  MessageSquare, Building2, ShieldCheck,
} from 'lucide-react';
import { AdminTopbar }     from '@/components/layout/AdminTopbar';
import { AdminCard }        from '@/components/ui/AdminCard';
import { BtnSecondary }     from '@/components/ui/BtnSecondary';
import { SearchInput }      from '@/components/ui/SearchInput';
import { FilterSelect }     from '@/components/ui/FilterSelect';
import { FilterRow }        from '@/components/ui/FilterRow';
import { TablePagination }  from '@/components/ui/TablePagination';
import { EmptyState }       from '@/components/ui/EmptyState';
import { Skeleton }         from '@/components/ui/Skeleton';
import { FormModal }        from '@/components/ui/FormModal';
import { ConfirmModal }     from '@/components/ui/ConfirmModal';
import { Stars }            from '@/components/ui/Stars';
import { ToastStack }       from '@/components/ui/ToastStack';
import { useToast }         from '@/hooks/useToast';
import { useAdminReviews, useDeleteReview } from '@/hooks/useReviews';
import type { AdminReview } from '@/api/reviews';
import { C, TH }            from '@/components/ui/tokens';
import { formatDate, relDate } from '@/lib/utils';

// ─── Types ────────────────────────────────────────────────────────────────────

type SortField = 'date' | 'rating' | 'customer' | 'workshop';
type SortDir   = 'asc'  | 'desc';
type DateRange = '' | '7d' | '30d' | '90d';

const PAGE_SIZE = 8;

// ─── Helpers ──────────────────────────────────────────────────────────────────

function withinRange(iso: string, r: DateRange): boolean {
  if (!r) return true;
  const days = ({ '7d': 7, '30d': 30, '90d': 90 } as Record<string, number>)[r];
  return (Date.now() - new Date(iso).getTime()) / 86_400_000 <= days;
}

function getInitials(name: string): string {
  return name.split(' ').map((n) => n[0]).slice(0, 2).join('').toUpperCase();
}

const AVATAR_COLORS = ['#2563EB', '#22C55E', '#F59E0B', '#7C3AED', '#EF4444', '#0EA5E9', '#EC4899', '#14B8A6', '#F97316', '#6366F1', '#84CC16', '#06B6D4'];

// ─── Private sub-components ───────────────────────────────────────────────────

function SortBtn({
  field, sortField, sortDir, onSort, children,
}: {
  field: SortField; sortField: SortField; sortDir: SortDir;
  onSort: (f: SortField) => void; children: React.ReactNode;
}) {
  const active = field === sortField;
  return (
    <button
      onClick={() => onSort(field)}
      className="inline-flex items-center gap-0.5"
      style={{ color: active ? C.accent : C.textSecond }}
    >
      {children}
      {active
        ? sortDir === 'asc'
          ? <ChevronUp   size={12} color={C.accent}  strokeWidth={2.5} className="ml-0.5" />
          : <ChevronDown size={12} color={C.accent}  strokeWidth={2.5} className="ml-0.5" />
        : <ArrowUpDown  size={11} color="#D1D5DB"    strokeWidth={2}   className="ml-0.5" />
      }
    </button>
  );
}

function Avatar({ name, index, rounded = 'full', size = 8 }: { name: string; index: number; rounded?: 'full' | 'lg'; size?: number }) {
  return (
    <div
      className={`flex shrink-0 items-center justify-center rounded-${rounded} object-cover`}
      style={{ width: size * 4, height: size * 4, backgroundColor: AVATAR_COLORS[index % AVATAR_COLORS.length] }}
    >
      <span style={{ color: '#FFFFFF', fontSize: size * 4 * 0.36, fontWeight: 700 }}>
        {getInitials(name)}
      </span>
    </div>
  );
}

// ─── View Review modal ────────────────────────────────────────────────────────

function ViewReviewModal({ review, index, onClose, onDelete }: {
  review:   AdminReview;
  index:    number;
  onClose:  () => void;
  onDelete: (r: AdminReview) => void;
}) {
  return (
    <FormModal
      title="Review Details"
      onClose={onClose}
      width={640}
      footer={
        <button
          onClick={() => { onDelete(review); onClose(); }}
          className="flex items-center gap-2 rounded-lg border px-4 py-2"
          style={{ borderColor: C.error, color: C.error, fontSize: 14, fontWeight: 600, height: 40 }}
        >
          <Trash2 size={14} strokeWidth={2} /> Delete Review
        </button>
      }
    >
      {/* Customer + Workshop info cards */}
      <div className="grid grid-cols-2 gap-4">
        <div className="rounded-xl border p-4" style={{ borderColor: C.border }}>
          <p style={{ color: C.textMuted, fontSize: 11, fontWeight: 600, textTransform: 'uppercase', letterSpacing: '0.05em' }}>
            Customer
          </p>
          <div className="mt-2.5 flex items-center gap-3">
            <Avatar name={review.customerName} index={index} rounded="full" size={9} />
            <div>
              <div style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{review.customerName}</div>
            </div>
          </div>
        </div>

        <div className="rounded-xl border p-4" style={{ borderColor: C.border }}>
          <p style={{ color: C.textMuted, fontSize: 11, fontWeight: 600, textTransform: 'uppercase', letterSpacing: '0.05em' }}>
            Workshop
          </p>
          <div className="mt-2.5 flex items-center gap-3">
            <div
              className="flex h-9 w-9 shrink-0 items-center justify-center rounded-lg"
              style={{ backgroundColor: C.accentBg }}
            >
              <Building2 size={18} color={C.accent} strokeWidth={2} />
            </div>
            <div>
              <div style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{review.workshopName}</div>
            </div>
          </div>
        </div>
      </div>

      {/* Rating + date */}
      <div className="mt-4 flex items-center gap-3">
        <Stars rating={review.rating} size={16} />
        <span style={{ color: C.text, fontSize: 14, fontWeight: 700 }}>{review.rating}.0</span>
        <span style={{ color: C.textMuted }}>·</span>
        <span style={{ color: C.textSecond, fontSize: 13 }}>{formatDate(review.createdAt)}</span>
      </div>

      {/* Review text */}
      <div className="mt-4 rounded-xl p-4" style={{ backgroundColor: '#F8F9FA' }}>
        <p style={{ color: C.text, fontSize: 14, lineHeight: 1.65 }}>{review.comment ?? '—'}</p>
      </div>

      {/* Workshop reply */}
      {review.reply && (
        <div
          className="mt-4 rounded-r-xl py-3 pl-4 pr-4"
          style={{ backgroundColor: '#F8F9FA', borderLeft: `3px solid ${C.accent}` }}
        >
          <div className="mb-1.5 flex items-center gap-2">
            <Building2 size={13} color={C.accent} strokeWidth={2} />
            <span style={{ color: C.accent, fontSize: 12, fontWeight: 700 }}>Workshop Reply</span>
            <span style={{ color: C.textMuted, fontSize: 11 }}>· {formatDate(review.reply.createdAt)}</span>
          </div>
          <p style={{ color: C.textSecond, fontSize: 13, lineHeight: 1.5 }}>{review.reply.content}</p>
        </div>
      )}
    </FormModal>
  );
}

// ─── Main page ────────────────────────────────────────────────────────────────

export function ReviewsPage() {
  const [search,    setSearch]    = useState('');
  const [ratingF,   setRatingF]   = useState('');
  const [dateF,     setDateF]     = useState<DateRange>('');
  const [sortField, setSortField] = useState<SortField>('date');
  const [sortDir,   setSortDir]   = useState<SortDir>('desc');
  const [page,      setPage]      = useState(1);
  const [viewing,   setViewing]   = useState<{ review: AdminReview; index: number } | null>(null);
  const [confirm,   setConfirm]   = useState<AdminReview | null>(null);
  const [toasts, toast, dismiss]  = useToast();

  const ratingNum = ratingF ? parseInt(ratingF) : undefined;
  const { data, isLoading, isError, refetch } = useAdminReviews(page, undefined, ratingNum, ratingNum, PAGE_SIZE);
  const deleteReview = useDeleteReview();

  const reviews    = data?.reviews    ?? [];
  const totalCount = data?.totalCount ?? 0;

  function toggleSort(f: SortField) {
    if (sortField === f) setSortDir((d) => (d === 'asc' ? 'desc' : 'asc'));
    else { setSortField(f); setSortDir('asc'); }
  }

  function ariaSort(f: SortField): 'ascending' | 'descending' | 'none' {
    if (sortField !== f) return 'none';
    return sortDir === 'asc' ? 'ascending' : 'descending';
  }

  // ── Summary stats ─────────────────────────────────────────────────────────

  const stats = useMemo(() => {
    const avg = reviews.length
      ? (reviews.reduce((s, r) => s + r.rating, 0) / reviews.length).toFixed(1)
      : '0.0';
    const withReply = reviews.filter((r) => r.reply !== null).length;
    const lowRating = reviews.filter((r) => r.rating <= 2).length;
    return { avg, withReply, lowRating };
  }, [reviews]);

  // ── Filtered + sorted list ───────────────────────────────────────────────

  const filtered = useMemo(() => {
    const list = reviews.filter((r) => {
      const q = search.toLowerCase();
      return (
        (!q    || r.customerName.toLowerCase().includes(q) || r.workshopName.toLowerCase().includes(q) || (r.comment ?? '').toLowerCase().includes(q)) &&
        withinRange(r.createdAt, dateF)
      );
    });

    return [...list].sort((a, b) => {
      const val = (r: AdminReview): string | number => {
        if (sortField === 'date')     return r.createdAt;
        if (sortField === 'rating')   return r.rating;
        if (sortField === 'customer') return r.customerName;
        return r.workshopName;
      };
      const va = val(a), vb = val(b);
      const cmp = va < vb ? -1 : va > vb ? 1 : 0;
      return sortDir === 'asc' ? cmp : -cmp;
    });
  }, [reviews, search, dateF, sortField, sortDir]);

  const totalPages = Math.max(1, Math.ceil(totalCount / PAGE_SIZE));
  const hasFilters = !!(search || ratingF || dateF);

  function clearFilters() { setSearch(''); setRatingF(''); setDateF(''); setPage(1); }

  // ── Delete action ─────────────────────────────────────────────────────────

  async function handleDeleteConfirm() {
    if (!confirm) return;
    try {
      await deleteReview.mutateAsync(confirm.id);
      toast('success', `Review by "${confirm.customerName}" has been deleted.`);
    } catch {
      toast('error', 'Failed to delete review. Please try again.');
    }
    setConfirm(null);
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar title="Reviews Moderation" />

      <div className="flex-1 overflow-y-auto p-8">
        <p style={{ color: C.textSecond, fontSize: 14 }}>
          Monitor and moderate customer reviews across all workshops. Review flagged content and remove policy violations.
        </p>

        {/* ── Summary stat cards ── */}
        <div className="mt-5 grid grid-cols-4 gap-4">
          {[
            { label: 'Total Reviews',  value: totalCount,       icon: <MessageSquare size={17} color={C.accent}    strokeWidth={2} />,             bg: C.accentBg,    accent: false },
            { label: 'Low Rating (≤2)', value: stats.lowRating,  icon: <Star          size={17} color={C.error}     fill={C.error}  strokeWidth={0} />,             bg: C.errorBg,     accent: stats.lowRating > 0 },
            { label: 'With Reply',      value: stats.withReply,  icon: <MessageSquare size={17} color={C.textMuted} strokeWidth={2} />,             bg: C.borderLight, accent: false },
            { label: 'Page Avg',        value: `${stats.avg} ★`, icon: <Star          size={17} color={C.warning}   fill={C.warning} strokeWidth={0} />, bg: C.warningBg, accent: false },
          ].map((s) => (
            <AdminCard key={s.label}>
              <div className="flex items-center gap-3 p-4">
                <span
                  className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full"
                  style={{ backgroundColor: s.bg }}
                >
                  {s.icon}
                </span>
                <div>
                  {isLoading ? (
                    <Skeleton w={40} h={22} />
                  ) : (
                    <div style={{ color: s.accent ? C.error : C.text, fontSize: 22, fontWeight: 800, lineHeight: 1 }}>
                      {s.value}
                    </div>
                  )}
                  <div style={{ color: C.textSecond, fontSize: 12, marginTop: 2 }}>{s.label}</div>
                </div>
              </div>
            </AdminCard>
          ))}
        </div>

        {/* ── Filters ── */}
        <FilterRow
          right={
            <span style={{ color: C.textMuted, fontSize: 13 }}>
              {isLoading ? '' : `${totalCount} review${totalCount !== 1 ? 's' : ''}`}
            </span>
          }
        >
          <SearchInput
            value={search}
            onChange={(v) => { setSearch(v); setPage(1); }}
            placeholder="Search customer, workshop, content…"
            width={300}
          />
          <FilterSelect
            value={ratingF}
            onChange={(v) => { setRatingF(v); setPage(1); }}
            placeholder="All Ratings"
            width={145}
            options={['5', '4', '3', '2', '1'].map((v) => ({
              label: `${'★'.repeat(parseInt(v))} ${v} Star${v !== '1' ? 's' : ''}`,
              value: v,
            }))}
          />
          <FilterSelect
            value={dateF}
            onChange={(v) => { setDateF(v as DateRange); setPage(1); }}
            placeholder="All Time"
            width={150}
            options={[
              { label: 'Last 7 days',   value: '7d'  },
              { label: 'Last 30 days',  value: '30d' },
              { label: 'Last 3 months', value: '90d' },
            ]}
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

        {/* ── Table ── */}
        <AdminCard className="mt-5">

          {/* Error state */}
          {isError && (
            <div className="flex items-center justify-between px-5 py-5">
              <span style={{ color: C.error, fontSize: 14 }}>Failed to load reviews.</span>
              <button onClick={() => void refetch()} className="rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>Retry</button>
            </div>
          )}

          {!isError && (
            <table className="w-full">
              <thead>
                <tr style={{ backgroundColor: '#F9FAFB' }}>
                  <th scope="col" aria-sort={ariaSort('customer')} className="px-5 py-3" style={{ ...TH, width: '22%' }}>
                    <SortBtn field="customer" sortField={sortField} sortDir={sortDir} onSort={toggleSort}>Customer</SortBtn>
                  </th>
                  <th scope="col" aria-sort={ariaSort('workshop')} className="px-3 py-3" style={{ ...TH, width: '18%' }}>
                    <SortBtn field="workshop" sortField={sortField} sortDir={sortDir} onSort={toggleSort}>Workshop</SortBtn>
                  </th>
                  <th scope="col" aria-sort={ariaSort('rating')} className="px-3 py-3" style={{ ...TH, width: '10%' }}>
                    <SortBtn field="rating" sortField={sortField} sortDir={sortDir} onSort={toggleSort}>Rating</SortBtn>
                  </th>
                  <th scope="col" className="px-3 py-3" style={{ ...TH, width: '30%' }}>Review</th>
                  <th scope="col" aria-sort={ariaSort('date')} className="px-3 py-3" style={{ ...TH, width: '10%' }}>
                    <SortBtn field="date" sortField={sortField} sortDir={sortDir} onSort={toggleSort}>Date</SortBtn>
                  </th>
                  <th scope="col" className="px-5 py-3" style={{ ...TH, width: '10%', textAlign: 'right' as const }}>Actions</th>
                </tr>
              </thead>

              <tbody>
                {/* Skeleton */}
                {isLoading && Array.from({ length: PAGE_SIZE }).map((_, i) => (
                  <tr key={i} style={{ borderTop: `1px solid ${C.border}`, height: 64 }}>
                    {[180, 140, 80, 200, 90, 100].map((w, j) => (
                      <td key={j} className="px-4 py-3"><Skeleton w={w} /></td>
                    ))}
                  </tr>
                ))}

                {/* Empty states */}
                {!isLoading && filtered.length === 0 && (
                  <tr>
                    <td colSpan={6}>
                      {reviews.length === 0 ? (
                        <EmptyState
                          icon={<ShieldCheck size={28} color={C.textMuted} strokeWidth={2} />}
                          heading="No reviews yet"
                          body="Customer reviews will appear here once workshops receive bookings."
                        />
                      ) : (
                        <EmptyState
                          icon={<MessageSquare size={24} color={C.textMuted} strokeWidth={2} />}
                          heading="No reviews found"
                          body="Try adjusting your search or filters."
                          action={<BtnSecondary onClick={clearFilters}>Clear filters</BtnSecondary>}
                        />
                      )}
                    </td>
                  </tr>
                )}

                {/* Data rows */}
                {!isLoading && filtered.map((r, idx) => (
                  <tr
                    key={r.id}
                    className="border-t hover:bg-[#F9FAFB]"
                    style={{ borderColor: C.border }}
                  >
                    {/* Customer */}
                    <td className="px-5 py-3">
                      <div className="flex items-center gap-2.5">
                        <Avatar name={r.customerName} index={idx} rounded="full" size={8} />
                        <div style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{r.customerName}</div>
                      </div>
                    </td>

                    {/* Workshop */}
                    <td className="px-3 py-3">
                      <div style={{ color: C.text, fontSize: 13, fontWeight: 500 }}>{r.workshopName}</div>
                    </td>

                    {/* Rating */}
                    <td className="px-3 py-3">
                      <Stars rating={r.rating} size={12} />
                      <div style={{ color: C.textSecond, fontSize: 12, marginTop: 2 }}>{r.rating}.0 / 5.0</div>
                    </td>

                    {/* Review text (2-line truncate) */}
                    <td className="px-3 py-3" style={{ maxWidth: 0 }}>
                      <p
                        style={{
                          color:             C.text,
                          fontSize:          13,
                          lineHeight:        1.5,
                          display:           '-webkit-box',
                          WebkitLineClamp:   2,
                          WebkitBoxOrient:   'vertical',
                          overflow:          'hidden',
                        }}
                      >
                        {r.comment ?? '—'}
                      </p>
                      {r.reply && (
                        <span className="mt-1 flex items-center gap-1" style={{ color: C.accent, fontSize: 11 }}>
                          <MessageSquare size={11} strokeWidth={2} /> Has reply
                        </span>
                      )}
                    </td>

                    {/* Date */}
                    <td className="px-3 py-3" title={formatDate(r.createdAt)}>
                      <span style={{ color: C.textSecond, fontSize: 13 }}>{relDate(r.createdAt)}</span>
                    </td>

                    {/* Actions */}
                    <td className="px-5 py-3 text-right">
                      <div className="flex items-center justify-end gap-2">
                        <button
                          onClick={() => setViewing({ review: r, index: idx })}
                          className="flex h-8 items-center gap-1.5 rounded-md px-2.5 hover:bg-[#EFF4FF]"
                          style={{ color: C.accent, fontSize: 12, fontWeight: 600 }}
                          aria-label={`View review by ${r.customerName}`}
                        >
                          <Eye size={13} strokeWidth={2} /> View
                        </button>
                        <button
                          onClick={() => setConfirm(r)}
                          className="flex h-8 items-center gap-1.5 rounded-md px-2.5 hover:bg-[#FEF2F2]"
                          style={{ color: C.error, fontSize: 12, fontWeight: 600 }}
                          aria-label={`Delete review by ${r.customerName}`}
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

          {!isError && !isLoading && (
            <TablePagination
              page={page}
              totalPages={totalPages}
              totalItems={totalCount}
              pageSize={PAGE_SIZE}
              onPage={setPage}
            />
          )}
        </AdminCard>
      </div>

      {/* View modal */}
      {viewing && (
        <ViewReviewModal
          review={viewing.review}
          index={viewing.index}
          onClose={() => setViewing(null)}
          onDelete={(r) => { setViewing(null); setConfirm(r); }}
        />
      )}

      {/* Confirm delete modal */}
      {confirm && (
        <ConfirmModal
          icon={<Trash2 size={26} color={C.error} strokeWidth={2} />}
          iconBg={C.errorBg}
          heading="Delete Review?"
          body={`This will permanently delete the review by "${confirm.customerName}". The customer and workshop will not be notified.`}
          note="This action cannot be undone."
          confirmLabel="Delete Review"
          confirmColor={C.error}
          destructive
          onConfirm={() => void handleDeleteConfirm()}
          onClose={() => setConfirm(null)}
        />
      )}

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
