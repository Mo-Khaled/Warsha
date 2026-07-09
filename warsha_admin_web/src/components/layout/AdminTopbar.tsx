import { useRef, useState } from 'react';
import { Bell } from 'lucide-react';
import type { ReactNode } from 'react';
import { useAuth } from '@/auth/AuthContext';
import { C } from '@/components/ui/tokens';
import { relDate } from '@/lib/utils';
import { useNotifications, useMarkNotificationRead, useMarkAllNotificationsRead } from '@/hooks/useNotifications';
import { useOnClickOutside } from '@/hooks/useOnClickOutside';

interface AdminTopbarProps {
  title: string;
  breadcrumb?: string;
  action?: ReactNode;
}

export function AdminTopbar({ title, breadcrumb, action }: AdminTopbarProps) {
  const { user } = useAuth();
  const [isOpen, setIsOpen] = useState(false);
  const panelRef = useRef<HTMLDivElement>(null);

  const { data: notifications = [] } = useNotifications();
  const unreadCount = notifications.filter((n) => !n.isRead).length;
  const markRead = useMarkNotificationRead();
  const markAllRead = useMarkAllNotificationsRead();

  useOnClickOutside(panelRef, () => setIsOpen(false));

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
        <div className="relative" ref={panelRef}>
          <button
            className="relative flex h-9 w-9 items-center justify-center rounded-full transition-colors hover:bg-[#F3F4F6]"
            style={{ backgroundColor: C.borderLight }}
            aria-label="Notifications"
            onClick={() => setIsOpen((open) => !open)}
          >
            <Bell size={18} color={C.text} strokeWidth={2} />
            {unreadCount > 0 && (
              <span
                className="absolute -right-0.5 -top-0.5 flex h-4 min-w-4 items-center justify-center rounded-full px-0.5 ring-2 ring-white"
                style={{ backgroundColor: C.error }}
              >
                <span style={{ color: '#FFFFFF', fontSize: 9, fontWeight: 700 }}>
                  {unreadCount > 9 ? '9+' : unreadCount}
                </span>
              </span>
            )}
          </button>

          {isOpen && (
            <div
              className="absolute right-0 top-11 z-20 w-80 overflow-hidden rounded-xl border bg-white"
              style={{ borderColor: C.border, boxShadow: C.shadowLg }}
            >
              <div className="flex items-center justify-between border-b px-4 py-3" style={{ borderColor: C.border }}>
                <span style={{ color: C.text, fontSize: 14, fontWeight: 700 }}>Notifications</span>
                {unreadCount > 0 && (
                  <button
                    onClick={() => markAllRead.mutate()}
                    style={{ color: C.accent, fontSize: 12, fontWeight: 600 }}
                  >
                    Mark all as read
                  </button>
                )}
              </div>

              <div className="max-h-96 overflow-y-auto">
                {notifications.length === 0 ? (
                  <p className="px-4 py-6 text-center" style={{ color: C.textMuted, fontSize: 13 }}>
                    No notifications yet.
                  </p>
                ) : (
                  notifications.map((n) => (
                    <button
                      key={n.id}
                      onClick={() => !n.isRead && markRead.mutate(n.id)}
                      className="block w-full border-b px-4 py-3 text-left transition-colors hover:bg-[#F9FAFB]"
                      style={{ borderColor: C.borderLight }}
                    >
                      <div className="flex items-start gap-2">
                        {!n.isRead && (
                          <span
                            className="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full"
                            style={{ backgroundColor: C.accent }}
                          />
                        )}
                        <div className="min-w-0 flex-1">
                          <p style={{ color: C.text, fontSize: 13, fontWeight: n.isRead ? 500 : 700 }}>
                            {n.title}
                          </p>
                          <p style={{ color: C.textSecond, fontSize: 12, marginTop: 2 }}>
                            {n.message}
                          </p>
                          <p style={{ color: C.textMuted, fontSize: 11, marginTop: 4 }}>
                            {relDate(n.createdAt)}
                          </p>
                        </div>
                      </div>
                    </button>
                  ))
                )}
              </div>
            </div>
          )}
        </div>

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
