import { Bell } from 'lucide-react';
import type { ReactNode } from 'react';
import { useAuth } from '@/auth/AuthContext';
import { C } from '@/components/ui/tokens';

interface AdminTopbarProps {
  title: string;
  breadcrumb?: string;
  action?: ReactNode;
}

export function AdminTopbar({ title, breadcrumb, action }: AdminTopbarProps) {
  const { user } = useAuth();

  const initials = user?.fullName
    ? user.fullName.split(' ').map((n) => n[0]).slice(0, 2).join('').toUpperCase()
    : 'A';

  return (
    <header
      className="flex h-16 shrink-0 items-center justify-between border-b bg-white px-8"
      style={{ borderColor: C.border }}
    >
      {/* Left — title + optional breadcrumb */}
      <div>
        {breadcrumb && (
          <p style={{ color: C.textMuted, fontSize: 12, marginBottom: 1 }}>{breadcrumb}</p>
        )}
        <h1
          style={{
            color:          C.text,
            fontSize:       24,
            fontWeight:     700,
            letterSpacing:  '-0.02em',
            lineHeight:     1.1,
          }}
        >
          {title}
        </h1>
      </div>

      {/* Right — action slot + notifications + avatar */}
      <div className="flex items-center gap-4">
        {action}

        {/* Notification bell */}
        <button
          className="relative flex h-9 w-9 items-center justify-center rounded-full transition-colors hover:bg-[#F3F4F6]"
          style={{ backgroundColor: C.borderLight }}
          aria-label="Notifications"
        >
          <Bell size={18} color={C.text} strokeWidth={2} />
          <span
            className="absolute -right-0.5 -top-0.5 flex h-4 w-4 items-center justify-center rounded-full ring-2 ring-white"
            style={{ backgroundColor: C.error }}
          >
            <span style={{ color: '#FFFFFF', fontSize: 9, fontWeight: 700 }}>9</span>
          </span>
        </button>

        {/* Admin avatar */}
        <div
          className="flex h-8 w-8 items-center justify-center rounded-full"
          style={{ backgroundColor: '#2563EB' }}
          title={user?.fullName ?? 'Admin'}
        >
          <span style={{ color: '#FFFFFF', fontSize: 12, fontWeight: 700 }}>{initials}</span>
        </div>
      </div>
    </header>
  );
}
