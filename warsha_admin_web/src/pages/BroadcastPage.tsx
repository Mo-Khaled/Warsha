import { useState, useRef } from 'react';
import { sendBroadcast } from '@/api/broadcast';
import type { Audience } from '@/api/broadcast';
import { useAudienceCounts } from '@/hooks/useBroadcast';
import {
  Bell, Users, User, Store, Info, AlertTriangle, Sparkles,
  Link2, CalendarClock, Zap, Send, Save, CheckCircle2, XCircle,
  RotateCcw, X, Trash2, Eye, EyeOff, ChevronRight,
} from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { AdminTopbar } from '@/components/layout/AdminTopbar';
import { AdminCard }   from '@/components/ui/AdminCard';
import { C }           from '@/components/ui/tokens';

// ─── Types ────────────────────────────────────────────────────────────────────

type NotifType     = 'informational' | 'warning' | 'promotional';
type SendMode      = 'immediate' | 'scheduled';
type HistoryStatus = 'sent' | 'draft' | 'scheduled' | 'failed';
type ModalState    = 'confirm' | 'sending' | 'success' | 'failure' | null;

interface HistoryItem {
  id:            string;
  type:          NotifType;
  audience:      Audience;
  title:         string;
  message:       string;
  status:        HistoryStatus;
  recipients?:   number;
  sentAt?:       string;
  scheduledFor?: string;
  failReason?:   string;
}

interface BroadcastForm {
  audience:      Audience;
  type:          NotifType;
  title:         string;
  message:       string;
  deepLink:      string;
  mode:          SendMode;
  scheduledDate: string;
  scheduledTime: string;
}

// ─── Constants ────────────────────────────────────────────────────────────────

const AUDIENCE_OPTS: { key: Audience; label: string; icon: LucideIcon }[] = [
  { key: 'all',       label: 'All Users',       icon: Users },
  { key: 'customers', label: 'Customers Only',  icon: User  },
  { key: 'owners',    label: 'Workshop Owners', icon: Store },
];

const TYPE_OPTS: { key: NotifType; label: string; desc: string; icon: LucideIcon; tint: string; bg: string }[] = [
  { key: 'informational', label: 'Informational', desc: 'General updates & news',     icon: Info,          tint: '#2563EB', bg: '#EFF4FF' },
  { key: 'warning',       label: 'Warning',       desc: 'Alerts & important notices', icon: AlertTriangle, tint: '#F59E0B', bg: '#FFFBEB' },
  { key: 'promotional',   label: 'Promotional',   desc: 'Offers & announcements',     icon: Sparkles,      tint: '#22C55E', bg: '#ECFDF3' },
];

const HISTORY_STATUS_CFG: Record<HistoryStatus, { label: string; color: string; bg: string }> = {
  sent:      { label: 'Sent',      color: '#22C55E', bg: '#ECFDF3' },
  draft:     { label: 'Draft',     color: '#F59E0B', bg: '#FFFBEB' },
  scheduled: { label: 'Scheduled', color: '#2563EB', bg: '#EFF4FF' },
  failed:    { label: 'Failed',    color: '#EF4444', bg: '#FEF2F2' },
};

const SEED_HISTORY: HistoryItem[] = [];

const EMPTY_FORM: BroadcastForm = {
  audience: 'all', type: 'informational',
  title: '', message: '', deepLink: '',
  mode: 'immediate', scheduledDate: '', scheduledTime: '09:00',
};

// ─── Helpers ──────────────────────────────────────────────────────────────────

function fmtDateTime(iso: string): string {
  return new Date(iso).toLocaleString('en-US', {
    month: 'short', day: 'numeric', year: 'numeric',
    hour: 'numeric', minute: '2-digit',
  });
}

// ─── Live preview ─────────────────────────────────────────────────────────────

function NotifPreview({ form }: { form: BroadcastForm }) {
  const typeCfg = TYPE_OPTS.find((t) => t.key === form.type)!;
  const Icon    = typeCfg.icon;
  const hasContent = form.title.trim() || form.message.trim();

  return (
    <div className="rounded-xl border p-4" style={{ borderColor: C.border, backgroundColor: '#FAFAFA' }}>
      {/* Phone shell */}
      <div className="mx-auto max-w-[300px] rounded-2xl bg-white p-4" style={{ boxShadow: '0 4px 20px rgba(0,0,0,0.10)' }}>
        {/* App bar */}
        <div className="mb-3 flex items-center gap-2">
          <div className="flex h-6 w-6 items-center justify-center rounded-md" style={{ backgroundColor: '#111111' }}>
            <span style={{ color: '#FFFFFF', fontSize: 10, fontWeight: 800 }}>W</span>
          </div>
          <span style={{ color: C.text, fontSize: 12, fontWeight: 600 }}>Warsha</span>
          <span className="ml-auto" style={{ color: C.textMuted, fontSize: 11 }}>Now</span>
        </div>
        {/* Type icon */}
        <div className="mb-3 flex h-9 w-9 items-center justify-center rounded-xl" style={{ backgroundColor: typeCfg.bg }}>
          <Icon size={18} color={typeCfg.tint} strokeWidth={2} />
        </div>
        {/* Content or skeleton */}
        {hasContent ? (
          <>
            <p style={{ color: C.text, fontSize: 13, fontWeight: 700, lineHeight: 1.3 }}>
              {form.title.trim() || '…'}
            </p>
            <p
              className="mt-1"
              style={{ color: C.textSecond, fontSize: 12, lineHeight: 1.5, display: '-webkit-box', WebkitLineClamp: 3, WebkitBoxOrient: 'vertical', overflow: 'hidden' }}
            >
              {form.message.trim() || '…'}
            </p>
          </>
        ) : (
          <div>
            <div className="h-3 w-3/4 animate-pulse rounded" style={{ backgroundColor: '#E5E7EB' }} />
            <div className="mt-2 h-2.5 w-full animate-pulse rounded" style={{ backgroundColor: '#F3F4F6' }} />
            <div className="mt-1.5 h-2.5 w-2/3 animate-pulse rounded" style={{ backgroundColor: '#F3F4F6' }} />
          </div>
        )}
        {form.deepLink && (
          <p className="mt-2" style={{ color: C.accent, fontSize: 11, fontWeight: 600 }}>View →</p>
        )}
      </div>
      <p className="mt-3 text-center" style={{ color: C.textMuted, fontSize: 11 }}>
        Also delivered as in-app notification
      </p>
    </div>
  );
}

// ─── History row ──────────────────────────────────────────────────────────────

function HistoryRow({ item, onView, onDelete, onRetry }: {
  item:     HistoryItem;
  onView:   () => void;
  onDelete: () => void;
  onRetry:  () => void;
}) {
  const st           = HISTORY_STATUS_CFG[item.status];
  const tc           = TYPE_OPTS.find((t) => t.key === item.type)!;
  const Icon         = tc.icon;
  const audienceLabel = AUDIENCE_OPTS.find((a) => a.key === item.audience)!.label;

  return (
    <div className="group border-t" style={{ borderColor: C.border }}>
      <div className="flex items-start gap-3 px-5 py-3.5">
        <span
          className="mt-0.5 flex h-8 w-8 shrink-0 items-center justify-center rounded-lg"
          style={{ backgroundColor: tc.bg }}
        >
          <Icon size={15} color={tc.tint} strokeWidth={2} />
        </span>
        <div className="min-w-0 flex-1">
          <div className="flex items-start justify-between gap-2">
            <p className="truncate" style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{item.title}</p>
            <span
              className="shrink-0 rounded-md px-2 py-0.5"
              style={{ backgroundColor: st.bg, color: st.color, fontSize: 11, fontWeight: 600 }}
            >
              {st.label}
            </span>
          </div>
          <div className="mt-0.5 flex flex-wrap items-center gap-2">
            <span style={{ color: C.textMuted, fontSize: 11 }}>{audienceLabel}</span>
            {item.recipients != null && (
              <><span style={{ color: C.border, fontSize: 11 }}>·</span><span style={{ color: C.textMuted, fontSize: 11 }}>{item.recipients.toLocaleString()} recipients</span></>
            )}
            {item.sentAt && (
              <><span style={{ color: C.border, fontSize: 11 }}>·</span><span style={{ color: C.textMuted, fontSize: 11 }}>{fmtDateTime(item.sentAt)}</span></>
            )}
            {item.scheduledFor && (
              <><span style={{ color: C.border, fontSize: 11 }}>·</span><CalendarClock size={11} color={C.accent} strokeWidth={2} /><span style={{ color: C.accent, fontSize: 11 }}>{fmtDateTime(item.scheduledFor)}</span></>
            )}
            {item.failReason && (
              <><span style={{ color: C.border, fontSize: 11 }}>·</span><span style={{ color: C.error, fontSize: 11 }}>{item.failReason}</span></>
            )}
          </div>
        </div>
        {/* Hover-reveal actions */}
        <div className="flex shrink-0 items-center gap-1 opacity-0 transition-opacity group-hover:opacity-100">
          <button onClick={onView} title="View" className="flex h-7 w-7 items-center justify-center rounded-md" style={{ backgroundColor: C.borderLight }}>
            <Eye size={13} color={C.textSecond} strokeWidth={2} />
          </button>
          {item.status === 'failed' && (
            <button onClick={onRetry} title="Retry" className="flex h-7 w-7 items-center justify-center rounded-md" style={{ backgroundColor: C.accentBg }}>
              <RotateCcw size={13} color={C.accent} strokeWidth={2} />
            </button>
          )}
          <button onClick={onDelete} title="Delete" className="flex h-7 w-7 items-center justify-center rounded-md" style={{ backgroundColor: C.errorBg }}>
            <Trash2 size={13} color={C.error} strokeWidth={2} />
          </button>
        </div>
      </div>
    </div>
  );
}

// ─── Send modal (4 states) ────────────────────────────────────────────────────

function SendModal({ state, form, count, onConfirm, onClose, onRetry }: {
  state:     ModalState;
  form:      BroadcastForm;
  count:     number;
  onConfirm: () => void;
  onClose:   () => void;
  onRetry:   () => void;
}) {
  if (!state) return null;

  const tc           = TYPE_OPTS.find((t) => t.key === form.type)!;
  const audienceLabel = AUDIENCE_OPTS.find((a) => a.key === form.audience)!.label;

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center"
      style={{ backgroundColor: 'rgba(0,0,0,0.5)' }}
      onClick={state === 'confirm' ? onClose : undefined}
    >
      <div
        className="w-full max-w-[480px] rounded-2xl bg-white"
        style={{ boxShadow: '0 24px 64px rgba(0,0,0,0.28)' }}
        onClick={(e) => e.stopPropagation()}
      >
        {/* ── Confirm state ── */}
        {state === 'confirm' && (
          <>
            <div className="px-6 pb-4 pt-6">
              <div className="mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-full" style={{ backgroundColor: '#FFFBEB' }}>
                <AlertTriangle size={26} color="#F59E0B" strokeWidth={2} />
              </div>
              <h3 className="text-center" style={{ color: C.text, fontSize: 20, fontWeight: 700 }}>Send Notification?</h3>

              {/* Summary rows */}
              <div className="mt-4 rounded-xl border" style={{ borderColor: C.border }}>
                {([
                  ['To',       `${audienceLabel} (${count.toLocaleString()} users)`],
                  ['Type',     tc.label],
                  ['Title',    form.title],
                  ['Schedule', form.mode === 'immediate' ? 'Send immediately' : `${form.scheduledDate} at ${form.scheduledTime}`],
                ] as [string, string][]).map(([k, v], i, arr) => (
                  <div
                    key={k}
                    className="flex items-start justify-between px-4 py-2.5"
                    style={i < arr.length - 1 ? { borderBottom: `1px solid ${C.borderLight}` } : undefined}
                  >
                    <span style={{ color: C.textMuted, fontSize: 13 }}>{k}</span>
                    <span style={{ color: C.text, fontSize: 13, fontWeight: 600, textAlign: 'right', maxWidth: '60%' }}>{v}</span>
                  </div>
                ))}
              </div>

              {/* Delivery channels */}
              <div className="mt-3 flex items-center justify-center gap-4">
                {['Push', 'In-app', 'Email'].map((ch) => (
                  <span key={ch} className="flex items-center gap-1.5 rounded-full px-3 py-1" style={{ backgroundColor: C.borderLight }}>
                    <span className="h-1.5 w-1.5 rounded-full" style={{ backgroundColor: C.success }} />
                    <span style={{ color: C.textSecond, fontSize: 12 }}>{ch}</span>
                  </span>
                ))}
              </div>

              <p className="mt-3 text-center" style={{ color: C.textMuted, fontSize: 12, lineHeight: 1.5 }}>
                This cannot be unsent. Make sure the content is accurate before sending.
              </p>
            </div>
            <div className="flex flex-col gap-2 border-t px-6 py-4" style={{ borderColor: C.border }}>
              <button
                onClick={onConfirm}
                className="flex h-10 w-full items-center justify-center gap-2 rounded-lg"
                style={{ backgroundColor: C.accent, color: '#FFFFFF', fontSize: 14, fontWeight: 600 }}
              >
                <Send size={15} strokeWidth={2} /> Confirm &amp; Send
              </button>
              <button
                onClick={onClose}
                className="h-9 w-full rounded-lg text-center"
                style={{ color: C.textSecond, fontSize: 14, fontWeight: 500 }}
              >
                Cancel
              </button>
            </div>
          </>
        )}

        {/* ── Sending state ── */}
        {state === 'sending' && (
          <div className="flex flex-col items-center px-6 py-10">
            <div className="h-14 w-14 animate-spin rounded-full border-4 border-[#E5E7EB] border-t-[#2563EB]" />
            <h3 className="mt-5" style={{ color: C.text, fontSize: 20, fontWeight: 700 }}>Sending…</h3>
            <p className="mt-1" style={{ color: C.textSecond, fontSize: 14 }}>
              Delivering to {count.toLocaleString()} users
            </p>
          </div>
        )}

        {/* ── Success state ── */}
        {state === 'success' && (
          <div className="flex flex-col items-center px-6 py-10">
            <div className="flex h-14 w-14 items-center justify-center rounded-full" style={{ backgroundColor: C.successBg }}>
              <CheckCircle2 size={30} color={C.success} strokeWidth={2} />
            </div>
            <h3 className="mt-4" style={{ color: C.text, fontSize: 20, fontWeight: 700 }}>Notification Sent!</h3>
            <p className="mt-1" style={{ color: C.textSecond, fontSize: 14 }}>
              Delivered to {count.toLocaleString()} {audienceLabel.toLowerCase()}.
            </p>
            <button
              onClick={onClose}
              className="mt-6 flex h-10 w-full items-center justify-center rounded-lg"
              style={{ backgroundColor: C.success, color: '#FFFFFF', fontSize: 14, fontWeight: 600 }}
            >
              Done
            </button>
          </div>
        )}

        {/* ── Failure state ── */}
        {state === 'failure' && (
          <div className="flex flex-col items-center px-6 py-10">
            <div className="flex h-14 w-14 items-center justify-center rounded-full" style={{ backgroundColor: C.errorBg }}>
              <XCircle size={30} color={C.error} strokeWidth={2} />
            </div>
            <h3 className="mt-4" style={{ color: C.text, fontSize: 20, fontWeight: 700 }}>Send Failed</h3>
            <p className="mt-1 text-center" style={{ color: C.textSecond, fontSize: 14, lineHeight: 1.6 }}>
              There was an error sending the notification. Your draft has been saved.
            </p>
            <div className="mt-5 flex w-full flex-col gap-2">
              <button
                onClick={onRetry}
                className="flex h-10 w-full items-center justify-center gap-2 rounded-lg"
                style={{ backgroundColor: C.accent, color: '#FFFFFF', fontSize: 14, fontWeight: 600 }}
              >
                <RotateCcw size={15} strokeWidth={2} /> Retry
              </button>
              <button
                onClick={onClose}
                className="h-9 w-full rounded-lg text-center"
                style={{ color: C.textSecond, fontSize: 14, fontWeight: 500 }}
              >
                Cancel
              </button>
            </div>
          </div>
        )}
      </div>
    </div>
  );
}

// ─── View history modal ───────────────────────────────────────────────────────

function ViewHistoryModal({ item, onClose }: { item: HistoryItem; onClose: () => void }) {
  const tc = TYPE_OPTS.find((t) => t.key === item.type)!;
  const Icon = tc.icon;
  const st = HISTORY_STATUS_CFG[item.status];

  const rows: [string, string][] = [
    ['Message',  item.message],
    ['Audience', AUDIENCE_OPTS.find((a) => a.key === item.audience)!.label],
    ['Type',     tc.label],
    ...(item.recipients != null ? [['Recipients', item.recipients.toLocaleString()] as [string, string]] : []),
    ...(item.sentAt       ? [['Sent',         fmtDateTime(item.sentAt)]       as [string, string]] : []),
    ...(item.scheduledFor ? [['Scheduled For', fmtDateTime(item.scheduledFor)] as [string, string]] : []),
    ...(item.failReason   ? [['Fail Reason',   item.failReason]               as [string, string]] : []),
  ];

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center"
      style={{ backgroundColor: 'rgba(0,0,0,0.5)' }}
      onClick={onClose}
    >
      <div
        className="w-full max-w-[520px] rounded-2xl bg-white"
        style={{ boxShadow: '0 24px 64px rgba(0,0,0,0.28)' }}
        onClick={(e) => e.stopPropagation()}
      >
        {/* Header */}
        <div className="flex items-center justify-between border-b px-6 py-4" style={{ borderColor: C.border }}>
          <div className="flex items-center gap-3">
            <span className="flex h-9 w-9 items-center justify-center rounded-lg" style={{ backgroundColor: tc.bg }}>
              <Icon size={18} color={tc.tint} strokeWidth={2} />
            </span>
            <h3 style={{ color: C.text, fontSize: 18, fontWeight: 700 }}>Broadcast Details</h3>
          </div>
          <button
            onClick={onClose}
            className="flex h-8 w-8 items-center justify-center rounded-lg"
            style={{ backgroundColor: C.borderLight }}
          >
            <X size={16} color={C.textSecond} strokeWidth={2} />
          </button>
        </div>

        {/* Body */}
        <div className="px-6 py-5">
          <div className="mb-4 flex items-center gap-2">
            <span style={{ color: C.text, fontSize: 16, fontWeight: 700 }}>{item.title}</span>
            <span
              className="rounded-md px-2 py-0.5"
              style={{ backgroundColor: st.bg, color: st.color, fontSize: 12, fontWeight: 600 }}
            >
              {st.label}
            </span>
          </div>
          <div className="rounded-xl border" style={{ borderColor: C.border }}>
            {rows.map(([k, v], i) => (
              <div
                key={k}
                className="flex items-start justify-between px-4 py-3"
                style={i < rows.length - 1 ? { borderBottom: `1px solid ${C.borderLight}` } : undefined}
              >
                <span style={{ color: C.textMuted, fontSize: 13, minWidth: 110 }}>{k}</span>
                <span style={{ color: C.text, fontSize: 13, fontWeight: 500, textAlign: 'right', maxWidth: '60%' }}>{v}</span>
              </div>
            ))}
          </div>
        </div>

        {/* Footer */}
        <div className="flex justify-end border-t px-6 py-4" style={{ borderColor: C.border }}>
          <button
            onClick={onClose}
            className="rounded-lg border px-4 py-2"
            style={{ borderColor: C.border, color: C.textSecond, fontSize: 14, fontWeight: 600, height: 40 }}
          >
            Close
          </button>
        </div>
      </div>
    </div>
  );
}

// ─── Main page ────────────────────────────────────────────────────────────────

export function BroadcastPage() {
  const { data: audienceCounts, isLoading: countsLoading } = useAudienceCounts();
  const [form, setFormState]      = useState<BroadcastForm>(EMPTY_FORM);
  const [history, setHistory]     = useState<HistoryItem[]>(SEED_HISTORY);
  const [modal, setModal]         = useState<ModalState>(null);
  const [draftSaved, setDraft]    = useState(false);
  const [draftTimer, setDTimer]   = useState<number | null>(null);
  const [showHistory, setShowAll] = useState(false);
  const [viewing, setViewing]     = useState<HistoryItem | null>(null);
  const [showLink, setShowLink]   = useState(false);
  const titleRef = useRef<HTMLInputElement>(null);

  // ── Form field setter ─────────────────────────────────────────────────────

  function set<K extends keyof BroadcastForm>(k: K, v: BroadcastForm[K]) {
    setFormState((f) => ({ ...f, [k]: v }));
    // Auto-save draft indicator after 1200ms idle on text fields
    if ((k === 'title' || k === 'message') && v) {
      if (draftTimer !== null) clearTimeout(draftTimer);
      const t = window.setTimeout(() => {
        setDraft(true);
        window.setTimeout(() => setDraft(false), 2500);
      }, 1200);
      setDTimer(t);
    }
  }

  // ── Derived state ─────────────────────────────────────────────────────────

  const canSend =
    form.title.trim().length > 0 &&
    form.message.trim().length > 0 &&
    (form.mode === 'immediate' || (form.scheduledDate !== '' && form.scheduledTime !== ''));

  const visibleHistory = showHistory ? history : history.slice(0, 5);
  const audienceCount  = audienceCounts?.[form.audience] ?? 0;

  // ── Handlers ──────────────────────────────────────────────────────────────

  function handleSaveDraft() {
    const draft: HistoryItem = {
      id: `h${Date.now()}`, type: form.type, audience: form.audience,
      title: form.title, message: form.message, status: 'draft',
    };
    setHistory((p) => [draft, ...p]);
    setDraft(true);
    window.setTimeout(() => setDraft(false), 2500);
  }

  async function handleConfirm() {
    setModal('sending');
    try {
      const result = await sendBroadcast({
        type: form.type, title: form.title, message: form.message, audience: form.audience,
      });
      const newItem: HistoryItem = {
        id:           `h${Date.now()}`,
        type:         form.type,
        audience:     form.audience,
        title:        form.title,
        message:      form.message,
        status:       'sent',
        recipients:   result.recipientCount,
        sentAt:       new Date().toISOString(),
      };
      setHistory((p) => [newItem, ...p]);
      setModal('success');
    } catch {
      setModal('failure');
    }
  }

  function handleClose() {
    if (modal === 'success') {
      setFormState(EMPTY_FORM);
      setShowLink(false);
    }
    setModal(null);
  }

  function handleRetryHistory(item: HistoryItem) {
    setFormState({ ...EMPTY_FORM, audience: item.audience, type: item.type, title: item.title, message: item.message });
    window.setTimeout(() => titleRef.current?.focus(), 100);
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar title="Broadcast Notifications" />

      <div className="flex-1 overflow-y-auto p-8">
        <p style={{ color: C.textSecond, fontSize: 14 }}>
          Send platform-wide notifications to users by audience, type, and schedule. All broadcasts are logged.
        </p>

        <div className="mt-6 grid items-start gap-6" style={{ gridTemplateColumns: '1fr 400px' }}>

          {/* ── Left: Compose form ── */}
          <AdminCard>
            {/* Card header */}
            <div className="flex items-center justify-between border-b px-6 py-4" style={{ borderColor: C.border }}>
              <h2 style={{ color: C.text, fontSize: 18, fontWeight: 600 }}>New Broadcast</h2>
              {draftSaved && (
                <span className="flex items-center gap-1.5" style={{ color: C.success, fontSize: 12 }}>
                  <CheckCircle2 size={14} strokeWidth={2} /> Draft saved
                </span>
              )}
            </div>

            <div className="flex flex-col gap-6 px-6 py-5">

              {/* Audience segmented control */}
              <div>
                <label style={{ color: C.text, fontSize: 14, fontWeight: 600, display: 'block', marginBottom: 10 }}>
                  Audience <span style={{ color: C.error }}>*</span>
                </label>
                <div className="flex rounded-lg border" style={{ borderColor: C.border }}>
                  {AUDIENCE_OPTS.map((a, i) => {
                    const AIcon  = a.icon;
                    const active = form.audience === a.key;
                    return (
                      <button
                        key={a.key}
                        onClick={() => set('audience', a.key)}
                        className="flex flex-1 flex-col items-center gap-1 px-3 py-2.5 transition-colors"
                        style={{
                          backgroundColor: active ? C.accent : '#FFFFFF',
                          color:           active ? '#FFFFFF' : C.textSecond,
                          borderRadius:    i === 0 ? '8px 0 0 8px' : i === AUDIENCE_OPTS.length - 1 ? '0 8px 8px 0' : 0,
                          borderRight:     i < AUDIENCE_OPTS.length - 1 ? `1px solid ${C.border}` : 'none',
                        }}
                      >
                        <AIcon size={16} strokeWidth={2} />
                        <span style={{ fontSize: 12, fontWeight: active ? 600 : 500 }}>{a.label}</span>
                      </button>
                    );
                  })}
                </div>
                {/* Audience count info */}
                <div
                  className="mt-3 flex items-center gap-2.5 rounded-lg px-3 py-2.5"
                  style={{ backgroundColor: '#EFF6FF', borderLeft: `3px solid ${C.accent}` }}
                >
                  <Users size={15} color={C.accent} strokeWidth={2} />
                  <span style={{ color: '#1E40AF', fontSize: 13 }}>
                    {countsLoading ? (
                      'Loading recipient count…'
                    ) : (
                      <>
                        <strong>{audienceCount.toLocaleString()}</strong> users will receive this notification
                      </>
                    )}
                  </span>
                </div>
              </div>

              {/* Notification type cards */}
              <div>
                <label style={{ color: C.text, fontSize: 14, fontWeight: 600, display: 'block', marginBottom: 10 }}>
                  Notification Type <span style={{ color: C.error }}>*</span>
                </label>
                <div className="grid grid-cols-3 gap-3">
                  {TYPE_OPTS.map((t) => {
                    const TIcon  = t.icon;
                    const active = form.type === t.key;
                    return (
                      <button
                        key={t.key}
                        onClick={() => set('type', t.key)}
                        className="flex flex-col items-center gap-2 rounded-xl border p-3 text-center transition-all"
                        style={{
                          borderColor:     active ? t.tint : C.border,
                          backgroundColor: active ? t.bg  : '#FFFFFF',
                          boxShadow:       active ? `0 0 0 2px ${t.tint}22` : 'none',
                        }}
                      >
                        <TIcon size={20} color={t.tint} strokeWidth={2} />
                        <div>
                          <p style={{ color: C.text, fontSize: 13, fontWeight: 600 }}>{t.label}</p>
                          <p style={{ color: C.textMuted, fontSize: 11, marginTop: 1 }}>{t.desc}</p>
                        </div>
                      </button>
                    );
                  })}
                </div>
              </div>

              {/* Title */}
              <div>
                <div className="mb-1.5 flex items-center justify-between">
                  <label style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>
                    Title <span style={{ color: C.error }}>*</span>
                  </label>
                  <span style={{ color: form.title.length > 80 ? C.error : C.textMuted, fontSize: 11 }}>
                    {form.title.length} / 80
                  </span>
                </div>
                <input
                  ref={titleRef}
                  value={form.title}
                  onChange={(e) => set('title', e.target.value.slice(0, 80))}
                  placeholder="e.g. Scheduled Maintenance Notice"
                  className="w-full rounded-lg border bg-white px-3 outline-none"
                  style={{ height: 40, borderColor: C.border, fontSize: 14, color: C.text }}
                />
              </div>

              {/* Message */}
              <div>
                <div className="mb-1.5 flex items-center justify-between">
                  <label style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>
                    Message <span style={{ color: C.error }}>*</span>
                  </label>
                  <span style={{ color: form.message.length > 500 ? C.error : C.textMuted, fontSize: 11 }}>
                    {form.message.length} / 500
                  </span>
                </div>
                <textarea
                  value={form.message}
                  onChange={(e) => set('message', e.target.value.slice(0, 500))}
                  rows={4}
                  placeholder="Write a clear, concise message for your users…"
                  className="w-full resize-none rounded-lg border bg-white px-3 py-2.5 outline-none"
                  style={{ borderColor: C.border, fontSize: 14, color: C.text, lineHeight: 1.5 }}
                />
              </div>

              {/* Deep link (collapsible) */}
              <div>
                <button
                  onClick={() => setShowLink((v) => !v)}
                  className="mb-2 flex items-center gap-2"
                  style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}
                >
                  <Link2 size={14} strokeWidth={2} />
                  {showLink ? 'Remove Action Link' : 'Add Action Link (optional)'}
                  {showLink ? <EyeOff size={13} strokeWidth={2} /> : <ChevronRight size={13} strokeWidth={2} />}
                </button>
                {showLink && (
                  <div>
                    <input
                      value={form.deepLink}
                      onChange={(e) => set('deepLink', e.target.value)}
                      placeholder="/bookings  or  https://warsha.app/workshops"
                      className="w-full rounded-lg border bg-white px-3 outline-none"
                      style={{ height: 40, borderColor: C.border, fontSize: 14, color: C.text }}
                    />
                    <p className="mt-1" style={{ color: C.textMuted, fontSize: 11 }}>
                      Users will see a "View" button in the notification.
                    </p>
                  </div>
                )}
              </div>

              {/* Schedule */}
              <div>
                <label style={{ color: C.text, fontSize: 14, fontWeight: 600, display: 'block', marginBottom: 10 }}>
                  Schedule
                </label>
                <div className="grid grid-cols-2 gap-3">
                  {(['immediate', 'scheduled'] as SendMode[]).map((m) => {
                    const active = form.mode === m;
                    const Icon   = m === 'immediate' ? Zap : CalendarClock;
                    return (
                      <button
                        key={m}
                        onClick={() => set('mode', m)}
                        className="flex items-center gap-3 rounded-xl border px-4 py-3 text-left transition-all"
                        style={{ borderColor: active ? C.accent : C.border, backgroundColor: active ? C.accentBg : '#FFFFFF' }}
                      >
                        <Icon size={18} color={active ? C.accent : C.textMuted} strokeWidth={2} />
                        <div>
                          <p style={{ color: C.text, fontSize: 13, fontWeight: 600 }}>
                            {m === 'immediate' ? 'Send Now' : 'Schedule'}
                          </p>
                          <p style={{ color: C.textMuted, fontSize: 11 }}>
                            {m === 'immediate' ? 'Deliver immediately' : 'Pick date & time'}
                          </p>
                        </div>
                      </button>
                    );
                  })}
                </div>

                {form.mode === 'scheduled' && (
                  <div className="mt-3 grid grid-cols-2 gap-3">
                    <div>
                      <label style={{ color: C.textSecond, fontSize: 12, display: 'block', marginBottom: 6 }}>Date</label>
                      <input
                        type="date"
                        value={form.scheduledDate}
                        onChange={(e) => set('scheduledDate', e.target.value)}
                        min={new Date().toISOString().slice(0, 10)}
                        className="w-full rounded-lg border bg-white px-3 outline-none"
                        style={{ height: 40, borderColor: C.border, fontSize: 13, color: C.text }}
                      />
                    </div>
                    <div>
                      <label style={{ color: C.textSecond, fontSize: 12, display: 'block', marginBottom: 6 }}>Time</label>
                      <input
                        type="time"
                        value={form.scheduledTime}
                        onChange={(e) => set('scheduledTime', e.target.value)}
                        className="w-full rounded-lg border bg-white px-3 outline-none"
                        style={{ height: 40, borderColor: C.border, fontSize: 13, color: C.text }}
                      />
                    </div>
                  </div>
                )}
              </div>
            </div>

            {/* Card footer */}
            <div className="flex items-center justify-between border-t px-6 py-4" style={{ borderColor: C.border }}>
              <button
                onClick={handleSaveDraft}
                className="flex items-center gap-2 rounded-lg border px-4 py-2"
                style={{ borderColor: C.border, color: C.textSecond, fontSize: 14, fontWeight: 600, height: 40 }}
              >
                <Save size={15} strokeWidth={2} /> Save Draft
              </button>
              <button
                onClick={() => setModal('confirm')}
                disabled={!canSend}
                className="flex items-center gap-2 rounded-lg px-5 py-2"
                style={{
                  backgroundColor: canSend ? C.accent : '#93B4FB',
                  color:           '#FFFFFF',
                  fontSize:        14,
                  fontWeight:      600,
                  height:          40,
                  cursor:          canSend ? 'pointer' : 'not-allowed',
                }}
              >
                <Send size={15} strokeWidth={2} />
                {form.mode === 'scheduled' ? 'Schedule Notification' : 'Send Notification'}
              </button>
            </div>
          </AdminCard>

          {/* ── Right: Preview + History ── */}
          <div className="flex flex-col gap-5">

            {/* Live preview card */}
            <AdminCard>
              <div className="border-b px-5 py-4" style={{ borderColor: C.border }}>
                <h3 style={{ color: C.text, fontSize: 16, fontWeight: 600 }}>Live Preview</h3>
                <p style={{ color: C.textMuted, fontSize: 12, marginTop: 2 }}>Updates as you type</p>
              </div>
              <div className="p-5">
                <NotifPreview form={form} />
              </div>
            </AdminCard>

            {/* Broadcast history card */}
            <AdminCard>
              <div className="flex items-center justify-between border-b px-5 py-4" style={{ borderColor: C.border }}>
                <h3 style={{ color: C.text, fontSize: 16, fontWeight: 600 }}>Broadcast History</h3>
                {history.length > 5 && (
                  <button
                    onClick={() => setShowAll((v) => !v)}
                    style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}
                  >
                    {showHistory ? 'Show less' : `View all (${history.length})`}
                  </button>
                )}
              </div>

              {/* Empty state */}
              {history.length === 0 && (
                <div className="flex flex-col items-center px-5 py-10">
                  <div className="flex h-12 w-12 items-center justify-center rounded-full" style={{ backgroundColor: C.borderLight }}>
                    <Bell size={22} color={C.textMuted} strokeWidth={2} />
                  </div>
                  <p className="mt-3" style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>No broadcasts yet</p>
                  <p className="mt-1 text-center" style={{ color: C.textMuted, fontSize: 12 }}>
                    Your sent and scheduled broadcasts will appear here.
                  </p>
                </div>
              )}

              {/* History rows */}
              {visibleHistory.map((item) => (
                <HistoryRow
                  key={item.id}
                  item={item}
                  onView={() => setViewing(item)}
                  onDelete={() => setHistory((p) => p.filter((h) => h.id !== item.id))}
                  onRetry={() => handleRetryHistory(item)}
                />
              ))}
            </AdminCard>
          </div>
        </div>
      </div>

      {/* Send modal */}
      {modal && (
        <SendModal
          state={modal}
          form={form}
          count={audienceCount}
          onConfirm={handleConfirm}
          onClose={handleClose}
          onRetry={() => setModal('confirm')}
        />
      )}

      {/* View history modal */}
      {viewing && <ViewHistoryModal item={viewing} onClose={() => setViewing(null)} />}
    </div>
  );
}
