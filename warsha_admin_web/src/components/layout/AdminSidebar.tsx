import {
  LayoutDashboard, Users, Wrench, List, Sparkles, Star, Megaphone, Settings, LifeBuoy, Speaker,
} from 'lucide-react';
import type { LucideIcon } from 'lucide-react';
import { useLocation, useNavigate } from 'react-router';
import { useAuth } from '@/auth/AuthContext';
import { WarshaLogo } from './WarshaLogo';

// ── Nav items ────────────────────────────────────────────────────────────────

interface NavItem {
  key: string;
  label: string;
  icon: LucideIcon;
  path: string;
}

const NAV_ITEMS: NavItem[] = [
  { key: 'dashboard', label: 'Dashboard', icon: LayoutDashboard, path: '/admin/dashboard' },
  { key: 'users',     label: 'Users',     icon: Users,           path: '/admin/users'     },
  { key: 'workshops', label: 'Workshops', icon: Wrench,          path: '/admin/workshops' },
  { key: 'lookups',   label: 'Lookups',   icon: List,            path: '/admin/lookups'   },
  { key: 'services',  label: 'Services',  icon: Sparkles,        path: '/admin/services'  },
  { key: 'reviews',   label: 'Reviews',   icon: Star,            path: '/admin/reviews'   },
  { key: 'support-tickets', label: 'Support Tickets', icon: LifeBuoy, path: '/admin/support-tickets' },
  { key: 'announcements', label: 'Announcements', icon: Speaker, path: '/admin/announcements' },
  { key: 'broadcast', label: 'Broadcast', icon: Megaphone,       path: '/admin/broadcast' },
  { key: 'settings',  label: 'Settings',  icon: Settings,        path: '/admin/settings'  },
];

// Derive which nav key to highlight from the current pathname
function getActiveKey(pathname: string): string {
  if (pathname.startsWith('/admin/workshops')) return 'workshops';
  if (pathname.startsWith('/admin/users'))     return 'users';
  if (pathname.startsWith('/admin/lookups'))   return 'lookups';
  if (pathname.startsWith('/admin/services'))  return 'services';
  if (pathname.startsWith('/admin/reviews'))   return 'reviews';
  if (pathname.startsWith('/admin/support-tickets')) return 'support-tickets';
  if (pathname.startsWith('/admin/announcements')) return 'announcements';
  if (pathname.startsWith('/admin/broadcast')) return 'broadcast';
  if (pathname.startsWith('/admin/settings'))  return 'settings';
  return 'dashboard';
}

// ── Component ────────────────────────────────────────────────────────────────

export function AdminSidebar() {
  const { pathname } = useLocation();
  const navigate = useNavigate();
  const { user, logout } = useAuth();
  const activeKey = getActiveKey(pathname);

  const initials = user?.fullName
    ? user.fullName.split(' ').map((n) => n[0]).slice(0, 2).join('').toUpperCase()
    : 'A';

  return (
    <aside
      className="flex w-60 shrink-0 flex-col"
      style={{ backgroundColor: '#111111' }}
    >
      {/* Brand */}
      <div className="flex items-center gap-2.5 px-5 py-6">
        <WarshaLogo size={30} />
        <span style={{ color: '#FFFFFF', fontSize: 20, fontWeight: 800, letterSpacing: '-0.02em' }}>
          Warsha
        </span>
        <span
          className="rounded px-1.5 py-0.5"
          style={{ backgroundColor: 'rgba(124,58,237,0.2)', color: '#A78BFA', fontSize: 10, fontWeight: 700 }}
        >
          ADMIN
        </span>
      </div>

      {/* Nav */}
      <nav className="mt-2 flex flex-1 flex-col gap-1 px-3">
        {NAV_ITEMS.map((item) => {
          const Icon = item.icon;
          const isActive = activeKey === item.key;
          return (
            <button
              key={item.key}
              onClick={() => navigate(item.path)}
              className="relative flex items-center gap-3 rounded-lg px-3 py-2.5 text-left transition-colors"
              style={{ backgroundColor: isActive ? 'rgba(255,255,255,0.08)' : 'transparent' }}
            >
              {isActive && (
                <span
                  className="absolute left-0 top-1/2 h-5 w-[3px] -translate-y-1/2 rounded-full"
                  style={{ backgroundColor: '#2563EB' }}
                />
              )}
              <Icon
                size={20}
                color={isActive ? '#FFFFFF' : '#9CA3AF'}
                strokeWidth={2}
              />
              <span
                style={{
                  color:      isActive ? '#FFFFFF' : '#9CA3AF',
                  fontSize:   14,
                  fontWeight: isActive ? 600 : 500,
                }}
              >
                {item.label}
              </span>
            </button>
          );
        })}
      </nav>

      {/* User footer */}
      <div
        className="m-3 flex items-center gap-3 rounded-lg p-2"
        style={{ backgroundColor: 'rgba(255,255,255,0.05)' }}
      >
        {/* Avatar — initials fallback */}
        <div
          className="flex h-8 w-8 shrink-0 items-center justify-center rounded-full"
          style={{ backgroundColor: '#2563EB' }}
        >
          <span style={{ color: '#FFFFFF', fontSize: 12, fontWeight: 700 }}>{initials}</span>
        </div>
        <div className="min-w-0 flex-1">
          <div
            className="truncate"
            style={{ color: '#FFFFFF', fontSize: 14, fontWeight: 600 }}
          >
            {user?.fullName ?? 'Admin'}
          </div>
          <button
            onClick={() => void logout()}
            style={{ color: '#9CA3AF', fontSize: 12 }}
          >
            Logout
          </button>
        </div>
      </div>
    </aside>
  );
}
