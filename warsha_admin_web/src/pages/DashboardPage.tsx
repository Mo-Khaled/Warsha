import {
  Users, Wrench, Clock, RefreshCw, CalendarDays, Star,
  Flag, ShieldOff, RotateCcw,
} from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { useNavigate } from 'react-router';
import { AdminTopbar }  from '@/components/layout/AdminTopbar';
import { AdminCard }    from '@/components/ui/AdminCard';
import { CardHeader }   from '@/components/ui/CardHeader';
import { TextLink }     from '@/components/ui/TextLink';
import { Skeleton }     from '@/components/ui/Skeleton';
import { RoleBadge }    from '@/components/badges/RoleBadge';
import { C }            from '@/components/ui/tokens';
import {
  useAdminDashboardStats,
  usePendingWorkshops,
  useRecentUsers,
} from '@/hooks/useAdminDashboard';
import { formatDate } from '@/lib/utils';
import type { AdminDashboardStats } from '@/api/dashboard';

// ─── Helpers ──────────────────────────────────────────────────────────────────

function getInitials(name: string): string {
  return name.split(' ').map((n) => n[0]).slice(0, 2).join('').toUpperCase();
}

const AVATAR_COLORS = ['#2563EB', '#22C55E', '#F59E0B', '#7C3AED', '#EF4444', '#0EA5E9'];

/** Map backend role string to the display format RoleBadge expects. */
function mapRole(apiRole: string): 'Customer' | 'Workshop Owner' | 'Admin' {
  if (apiRole === 'WORKSHOP_OWNER') return 'Workshop Owner';
  if (apiRole === 'ADMIN')          return 'Admin';
  return 'Customer';
}

// ─── Stat card config (built from live data) ──────────────────────────────────

interface StatConfig {
  label:       string;
  value:       string;
  trend:       string;
  trendColor:  string;
  attention?:  boolean;
  icon:        LucideIcon;
  tint:        string;
  bg:          string;
}

function buildStats(data: AdminDashboardStats): StatConfig[] {
  return [
    {
      label: 'Total Users',       value: data.totalUsers.toLocaleString(),
      trend: 'registered users',  trendColor: C.textMuted,
      icon: Users,       tint: C.accent,   bg: C.accentBg,
    },
    {
      label: 'Workshops',         value: data.totalWorkshops.toLocaleString(),
      trend: 'all workshops',     trendColor: C.textMuted,
      icon: Wrench,      tint: C.success,  bg: C.successBg,
    },
    {
      label: 'Pending Approvals', value: data.pendingApprovals.toLocaleString(),
      trend: data.pendingApprovals > 0 ? 'Needs attention' : 'All clear',
      trendColor: data.pendingApprovals > 0 ? C.warning : C.success,
      attention: data.pendingApprovals > 0,
      icon: Clock,       tint: C.warning,  bg: C.warningBg,
    },
    {
      label: 'Pending Updates',   value: data.pendingUpdates.toLocaleString(),
      trend: 'awaiting review',   trendColor: C.textMuted,
      icon: RefreshCw,   tint: C.warning,  bg: C.warningBg,
    },
    {
      label: 'Active Bookings',   value: data.activeBookings.toLocaleString(),
      trend: 'active now',        trendColor: C.textMuted,
      icon: CalendarDays,tint: C.accent,   bg: C.accentBg,
    },
    {
      label: 'Total Reviews',     value: data.totalReviews.toLocaleString(),
      trend: 'platform reviews',  trendColor: C.textMuted,
      icon: Star,        tint: C.warning,  bg: C.warningBg,
    },
  ];
}

// ─── Stat card skeleton ───────────────────────────────────────────────────────

function StatCardSkeleton() {
  return (
    <AdminCard>
      <div className="p-4">
        <div className="flex items-start justify-between">
          <Skeleton w={80} h={13} />
          <Skeleton w={36} h={36} className="rounded-full" />
        </div>
        <Skeleton w={60} h={28} className="mt-3" />
        <Skeleton w={100} h={11} className="mt-2" />
      </div>
    </AdminCard>
  );
}

// ─── Inline error/retry helper ────────────────────────────────────────────────

function RetryRow({ onRetry }: { onRetry: () => void }) {
  return (
    <div className="flex items-center justify-between px-5 py-4">
      <span style={{ color: C.error, fontSize: 13 }}>Failed to load</span>
      <button
        onClick={onRetry}
        className="flex items-center gap-1.5 rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]"
        style={{ color: C.accent, fontSize: 12, fontWeight: 600 }}
      >
        <RotateCcw size={12} strokeWidth={2} /> Retry
      </button>
    </div>
  );
}

// ─── Component ────────────────────────────────────────────────────────────────

export function DashboardPage() {
  const navigate = useNavigate();

  const stats    = useAdminDashboardStats();
  const pending  = usePendingWorkshops();
  const recUsers = useRecentUsers();

  // ── Stat cards ──────────────────────────────────────────────────────────────

  const renderStatGrid = () => {
    if (stats.isLoading) {
      return (
        <div className="grid grid-cols-6 gap-4">
          {Array.from({ length: 6 }).map((_, i) => <StatCardSkeleton key={i} />)}
        </div>
      );
    }

    if (stats.isError || !stats.data) {
      return (
        <div className="grid grid-cols-6 gap-4">
          {Array.from({ length: 6 }).map((_, i) => (
            <AdminCard key={i}>
              <div className="p-4">
                <div className="mt-3 text-center" style={{ color: C.error, fontSize: 12 }}>–</div>
              </div>
            </AdminCard>
          ))}
        </div>
      );
    }

    const statCards = buildStats(stats.data);
    return (
      <div className="grid grid-cols-6 gap-4">
        {statCards.map((s) => {
          const Icon = s.icon;
          return (
            <AdminCard key={s.label}>
              <div className="p-4">
                <div className="flex items-start justify-between">
                  <span style={{ color: C.textSecond, fontSize: 13 }}>{s.label}</span>
                  <span className="flex h-9 w-9 items-center justify-center rounded-full" style={{ backgroundColor: s.bg }}>
                    <Icon size={17} color={s.tint} strokeWidth={2} />
                  </span>
                </div>
                <div className="mt-3" style={{ color: C.text, fontSize: 28, fontWeight: 800, lineHeight: 1 }}>
                  {s.value}
                </div>
                <div className="mt-2 flex items-center gap-1">
                  {s.attention && <span className="h-1.5 w-1.5 rounded-full" style={{ backgroundColor: s.trendColor }} />}
                  <span style={{ color: s.trendColor, fontSize: 11 }}>{s.trend}</span>
                </div>
              </div>
            </AdminCard>
          );
        })}
      </div>
    );
  };

  // ── Pending Approvals panel ─────────────────────────────────────────────────

  const renderPendingApprovals = () => {
    if (pending.isLoading) {
      return Array.from({ length: 3 }).map((_, i) => (
        <div key={i} className="px-5 py-3 border-t" style={{ borderColor: C.border }}>
          <Skeleton w="60%" h={14} />
          <Skeleton w="40%" h={12} className="mt-1.5" />
          <div className="mt-2 flex justify-between">
            <Skeleton w={90} h={11} />
            <Skeleton w={80} h={11} />
          </div>
        </div>
      ));
    }

    if (pending.isError) {
      return <RetryRow onRetry={() => void pending.refetch()} />;
    }

    const items = (pending.data ?? []).slice(0, 4);

    if (items.length === 0) {
      return (
        <div className="flex flex-col items-center py-8">
          <p style={{ color: C.textSecond, fontSize: 13 }}>No pending approvals</p>
        </div>
      );
    }

    return items.map((p) => (
      <div key={p.id} className="border-t px-5 py-3" style={{ borderColor: C.border }}>
        <div style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{p.name}</div>
        <div style={{ color: C.textSecond, fontSize: 12, marginTop: 2 }}>{p.ownerName}</div>
        <div className="mt-2 flex items-center justify-between">
          <span style={{ color: C.textMuted, fontSize: 11 }}>Submitted {formatDate(p.createdAt)}</span>
          <div className="flex gap-3">
            <button
              onClick={() => navigate(`/admin/workshops/${p.id}`)}
              style={{ color: C.success, fontSize: 12, fontWeight: 600 }}
            >
              Approve
            </button>
            <button
              onClick={() => navigate(`/admin/workshops/${p.id}`)}
              style={{ color: C.error, fontSize: 12, fontWeight: 600 }}
            >
              Reject
            </button>
          </div>
        </div>
      </div>
    ));
  };

  // ── Recent Users panel ──────────────────────────────────────────────────────

  const renderRecentUsers = () => {
    if (recUsers.isLoading) {
      return Array.from({ length: 5 }).map((_, i) => (
        <div key={i} className="flex items-center gap-3 border-t px-5 py-3" style={{ borderColor: C.border }}>
          <Skeleton w={32} h={32} className="rounded-full shrink-0" />
          <div className="flex-1">
            <Skeleton w="55%" h={14} />
            <Skeleton w="35%" h={11} className="mt-1.5" />
          </div>
          <Skeleton w={64} h={20} className="rounded-md" />
        </div>
      ));
    }

    if (recUsers.isError) {
      return <RetryRow onRetry={() => void recUsers.refetch()} />;
    }

    const users = recUsers.data?.users ?? [];

    if (users.length === 0) {
      return (
        <div className="flex flex-col items-center py-8">
          <p style={{ color: C.textSecond, fontSize: 13 }}>No users yet</p>
        </div>
      );
    }

    return users.map((u, idx) => (
      <div key={u.id} className="flex items-center gap-3 border-t px-5 py-3" style={{ borderColor: C.border }}>
        <div
          className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full"
          style={{ backgroundColor: AVATAR_COLORS[idx % AVATAR_COLORS.length] }}
        >
          <span style={{ color: '#FFFFFF', fontSize: 11, fontWeight: 700 }}>
            {getInitials(u.fullName)}
          </span>
        </div>
        <div className="min-w-0 flex-1">
          <div className="truncate" style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>
            {u.fullName}
          </div>
          <div style={{ color: C.textMuted, fontSize: 11, marginTop: 1 }}>
            {formatDate(u.createdAt)}
          </div>
        </div>
        <RoleBadge role={mapRole(u.role)} />
      </div>
    ));
  };

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col">
      <AdminTopbar
        title="Dashboard"
        action={
          stats.isError ? (
            <button
              onClick={() => void stats.refetch()}
              className="flex items-center gap-1.5 rounded-md px-3 py-1.5"
              style={{ color: C.error, fontSize: 13, backgroundColor: C.errorBg }}
            >
              <RotateCcw size={13} strokeWidth={2} /> Retry stats
            </button>
          ) : undefined
        }
      />

      <div className="flex-1 overflow-y-auto p-8">

        {/* ── KPI stat grid ── */}
        {renderStatGrid()}

        {/* ── Three panels ── */}
        <div className="mt-6 grid grid-cols-3 gap-5">

          {/* Pending Approvals */}
          <AdminCard>
            <CardHeader
              title="Pending Approvals"
              action={<TextLink onClick={() => navigate('/admin/workshops')}>View All</TextLink>}
            />
            <div className="flex flex-col">
              {renderPendingApprovals()}
            </div>
          </AdminCard>

          {/* Recent Users */}
          <AdminCard>
            <CardHeader
              title="Recent Users"
              action={<TextLink onClick={() => navigate('/admin/users')}>View All</TextLink>}
            />
            <div className="flex flex-col">
              {renderRecentUsers()}
            </div>
          </AdminCard>

          {/* Reported Reviews — no backend endpoint yet */}
          <AdminCard>
            <CardHeader
              title="Reported Reviews"
              action={<TextLink onClick={() => navigate('/admin/reviews')}>View All</TextLink>}
            />
            <div className="flex flex-col items-center py-10 px-5">
              <div className="flex h-12 w-12 items-center justify-center rounded-full" style={{ backgroundColor: C.borderLight }}>
                <ShieldOff size={22} color={C.textMuted} strokeWidth={2} />
              </div>
              <p className="mt-3 text-center" style={{ color: C.textSecond, fontSize: 13, fontWeight: 500 }}>
                Review flagging not yet available
              </p>
              <p className="mt-1 text-center" style={{ color: C.textMuted, fontSize: 12 }}>
                Go to Reviews to moderate content.
              </p>
              <button
                onClick={() => navigate('/admin/reviews')}
                className="mt-4 flex items-center gap-1.5 rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]"
                style={{ color: C.accent, fontSize: 12, fontWeight: 600 }}
              >
                <Flag size={12} strokeWidth={2} /> Open Reviews
              </button>
            </div>
          </AdminCard>

        </div>
      </div>
    </div>
  );
}
