import { useState } from 'react';
import { MoreHorizontal, Users } from 'lucide-react';
import { AdminTopbar }    from '@/components/layout/AdminTopbar';
import { AdminCard }      from '@/components/ui/AdminCard';
import { SearchInput }    from '@/components/ui/SearchInput';
import { FilterSelect }   from '@/components/ui/FilterSelect';
import { FilterRow }      from '@/components/ui/FilterRow';
import { TablePagination }from '@/components/ui/TablePagination';
import { EmptyState }     from '@/components/ui/EmptyState';
import { ConfirmModal }   from '@/components/ui/ConfirmModal';
import { Skeleton }       from '@/components/ui/Skeleton';
import { ToastStack }     from '@/components/ui/ToastStack';
import { RoleBadge }      from '@/components/badges/RoleBadge';
import { useToast }       from '@/hooks/useToast';
import { useAdminUsers, useDisableUser, useEnableUser } from '@/hooks/useUsers';
import type { AdminUserSummary } from '@/api/users';
import { formatDate }     from '@/lib/utils';
import { C, TH }          from '@/components/ui/tokens';

// ─── Helpers ──────────────────────────────────────────────────────────────────

const AVATAR_COLORS = ['#2563EB', '#22C55E', '#F59E0B', '#7C3AED', '#EF4444', '#0EA5E9', '#EC4899', '#14B8A6'];

function getInitials(name: string) {
  return name.split(' ').map((n) => n[0]).slice(0, 2).join('').toUpperCase();
}

function mapRole(role: string): 'Customer' | 'Workshop Owner' | 'Admin' {
  if (role === 'WORKSHOP_OWNER') return 'Workshop Owner';
  if (role === 'ADMIN')          return 'Admin';
  return 'Customer';
}

const PAGE_SIZE = 10;

// ─── Skeleton row ─────────────────────────────────────────────────────────────

function SkeletonRow() {
  return (
    <tr className="border-t" style={{ borderColor: C.border }}>
      <td className="px-5 py-3">
        <div className="flex items-center gap-2.5">
          <Skeleton w={32} h={32} className="rounded-full shrink-0" />
          <div><Skeleton w={120} h={14} /><Skeleton w={160} h={11} className="mt-1" /></div>
        </div>
      </td>
      <td className="px-3 py-3"><Skeleton w={80} h={22} className="rounded-md" /></td>
      <td className="px-3 py-3"><Skeleton w={90} h={13} /></td>
      <td className="px-3 py-3"><Skeleton w={60} h={13} /></td>
      <td className="px-5 py-3 text-right"><Skeleton w={28} h={28} className="ml-auto rounded-md" /></td>
    </tr>
  );
}

// ─── Component ────────────────────────────────────────────────────────────────

export function UsersPage() {
  const [page, setPage]         = useState(1);
  const [search, setSearch]     = useState('');
  const [roleF, setRoleF]       = useState('');
  const [statusF, setStatusF]   = useState('');
  const [menuId, setMenuId]     = useState<string | null>(null);
  const [confirm, setConfirm]   = useState<AdminUserSummary | null>(null);
  const [toasts, toast, dismiss] = useToast();

  const { data, isLoading, isError, refetch } = useAdminUsers(page, PAGE_SIZE);
  const disableUser = useDisableUser();
  const enableUser  = useEnableUser();

  const users      = data?.users      ?? [];
  const totalCount = data?.totalCount ?? 0;
  const totalPages = Math.max(1, Math.ceil(totalCount / PAGE_SIZE));

  // Client-side filtering on current page (backend has no filter params)
  const filtered = users.filter((u) => {
    const q  = search.toLowerCase();
    const mQ = !q      || u.fullName.toLowerCase().includes(q) || u.email.toLowerCase().includes(q);
    const mR = !roleF  || mapRole(u.role) === roleF;
    const mS = !statusF || (statusF === 'Active' ? u.isActive : !u.isActive);
    return mQ && mR && mS;
  });

  const hasFilters = !!(search || roleF || statusF);

  function clearFilters() { setSearch(''); setRoleF(''); setStatusF(''); }
  function handleSearch(v: string) { setSearch(v); setPage(1); }
  function handleRoleF(v: string)  { setRoleF(v);  setPage(1); }
  function handleStatusF(v: string){ setStatusF(v); setPage(1); }

  // ── Actions ────────────────────────────────────────────────────────────────

  async function handleDisableConfirm() {
    if (!confirm) return;
    try {
      await disableUser.mutateAsync(confirm.id);
      toast('success', `${confirm.fullName}'s account has been disabled.`);
    } catch {
      toast('error', 'Failed to disable account. Please try again.');
    }
    setConfirm(null);
  }

  async function handleEnable(user: AdminUserSummary) {
    setMenuId(null);
    try {
      await enableUser.mutateAsync(user.id);
      toast('success', `${user.fullName} has been re-enabled.`);
    } catch {
      toast('error', 'Failed to enable account. Please try again.');
    }
  }

  // ─────────────────────────────────────────────────────────────────────────

  return (
    <div className="flex h-full flex-col" onClick={() => setMenuId(null)}>
      <AdminTopbar
        title="Users"
        action={
          isLoading ? undefined : (
            <span style={{ color: C.textSecond, fontSize: 14 }}>
              {totalCount.toLocaleString()} users
            </span>
          )
        }
      />

      <div className="flex-1 overflow-y-auto p-8">

        {/* Filter row */}
        <FilterRow
          right={
            hasFilters ? (
              <button
                onClick={clearFilters}
                style={{ color: C.textSecond, fontSize: 13, fontWeight: 500 }}
              >
                Clear filters
              </button>
            ) : undefined
          }
        >
          <SearchInput
            value={search}
            onChange={handleSearch}
            placeholder="Search by name or email…"
            width={300}
          />
          <FilterSelect
            value={roleF}
            onChange={handleRoleF}
            placeholder="All Roles"
            width={175}
            options={[
              { label: 'Customer',       value: 'Customer'       },
              { label: 'Workshop Owner', value: 'Workshop Owner' },
              { label: 'Admin',          value: 'Admin'          },
            ]}
          />
          <FilterSelect
            value={statusF}
            onChange={handleStatusF}
            placeholder="All Statuses"
            width={155}
            options={[
              { label: 'Active',   value: 'Active'   },
              { label: 'Disabled', value: 'Disabled' },
            ]}
          />
        </FilterRow>

        {/* Table */}
        <AdminCard className="mt-5">

          {/* Error state */}
          {isError && (
            <div className="flex items-center justify-between px-5 py-5">
              <span style={{ color: C.error, fontSize: 14 }}>Failed to load users.</span>
              <button
                onClick={() => void refetch()}
                className="rounded-md px-3 py-1.5 hover:bg-[#EFF4FF]"
                style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}
              >
                Retry
              </button>
            </div>
          )}

          {!isError && (
            <table className="w-full">
              <thead>
                <tr style={{ backgroundColor: '#F9FAFB' }}>
                  <th className="px-5 py-3" style={{ ...TH, width: '36%' }}>User</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '13%' }}>Role</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '14%' }}>Registered</th>
                  <th className="px-3 py-3" style={{ ...TH, width: '13%' }}>Status</th>
                  <th className="px-5 py-3" style={{ ...TH, width: '10%', textAlign: 'right' as const }}>Actions</th>
                </tr>
              </thead>

              <tbody>
                {/* Loading */}
                {isLoading && Array.from({ length: PAGE_SIZE }).map((_, i) => <SkeletonRow key={i} />)}

                {/* Empty states */}
                {!isLoading && filtered.length === 0 && (
                  <tr>
                    <td colSpan={5}>
                      {hasFilters ? (
                        <EmptyState
                          icon={<Users size={28} color={C.textMuted} strokeWidth={2} />}
                          heading="No users found"
                          body="Try adjusting your search or filters."
                          action={
                            <button
                              onClick={clearFilters}
                              className="rounded-lg border px-4 py-2"
                              style={{ borderColor: C.border, color: C.text, fontSize: 14, fontWeight: 600, height: 40 }}
                            >
                              Clear filters
                            </button>
                          }
                        />
                      ) : (
                        <EmptyState
                          icon={<Users size={28} color={C.textMuted} strokeWidth={2} />}
                          heading="No users yet"
                          body="Users will appear here as they register."
                        />
                      )}
                    </td>
                  </tr>
                )}

                {/* Data rows */}
                {!isLoading && filtered.map((u, idx) => (
                  <tr
                    key={u.id}
                    className="border-t hover:bg-[#F9FAFB]"
                    style={{ borderColor: C.border }}
                  >
                    {/* User cell */}
                    <td className="px-5 py-3">
                      <div className="flex items-center gap-2.5">
                        <div
                          className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full"
                          style={{ backgroundColor: AVATAR_COLORS[idx % AVATAR_COLORS.length] }}
                        >
                          <span style={{ color: '#FFFFFF', fontSize: 11, fontWeight: 700 }}>
                            {getInitials(u.fullName)}
                          </span>
                        </div>
                        <div>
                          <div style={{ color: C.text, fontSize: 14, fontWeight: 600 }}>{u.fullName}</div>
                          <div style={{ color: C.textMuted, fontSize: 12 }}>{u.email}</div>
                        </div>
                      </div>
                    </td>

                    {/* Role */}
                    <td className="px-3 py-3">
                      <RoleBadge role={mapRole(u.role)} />
                    </td>

                    {/* Registered */}
                    <td className="px-3 py-3" style={{ color: C.textSecond, fontSize: 13 }}>
                      {formatDate(u.createdAt)}
                    </td>

                    {/* Status */}
                    <td className="px-3 py-3">
                      <span className="inline-flex items-center gap-1.5">
                        <span className="h-2 w-2 rounded-full" style={{ backgroundColor: u.isActive ? C.success : C.error }} />
                        <span style={{ color: u.isActive ? C.success : C.error, fontSize: 13, fontWeight: 500 }}>
                          {u.isActive ? 'Active' : 'Disabled'}
                        </span>
                      </span>
                    </td>

                    {/* Actions — kebab menu */}
                    <td className="px-5 py-3 text-right">
                      <div className="relative inline-block" onClick={(e) => e.stopPropagation()}>
                        <button
                          onClick={() => setMenuId(menuId === u.id ? null : u.id)}
                          className="flex h-8 w-8 items-center justify-center rounded-md transition-colors hover:bg-[#F3F4F6]"
                        >
                          <MoreHorizontal size={17} color={C.textSecond} strokeWidth={2} />
                        </button>

                        {menuId === u.id && (
                          <div
                            className="absolute right-0 z-30 mt-1 w-44 rounded-xl border bg-white py-1.5"
                            style={{ borderColor: C.border, boxShadow: C.shadowMd }}
                          >
                            {u.isActive ? (
                              <button
                                onClick={() => { setMenuId(null); setConfirm(u); }}
                                className="block w-full px-4 py-2 text-left text-sm hover:bg-[#F9FAFB]"
                                style={{ color: C.error, fontSize: 13, fontWeight: 500 }}
                              >
                                Disable Account
                              </button>
                            ) : (
                              <button
                                onClick={() => void handleEnable(u)}
                                className="block w-full px-4 py-2 text-left hover:bg-[#F9FAFB]"
                                style={{ color: C.success, fontSize: 13, fontWeight: 500 }}
                              >
                                Enable Account
                              </button>
                            )}
                          </div>
                        )}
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

      {/* Disable confirmation modal */}
      {confirm && (
        <ConfirmModal
          icon={<span style={{ fontSize: 24 }}>🚫</span>}
          iconBg={C.errorBg}
          heading="Disable User Account?"
          body={`${confirm.fullName} will lose access to Warsha immediately.`}
          note="You can re-enable their account at any time."
          confirmLabel="Disable Account"
          confirmColor={C.error}
          destructive
          onConfirm={() => void handleDisableConfirm()}
          onClose={() => setConfirm(null)}
        />
      )}

      <ToastStack toasts={toasts} dismiss={dismiss} />
    </div>
  );
}
