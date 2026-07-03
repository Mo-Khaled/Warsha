import { Wrench } from 'lucide-react';
import { AdminTopbar }  from '@/components/layout/AdminTopbar';
import { AdminCard }    from '@/components/ui/AdminCard';
import { BtnPrimary }   from '@/components/ui/BtnPrimary';
import { BtnSecondary } from '@/components/ui/BtnSecondary';
import { EmptyState }   from '@/components/ui/EmptyState';
import { Skeleton }     from '@/components/ui/Skeleton';
import { ToastStack }   from '@/components/ui/ToastStack';
import { useToast }     from '@/hooks/useToast';
import { usePendingUpdates, useApprovePendingUpdate, useRejectPendingUpdate } from '@/hooks/usePendingUpdates';
import { formatDate }   from '@/lib/utils';
import { C, TH }        from '@/components/ui/tokens';

// ─── Skeleton card ────────────────────────────────────────────────────────────

function SkeletonCard() {
  return (
    <AdminCard className="p-5">
      <div className="flex items-start justify-between">
        <div><Skeleton w={180} h={16} /><Skeleton w={120} h={12} className="mt-1.5" /></div>
        <Skeleton w={100} h={11} />
      </div>
      <div className="mt-4 overflow-hidden rounded-xl border" style={{ borderColor: C.border }}>
        <div className="px-4 py-3"><Skeleton w="100%" h={11} /></div>
        <div className="px-4 py-3 border-t" style={{ borderColor: C.borderLight }}><Skeleton w="80%" h={11} /></div>
        <div className="px-4 py-3 border-t" style={{ borderColor: C.borderLight }}><Skeleton w="90%" h={11} /></div>
      </div>
    </AdminCard>
  );
}

// ─── Component ────────────────────────────────────────────────────────────────

export function PendingUpdatesPage() {
  const [toasts, toast, dismiss]    = useToast();
  const { data, isLoading, isError, refetch } = usePendingUpdates();
  const approveUpdate = useApprovePendingUpdate();
  const rejectUpdate  = useRejectPendingUpdate();

  const updates = data ?? [];

  async function handleApprove(id: string, workshopName: string, field: string) {
    try {
      await approveUpdate.mutateAsync(id);
      toast('success', `"${field}" change for ${workshopName} approved.`);
    } catch { toast('error', 'Failed to approve. Please try again.'); }
  }

  async function handleReject(id: string, workshopName: string, field: string) {
    try {
      await rejectUpdate.mutateAsync(id);
      toast('warning', `"${field}" change for ${workshopName} rejected.`);
    } catch { toast('error', 'Failed to reject. Please try again.'); }
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar
        title="Pending Updates"
        breadcrumb="Workshops  ›  Pending Updates"
        action={
          isLoading ? undefined : (
            <span style={{ color: C.textSecond, fontSize: 14 }}>
              {updates.length} pending
            </span>
          )
        }
      />

      <div className="flex-1 overflow-y-auto p-8">

        {/* Error */}
        {isError && (
          <AdminCard className="p-5">
            <div className="flex items-center justify-between">
              <span style={{ color: C.error, fontSize: 14 }}>Failed to load pending updates.</span>
              <button onClick={() => void refetch()} className="rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>Retry</button>
            </div>
          </AdminCard>
        )}

        {/* Loading */}
        {isLoading && (
          <div className="flex flex-col gap-4">
            {Array.from({ length: 3 }).map((_, i) => <SkeletonCard key={i} />)}
          </div>
        )}

        {/* Empty */}
        {!isLoading && !isError && updates.length === 0 && (
          <AdminCard>
            <EmptyState
              icon={<Wrench size={28} color={C.textMuted} strokeWidth={2} />}
              heading="No pending updates"
              body="All workshop update requests have been reviewed."
            />
          </AdminCard>
        )}

        {/* Cards */}
        {!isLoading && !isError && (
          <div className="flex flex-col gap-4">
            {updates.map((u) => (
              <AdminCard key={u.id}>
                <div className="p-5">
                  {/* Header */}
                  <div className="flex items-start justify-between">
                    <div>
                      <div style={{ color: C.text, fontSize: 16, fontWeight: 600 }}>{u.workshopName}</div>
                      <div style={{ color: C.textMuted, fontSize: 13, marginTop: 2 }}>
                        Requested {formatDate(u.createdAt)}
                      </div>
                    </div>
                    <span
                      className="rounded-md px-2.5 py-1"
                      style={{ backgroundColor: '#FFFBEB', color: C.warning, fontSize: 12, fontWeight: 600 }}
                    >
                      Pending
                    </span>
                  </div>

                  {/* Diff table */}
                  <div className="mt-4 overflow-hidden rounded-xl border" style={{ borderColor: C.border }}>
                    <table className="w-full">
                      <thead>
                        <tr style={{ backgroundColor: '#F9FAFB' }}>
                          <th className="px-4 py-2.5" style={{ ...TH, width: '25%' }}>Field</th>
                          <th className="px-4 py-2.5" style={{ ...TH, width: '37.5%' }}>Current Value</th>
                          <th className="px-4 py-2.5" style={{ ...TH, width: '37.5%' }}>Requested Change</th>
                        </tr>
                      </thead>
                      <tbody>
                        <tr>
                          <td className="px-4 py-3 border-t" style={{ borderColor: C.borderLight, color: C.textSecond, fontSize: 13 }}>
                            {u.fieldName}
                          </td>
                          <td className="px-4 py-3 border-t" style={{ borderColor: C.borderLight, color: C.textSecond, fontSize: 13 }}>
                            {u.oldValue ?? '—'}
                          </td>
                          <td className="px-4 py-3 border-t" style={{ borderColor: C.borderLight, color: C.text, fontSize: 13, fontWeight: 500 }}>
                            {u.newValue ?? '—'}
                          </td>
                        </tr>
                      </tbody>
                    </table>
                  </div>

                  {/* Actions */}
                  <div className="mt-4 flex gap-3">
                    <BtnPrimary
                      onClick={() => void handleApprove(u.id, u.workshopName, u.fieldName)}
                      style={{ backgroundColor: C.success }}
                    >
                      Approve
                    </BtnPrimary>
                    <BtnSecondary onClick={() => void handleReject(u.id, u.workshopName, u.fieldName)}>
                      Reject
                    </BtnSecondary>
                  </div>
                </div>
              </AdminCard>
            ))}
          </div>
        )}
      </div>

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
