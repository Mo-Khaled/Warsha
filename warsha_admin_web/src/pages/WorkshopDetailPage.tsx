import { useState } from 'react';
import { useParams, useNavigate } from 'react-router';
import { MapPin, Phone, Calendar, CheckCircle2, Wrench, ArrowLeft, Star, ExternalLink } from 'lucide-react';
import { AdminTopbar }    from '@/components/layout/AdminTopbar';
import { AdminCard }      from '@/components/ui/AdminCard';
import { BtnPrimary }     from '@/components/ui/BtnPrimary';
import { BtnSecondary }   from '@/components/ui/BtnSecondary';
import { Skeleton }       from '@/components/ui/Skeleton';
import { ToastStack }     from '@/components/ui/ToastStack';
import { WorkshopStatusBadge } from '@/components/badges/WorkshopStatusBadge';
import { useToast }       from '@/hooks/useToast';
import { useWorkshop, useWorkshopWorkingHours, useApproveWorkshop, useRejectWorkshop, useRequestWorkshopChanges, useSuspendWorkshop, useRestoreWorkshop, useToggleFeaturedWorkshop } from '@/hooks/useWorkshops';
import { formatDate }     from '@/lib/utils';
import { mapWorkshopStatus } from '@/lib/workshopStatus';
import { C }              from '@/components/ui/tokens';

// ─── Helpers ──────────────────────────────────────────────────────────────────

const DAY_NAMES = ['Sunday', 'Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday'];

function fmt12(time: string | null): string {
  if (!time) return '—';
  const [h, m] = time.split(':').map(Number);
  const suffix = h >= 12 ? 'PM' : 'AM';
  const h12    = h % 12 || 12;
  return `${h12}:${String(m).padStart(2, '0')} ${suffix}`;
}

function getInitials(name: string) {
  return name.split(' ').map((n) => n[0]).slice(0, 2).join('').toUpperCase();
}

// ─── Component ────────────────────────────────────────────────────────────────

export function WorkshopDetailPage() {
  const { id } = useParams<{ id: string }>();
  const navigate = useNavigate();
  const [rejecting,  setRejecting]  = useState(false);
  const [rejectNote, setRejectNote] = useState('');
  const [requestingChanges, setRequestingChanges] = useState(false);
  const [changesNote, setChangesNote] = useState('');
  const [toasts, toast, dismiss]    = useToast();

  const workshopQ = useWorkshop(id ?? '');
  const hoursQ    = useWorkshopWorkingHours(id ?? '');
  const approve   = useApproveWorkshop();
  const reject    = useRejectWorkshop();
  const requestChanges = useRequestWorkshopChanges();
  const suspend   = useSuspendWorkshop();
  const restore   = useRestoreWorkshop();
  const toggleFeatured = useToggleFeaturedWorkshop();

  const w      = workshopQ.data;
  const status = w ? mapWorkshopStatus(w.approvalStatus) : 'Pending';

  async function handleApprove() {
    if (!w) return;
    try { await approve.mutateAsync(w.id); toast('success', `${w.name} has been approved.`); }
    catch { toast('error', 'Failed to approve. Please try again.'); }
  }

  async function handleConfirmReject() {
    if (!w) return;
    try {
      await reject.mutateAsync({ id: w.id, notes: rejectNote || undefined });
      toast('warning', `${w.name} has been rejected.`);
    } catch { toast('error', 'Failed to reject. Please try again.'); }
    setRejecting(false);
    setRejectNote('');
  }

  async function handleConfirmRequestChanges() {
    if (!w || !changesNote.trim()) return;
    try {
      await requestChanges.mutateAsync({ id: w.id, notes: changesNote.trim() });
      toast('warning', `Changes requested for ${w.name}.`);
    } catch { toast('error', 'Failed to request changes. Please try again.'); }
    setRequestingChanges(false);
    setChangesNote('');
  }

  async function handleSuspend() {
    if (!w) return;
    try { await suspend.mutateAsync(w.id); toast('warning', `${w.name} has been suspended.`); }
    catch { toast('error', 'Action failed. Please try again.'); }
  }

  async function handleRestore() {
    if (!w) return;
    try { await restore.mutateAsync(w.id); toast('success', `${w.name} has been restored.`); }
    catch { toast('error', 'Action failed. Please try again.'); }
  }

  async function handleToggleFeatured() {
    if (!w) return;
    try {
      const result = await toggleFeatured.mutateAsync(w.id);
      toast('success', `${w.name} is ${result.isAdminFeatured ? 'now' : 'no longer'} featured.`);
    } catch { toast('error', 'Action failed. Please try again.'); }
  }

  // ─── Loading ────────────────────────────────────────────────────────────────

  if (workshopQ.isLoading) {
    return (
      <div className="flex h-full flex-col">
        <AdminTopbar title="Workshop Review" />
        <div className="flex-1 overflow-y-auto p-8">
          <div className="grid grid-cols-1 gap-6 lg:grid-cols-[1fr_380px]">
            <AdminCard><div className="p-6"><Skeleton w="60%" h={28} /><Skeleton w="90%" h={14} className="mt-3" /><Skeleton w="80%" h={14} className="mt-2" /></div></AdminCard>
            <AdminCard><div className="p-5"><Skeleton w={120} h={18} /><Skeleton w={56} h={56} className="mt-4 rounded-full" /></div></AdminCard>
          </div>
        </div>
      </div>
    );
  }

  if (workshopQ.isError || !w) {
    return (
      <div className="flex h-full flex-col">
        <AdminTopbar title="Workshop Review" />
        <div className="flex-1 flex flex-col items-center justify-center gap-4">
          <p style={{ color: C.error, fontSize: 15 }}>Failed to load workshop.</p>
          <button onClick={() => void workshopQ.refetch()} className="rounded-md px-4 py-2 hover:bg-[#EFF4FF]" style={{ color: C.accent, fontSize: 14, fontWeight: 600 }}>Retry</button>
          <button onClick={() => navigate('/admin/workshops')} className="flex items-center gap-1.5" style={{ color: C.textSecond, fontSize: 13 }}>
            <ArrowLeft size={14} /> Back to Workshops
          </button>
        </div>
      </div>
    );
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar title="Workshop Review" breadcrumb={`Workshops  ›  ${w.name}`} />

      <div className="flex-1 overflow-y-auto p-8">
        <div className="grid grid-cols-1 gap-6 lg:grid-cols-[1fr_380px]">

          {/* ── Left ── */}
          <AdminCard>
            {w.photos.length > 0 ? (
              <div className="flex h-50 w-full gap-1 overflow-x-auto rounded-t-xl">
                {w.photos.map((url) => (
                  <img
                    key={url}
                    src={url}
                    alt={w.name}
                    className="h-full w-auto shrink-0 object-cover first:rounded-tl-xl last:rounded-tr-xl"
                  />
                ))}
              </div>
            ) : (
              <div className="flex h-50 w-full items-center justify-center rounded-t-xl" style={{ backgroundColor: '#E5E7EB' }}>
                <Wrench size={48} color={C.textMuted} strokeWidth={1.5} />
              </div>
            )}

            <div className="p-6">
              <div className="flex items-center gap-3">
                <h2 style={{ color: C.text, fontSize: 22, fontWeight: 700 }}>{w.name}</h2>
                <WorkshopStatusBadge status={status} />
              </div>

              {w.description && (
                <p className="mt-3" style={{ color: C.textSecond, fontSize: 14, lineHeight: 1.65 }}>{w.description}</p>
              )}

              {(status === 'Rejected' || status === 'Suspended') && w.latestApprovalNotes && (
                <div className="mt-3 rounded-lg px-3 py-2.5" style={{ backgroundColor: C.errorBg }}>
                  <p style={{ color: C.error, fontSize: 12, fontWeight: 600 }}>Reason for {status.toLowerCase()}</p>
                  <p style={{ color: C.error, fontSize: 13, marginTop: 2 }}>{w.latestApprovalNotes}</p>
                </div>
              )}

              {status === 'NeedsChanges' && w.latestApprovalNotes && (
                <div className="mt-3 rounded-lg px-3 py-2.5" style={{ backgroundColor: C.warningBg }}>
                  <p style={{ color: C.warning, fontSize: 12, fontWeight: 600 }}>Changes requested by admin</p>
                  <p style={{ color: C.warning, fontSize: 13, marginTop: 2 }}>{w.latestApprovalNotes}</p>
                </div>
              )}

              <div className="mt-5 grid grid-cols-2 gap-4">
                {[
                  { icon: MapPin,   label: 'Address',   value: [w.street, w.city].filter(Boolean).join(', ') || '—' },
                  { icon: Phone,    label: 'Phone',     value: w.phoneNumbers[0]?.number ?? '—' },
                  { icon: Calendar, label: 'Submitted', value: formatDate(w.createdAt) },
                ].map(({ icon: Icon, label, value }) => (
                  <div key={label} className="flex items-start gap-3">
                    <span className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full" style={{ backgroundColor: C.borderLight }}>
                      <Icon size={16} color={C.text} strokeWidth={2} />
                    </span>
                    <div>
                      <div style={{ color: C.textMuted, fontSize: 12 }}>{label}</div>
                      <div style={{ color: C.text, fontSize: 14, fontWeight: 500, marginTop: 1 }}>{value}</div>
                    </div>
                  </div>
                ))}
              </div>

              {w.mapsUrl && (
                <a
                  href={w.mapsUrl}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="mt-4 flex items-center gap-1.5"
                  style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}
                >
                  <MapPin size={14} strokeWidth={2} />
                  Open in Google Maps
                  <ExternalLink size={12} strokeWidth={2} />
                </a>
              )}

              {/* Services */}
              <h3 className="mt-6" style={{ color: C.text, fontSize: 16, fontWeight: 600 }}>Services Offered</h3>
              {w.services.length > 0 ? (
                <div className="mt-3 flex flex-wrap gap-2">
                  {w.services.map((s) => (
                    <span key={s} className="rounded-md border px-3 py-1.5" style={{ borderColor: C.border, color: C.textSecond, fontSize: 13 }}>{s}</span>
                  ))}
                </div>
              ) : (
                <p className="mt-2" style={{ color: C.textMuted, fontSize: 13 }}>No services listed.</p>
              )}

              {/* Brands */}
              <h3 className="mt-6" style={{ color: C.text, fontSize: 16, fontWeight: 600 }}>Brands</h3>
              {w.servesAllBrands ? (
                <p className="mt-2" style={{ color: C.textSecond, fontSize: 13 }}>General workshop — works with all car brands.</p>
              ) : w.brands.length > 0 ? (
                <div className="mt-3 flex flex-wrap gap-2">
                  {w.brands.map((b) => (
                    <span key={b} className="rounded-md border px-3 py-1.5" style={{ borderColor: C.border, color: C.textSecond, fontSize: 13 }}>{b}</span>
                  ))}
                </div>
              ) : (
                <p className="mt-2" style={{ color: C.textMuted, fontSize: 13 }}>No brands listed.</p>
              )}

              {/* Working hours */}
              <h3 className="mt-6" style={{ color: C.text, fontSize: 16, fontWeight: 600 }}>Working Hours</h3>
              {hoursQ.isLoading && <Skeleton w="100%" h={180} className="mt-3 rounded-xl" />}
              {!hoursQ.isLoading && (
                <div className="mt-3 overflow-hidden rounded-xl border" style={{ borderColor: C.border }}>
                  {(hoursQ.data ?? []).length === 0 && (
                    <div className="px-4 py-4" style={{ color: C.textMuted, fontSize: 13 }}>No working hours set.</div>
                  )}
                  {(hoursQ.data ?? []).map((h, i, arr) => (
                    <div
                      key={h.dayOfWeek}
                      className="flex items-center justify-between px-4 py-2.5"
                      style={i < arr.length - 1 ? { borderBottom: `1px solid ${C.borderLight}` } : undefined}
                    >
                      <span style={{ color: C.textSecond, fontSize: 13 }}>{DAY_NAMES[h.dayOfWeek] ?? `Day ${h.dayOfWeek}`}</span>
                      <span style={{ color: h.isClosed ? C.error : C.text, fontSize: 13, fontWeight: 500 }}>
                        {h.isClosed ? 'Closed' : `${fmt12(h.openTime)} – ${fmt12(h.closeTime)}`}
                      </span>
                    </div>
                  ))}
                </div>
              )}

              {/* Branches */}
              {w.branches.length > 0 && (
                <>
                  <h3 className="mt-6" style={{ color: C.text, fontSize: 16, fontWeight: 600 }}>Branches</h3>
                  <div className="mt-3 flex flex-col gap-2">
                    {w.branches.map((branch) => (
                      <div key={branch.id} className="flex items-start justify-between gap-3 rounded-xl border px-4 py-3" style={{ borderColor: C.border }}>
                        <div>
                          <div className="flex items-center gap-2">
                            <span style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{branch.name}</span>
                            {!branch.isActive && (
                              <span className="rounded-md px-2 py-0.5" style={{ backgroundColor: C.errorBg, color: C.error, fontSize: 11, fontWeight: 600 }}>Inactive</span>
                            )}
                          </div>
                          <div style={{ color: C.textSecond, fontSize: 13, marginTop: 2 }}>
                            {[branch.street, branch.city].filter(Boolean).join(', ') || 'No address set'}
                          </div>
                          {branch.phoneNumber && (
                            <div style={{ color: C.textMuted, fontSize: 12, marginTop: 2 }}>{branch.phoneNumber}</div>
                          )}
                        </div>
                        {branch.mapsUrl && (
                          <a
                            href={branch.mapsUrl}
                            target="_blank"
                            rel="noopener noreferrer"
                            className="flex shrink-0 items-center gap-1"
                            style={{ color: C.accent, fontSize: 12, fontWeight: 600 }}
                          >
                            <MapPin size={12} strokeWidth={2} />
                            Maps
                          </a>
                        )}
                      </div>
                    ))}
                  </div>
                </>
              )}
            </div>
          </AdminCard>

          {/* ── Right ── */}
          <div className="flex flex-col gap-5">

            {/* Owner */}
            <AdminCard>
              <div className="p-5">
                <h3 style={{ color: C.text, fontSize: 18, fontWeight: 600 }}>Owner Information</h3>
                <div className="mt-4 flex items-center gap-3">
                  <div className="flex h-14 w-14 shrink-0 items-center justify-center rounded-full" style={{ backgroundColor: '#22C55E' }}>
                    <span style={{ color: '#FFFFFF', fontSize: 18, fontWeight: 700 }}>{getInitials(w.ownerName)}</span>
                  </div>
                  <div>
                    <div style={{ color: C.text, fontSize: 17, fontWeight: 700 }}>{w.ownerName}</div>
                    <div style={{ color: C.textSecond, fontSize: 13, marginTop: 1 }}>Workshop Owner</div>
                  </div>
                </div>
                <div className="mt-4">
                  {[
                    ['Registered', formatDate(w.createdAt)],
                    ['Reviews',    `${w.reviewCount} total`],
                    ['Rating',     w.ratingAverage > 0 ? w.ratingAverage.toFixed(1) : '—'],
                  ].map(([k, v], i) => (
                    <div key={k} className="flex items-center justify-between py-2.5" style={i < 2 ? { borderBottom: `1px solid ${C.borderLight}` } : undefined}>
                      <span style={{ color: C.textSecond, fontSize: 13 }}>{k}</span>
                      <span style={{ color: C.text, fontSize: 13, fontWeight: 500 }}>{v}</span>
                    </div>
                  ))}
                </div>
              </div>
            </AdminCard>

            {/* Actions */}
            <AdminCard>
              <div className="p-5">
                <h3 style={{ color: C.text, fontSize: 18, fontWeight: 600 }}>Review Actions</h3>

                {status === 'Pending' && (
                  <>
                    <BtnPrimary onClick={() => void handleApprove()} style={{ marginTop: 16, width: '100%', justifyContent: 'center', backgroundColor: C.success }}>
                      <CheckCircle2 size={16} strokeWidth={2} />
                      Approve Workshop
                    </BtnPrimary>

                    {requestingChanges ? (
                      <div className="mt-3">
                        <textarea
                          value={changesNote}
                          onChange={(e) => setChangesNote(e.target.value)}
                          rows={3}
                          autoFocus
                          placeholder="Which fields need to change, and why…"
                          className="w-full resize-none rounded-lg border px-3 py-2.5 outline-none"
                          style={{ borderColor: C.border, color: C.text, fontSize: 14, lineHeight: 1.5 }}
                        />
                        <div className="mt-2 flex gap-2">
                          <BtnSecondary onClick={() => setRequestingChanges(false)} style={{ flex: 1, justifyContent: 'center' }}>Cancel</BtnSecondary>
                          <button
                            onClick={() => void handleConfirmRequestChanges()}
                            disabled={!changesNote.trim()}
                            className="flex flex-1 items-center justify-center rounded-lg py-2 disabled:opacity-50"
                            style={{ backgroundColor: C.warning, color: '#FFFFFF', fontSize: 14, fontWeight: 600, height: 40 }}
                          >
                            Send Request
                          </button>
                        </div>
                      </div>
                    ) : (
                      <button onClick={() => setRequestingChanges(true)} className="mt-3 flex h-10 w-full items-center justify-center rounded-lg border" style={{ borderColor: C.warning, color: C.warning, fontSize: 14, fontWeight: 600 }}>
                        Request Changes
                      </button>
                    )}

                    {rejecting ? (
                      <div className="mt-3">
                        <textarea
                          value={rejectNote}
                          onChange={(e) => setRejectNote(e.target.value)}
                          rows={3}
                          autoFocus
                          placeholder="Reason for rejection (optional)…"
                          className="w-full resize-none rounded-lg border px-3 py-2.5 outline-none"
                          style={{ borderColor: C.border, color: C.text, fontSize: 14, lineHeight: 1.5 }}
                        />
                        <div className="mt-2 flex gap-2">
                          <BtnSecondary onClick={() => setRejecting(false)} style={{ flex: 1, justifyContent: 'center' }}>Cancel</BtnSecondary>
                          <button onClick={() => void handleConfirmReject()} className="flex flex-1 items-center justify-center rounded-lg py-2" style={{ backgroundColor: C.error, color: '#FFFFFF', fontSize: 14, fontWeight: 600, height: 40 }}>
                            Confirm Reject
                          </button>
                        </div>
                      </div>
                    ) : (
                      <button onClick={() => setRejecting(true)} className="mt-3 flex h-10 w-full items-center justify-center rounded-lg border" style={{ borderColor: C.error, color: C.error, fontSize: 14, fontWeight: 600 }}>
                        Reject Workshop
                      </button>
                    )}
                  </>
                )}

                {status === 'Approved' && (
                  <>
                    <button
                      onClick={() => void handleToggleFeatured()}
                      className="mt-4 flex h-10 w-full items-center justify-center gap-2 rounded-lg border"
                      style={{ borderColor: C.warning, color: C.warning, fontSize: 14, fontWeight: 600 }}
                    >
                      <Star size={15} fill={w.isAdminFeatured ? C.warning : 'none'} strokeWidth={2} />
                      {w.isAdminFeatured ? 'Remove from Featured' : 'Feature Workshop'}
                    </button>
                    <button onClick={() => void handleSuspend()} className="mt-3 flex h-10 w-full items-center justify-center rounded-lg border" style={{ borderColor: C.error, color: C.error, fontSize: 14, fontWeight: 600 }}>
                      Suspend Workshop
                    </button>
                  </>
                )}

                {status === 'Suspended' && (
                  <BtnPrimary onClick={() => void handleRestore()} style={{ marginTop: 16, width: '100%', justifyContent: 'center', backgroundColor: C.success }}>
                    Restore Workshop
                  </BtnPrimary>
                )}

                <div className="mt-4 flex items-start gap-2 rounded-lg px-3 py-2.5" style={{ backgroundColor: C.accentBg }}>
                  <CheckCircle2 size={14} color={C.accent} strokeWidth={2} className="mt-0.5 shrink-0" />
                  <span style={{ color: '#1E40AF', fontSize: 12, lineHeight: 1.45 }}>
                    Approved workshops become visible to all customers immediately.
                  </span>
                </div>
              </div>
            </AdminCard>

          </div>
        </div>
      </div>

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
