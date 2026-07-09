import { useState } from 'react';
import { LifeBuoy, MessageSquare } from 'lucide-react';
import { AdminTopbar }    from '@/components/layout/AdminTopbar';
import { AdminCard }      from '@/components/ui/AdminCard';
import { FilterRow }      from '@/components/ui/FilterRow';
import { FilterSelect }   from '@/components/ui/FilterSelect';
import { TablePagination } from '@/components/ui/TablePagination';
import { EmptyState }     from '@/components/ui/EmptyState';
import { Skeleton }       from '@/components/ui/Skeleton';
import { FormModal }      from '@/components/ui/FormModal';
import { BtnPrimary }     from '@/components/ui/BtnPrimary';
import { BtnSecondary }   from '@/components/ui/BtnSecondary';
import { ToastStack }     from '@/components/ui/ToastStack';
import { useToast }       from '@/hooks/useToast';
import { useSupportTickets, useResolveSupportTicket } from '@/hooks/useSupportTickets';
import type { SupportTicket } from '@/api/supportTickets';
import { C, TH }          from '@/components/ui/tokens';
import { formatDate, relDate } from '@/lib/utils';

const PAGE_SIZE = 10;

const STATUS_OPTIONS = [
  { label: 'Open',        value: 'OPEN' },
  { label: 'In Progress', value: 'IN_PROGRESS' },
  { label: 'Resolved',    value: 'RESOLVED' },
  { label: 'Closed',      value: 'CLOSED' },
];

const STATUS_STYLES: Record<string, { bg: string; color: string }> = {
  OPEN:        { bg: C.warningBg, color: C.warning },
  IN_PROGRESS: { bg: C.accentBg,  color: C.accent  },
  RESOLVED:    { bg: C.successBg, color: C.success },
  CLOSED:      { bg: C.borderLight, color: C.textMuted },
};

function StatusBadge({ status }: { status: string }) {
  const style = STATUS_STYLES[status] ?? STATUS_STYLES.CLOSED;
  return (
    <span
      className="rounded-md px-2.5 py-1"
      style={{ backgroundColor: style.bg, color: style.color, fontSize: 12, fontWeight: 600 }}
    >
      {status.replace('_', ' ')}
    </span>
  );
}

// ─── Respond modal ────────────────────────────────────────────────────────────

function RespondModal({ ticket, onClose, onSubmitted }: {
  ticket:      SupportTicket;
  onClose:     () => void;
  onSubmitted: (status: string) => void;
}) {
  const [status, setStatus] = useState(ticket.status === 'OPEN' ? 'IN_PROGRESS' : ticket.status);
  const [response, setResponse] = useState(ticket.adminResponse ?? '');
  const resolve = useResolveSupportTicket();

  async function handleSubmit() {
    await resolve.mutateAsync({ id: ticket.id, status, adminResponse: response || undefined });
    onSubmitted(status);
  }

  return (
    <FormModal
      title={ticket.subject}
      onClose={onClose}
      width={560}
      footer={
        <>
          <BtnSecondary onClick={onClose}>Cancel</BtnSecondary>
          <BtnPrimary onClick={() => void handleSubmit()} disabled={resolve.isPending}>
            {resolve.isPending ? 'Saving…' : 'Save'}
          </BtnPrimary>
        </>
      }
    >
      <div className="rounded-xl border p-4" style={{ borderColor: C.border }}>
        <div className="flex items-center justify-between">
          <span style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{ticket.userName}</span>
          <span style={{ color: C.textMuted, fontSize: 12 }}>{ticket.userEmail}</span>
        </div>
        <p style={{ color: C.textMuted, fontSize: 11, marginTop: 8, textTransform: 'uppercase', letterSpacing: '0.05em' }}>
          {ticket.category} · {formatDate(ticket.createdAt)}
        </p>
        <p style={{ color: C.text, fontSize: 13, lineHeight: 1.6, marginTop: 8 }}>{ticket.message}</p>
      </div>

      <div className="mt-4">
        <label style={{ color: C.textSecond, fontSize: 12, fontWeight: 600 }}>Status</label>
        <div className="mt-1.5">
          <FilterSelect value={status} onChange={setStatus} options={STATUS_OPTIONS} placeholder="Status" width={200} />
        </div>
      </div>

      <div className="mt-4">
        <label style={{ color: C.textSecond, fontSize: 12, fontWeight: 600 }}>Response to user</label>
        <textarea
          value={response}
          onChange={(e) => setResponse(e.target.value)}
          rows={4}
          className="mt-1.5 w-full rounded-lg border p-3 outline-none"
          style={{ borderColor: C.border, color: C.text, fontSize: 13 }}
          placeholder="Write a reply the user will receive by email…"
        />
      </div>
    </FormModal>
  );
}

// ─── Main page ────────────────────────────────────────────────────────────────

export function SupportTicketsPage() {
  const [status, setStatus] = useState('');
  const [page, setPage] = useState(1);
  const [responding, setResponding] = useState<SupportTicket | null>(null);
  const [toasts, toast, dismiss] = useToast();

  const { data, isLoading, isError, refetch } = useSupportTickets(page, status, PAGE_SIZE);
  const tickets = data?.tickets ?? [];
  const totalCount = data?.totalCount ?? 0;
  const totalPages = Math.max(1, Math.ceil(totalCount / PAGE_SIZE));

  function handleSubmitted(newStatus: string) {
    setResponding(null);
    toast('success', `Ticket marked as ${newStatus.replace('_', ' ').toLowerCase()}.`);
  }

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar title="Support Tickets" />

      <div className="flex-1 overflow-y-auto p-8">
        <p style={{ color: C.textSecond, fontSize: 14 }}>
          Review and respond to Contact Us / Report a Problem submissions from customers and workshop owners.
        </p>

        <FilterRow
          right={
            <span style={{ color: C.textMuted, fontSize: 13 }}>
              {isLoading ? '' : `${totalCount} ticket${totalCount !== 1 ? 's' : ''}`}
            </span>
          }
        >
          <FilterSelect
            value={status}
            onChange={(v) => { setStatus(v); setPage(1); }}
            placeholder="All Statuses"
            width={170}
            options={STATUS_OPTIONS}
          />
        </FilterRow>

        <AdminCard className="mt-5">
          {isError && (
            <div className="flex items-center justify-between px-5 py-5">
              <span style={{ color: C.error, fontSize: 14 }}>Failed to load support tickets.</span>
              <button onClick={() => void refetch()} className="rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>Retry</button>
            </div>
          )}

          {!isError && (
            <table className="w-full">
              <thead>
                <tr style={{ backgroundColor: '#F9FAFB' }}>
                  <th className="px-5 py-3" style={{ ...TH, width: '20%' }}>User</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '13%' }}>Category</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '32%' }}>Subject</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '13%' }}>Status</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '12%' }}>Submitted</th>
                  <th className="px-5 py-3" style={{ ...TH, width: '10%', textAlign: 'right' as const }}>Actions</th>
                </tr>
              </thead>
              <tbody>
                {isLoading && Array.from({ length: PAGE_SIZE }).map((_, i) => (
                  <tr key={i} style={{ borderTop: `1px solid ${C.border}`, height: 60 }}>
                    {[160, 90, 220, 90, 90, 70].map((w, j) => (
                      <td key={j} className="px-4 py-3"><Skeleton w={w} /></td>
                    ))}
                  </tr>
                ))}

                {!isLoading && tickets.length === 0 && (
                  <tr>
                    <td colSpan={6}>
                      <EmptyState
                        icon={<LifeBuoy size={28} color={C.textMuted} strokeWidth={2} />}
                        heading="No support tickets"
                        body="Contact Us submissions from the mobile app will appear here."
                      />
                    </td>
                  </tr>
                )}

                {!isLoading && tickets.map((t) => (
                  <tr key={t.id} className="border-t hover:bg-[#F9FAFB]" style={{ borderColor: C.border }}>
                    <td className="px-5 py-3">
                      <div style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{t.userName}</div>
                      <div style={{ color: C.textMuted, fontSize: 12 }}>{t.userEmail}</div>
                    </td>
                    <td className="px-3 py-3" style={{ color: C.textSecond, fontSize: 13 }}>{t.category}</td>
                    <td className="px-3 py-3" style={{ maxWidth: 0 }}>
                      <p
                        style={{
                          color: C.text, fontSize: 13, fontWeight: 500,
                          overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap',
                        }}
                      >
                        {t.subject}
                      </p>
                    </td>
                    <td className="px-3 py-3"><StatusBadge status={t.status} /></td>
                    <td className="px-3 py-3" title={formatDate(t.createdAt)}>
                      <span style={{ color: C.textSecond, fontSize: 13 }}>{relDate(t.createdAt)}</span>
                    </td>
                    <td className="px-5 py-3 text-right">
                      <button
                        onClick={() => setResponding(t)}
                        className="flex h-8 items-center gap-1.5 rounded-md px-2.5 hover:bg-[#EFF4FF]"
                        style={{ color: C.accent, fontSize: 12, fontWeight: 600 }}
                      >
                        <MessageSquare size={13} strokeWidth={2} /> Respond
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          )}

          {!isError && !isLoading && (
            <TablePagination page={page} totalPages={totalPages} totalItems={totalCount} pageSize={PAGE_SIZE} onPage={setPage} />
          )}
        </AdminCard>
      </div>

      {responding && (
        <RespondModal
          ticket={responding}
          onClose={() => setResponding(null)}
          onSubmitted={handleSubmitted}
        />
      )}

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
