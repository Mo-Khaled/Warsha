import { useEffect, useRef, useState } from 'react';
import { Bell, CalendarCheck, CheckCheck, LayoutDashboard, LogOut, MessageSquareText, Settings, Store, Wrench } from 'lucide-react';
import { NavLink, Outlet, useNavigate } from 'react-router';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { ownerApi } from '@/features/shared/api';
import type { Notification } from '@/features/shared/types';
import { useAuth } from '@/features/auth/useAuth';

const notificationQueryKey = ['notifications'];

const navigation = [
  { to: '/dashboard', label: 'Overview', icon: LayoutDashboard },
  { to: '/bookings', label: 'Booking requests', icon: CalendarCheck },
  { to: '/workshop', label: 'Workshop profile', icon: Store },
  { to: '/reviews', label: 'Customer reviews', icon: MessageSquareText },
  { to: '/settings', label: 'Settings', icon: Settings },
];

export function OwnerShell() {
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const queryClient = useQueryClient();

  async function signOut() {
    await logout();
    queryClient.clear();
    navigate('/login');
  }

  return (
    <div className="app-shell">
      <aside className="sidebar">
        <div className="brand">
          <span className="brand-mark">
            <Wrench size={19} />
          </span>
          <span>Warsha</span>
          <em>OWNER</em>
        </div>
        <nav>
          {navigation.map(({ to, label, icon: Icon }) => (
            <NavLink key={to} to={to} className={({ isActive }) => `nav-link ${isActive ? 'active' : ''}`}>
              <Icon size={19} />
              {label}
            </NavLink>
          ))}
        </nav>
        <div className="sidebar-footer">
          <div className="avatar">
            {user?.fullName.split(' ').map((part) => part[0]).slice(0, 2).join('')}
          </div>
          <div>
            <strong>{user?.fullName ?? 'Workshop owner'}</strong>
            <button onClick={() => void signOut()}>
              <LogOut size={14} />
              Sign out
            </button>
          </div>
        </div>
      </aside>
      <main className="content">
        <header className="topbar">
          <div>
            <p>WORKSHOP OPERATIONS</p>
            <h1>{user?.fullName ? `${user.fullName.split(' ')[0]}'s workshop` : 'Workshop dashboard'}</h1>
          </div>
          <NotificationMenu />
        </header>
        <Outlet />
      </main>
    </div>
  );
}

function NotificationMenu() {
  const [isOpen, setIsOpen] = useState(false);
  const menuRef = useRef<HTMLDivElement>(null);
  const queryClient = useQueryClient();
  const notifications = useQuery({ queryKey: notificationQueryKey, queryFn: ownerApi.notifications });
  const markRead = useMutation({
    mutationFn: ownerApi.markRead,
    onSuccess: () => void queryClient.invalidateQueries({ queryKey: notificationQueryKey }),
  });
  const markAllRead = useMutation({
    mutationFn: ownerApi.markAllRead,
    onSuccess: () => void queryClient.invalidateQueries({ queryKey: notificationQueryKey }),
  });
  const unreadCount = notifications.data?.filter((notification) => !notification.isRead).length ?? 0;

  useEffect(() => {
    function closeOnOutsidePointer(event: MouseEvent) {
      if (menuRef.current && !menuRef.current.contains(event.target as Node)) setIsOpen(false);
    }
    document.addEventListener('mousedown', closeOnOutsidePointer);
    return () => document.removeEventListener('mousedown', closeOnOutsidePointer);
  }, []);

  return (
    <div className="notification-menu" ref={menuRef}>
      <button
        className="notification-button"
        onClick={() => setIsOpen((open) => !open)}
        aria-label="Open notifications"
        aria-expanded={isOpen}
        aria-haspopup="dialog"
      >
        <Bell size={19} />
        {unreadCount > 0 && <span>{unreadCount > 9 ? '9+' : unreadCount}</span>}
      </button>
      {isOpen && (
        <div className="notification-panel" role="dialog" aria-label="Notifications">
          <div className="notification-panel-header">
            <div>
              <strong>Notifications</strong>
              <p>{unreadCount ? `${unreadCount} unread` : 'You are all caught up'}</p>
            </div>
            {unreadCount > 0 && (
              <button onClick={() => markAllRead.mutate()} disabled={markAllRead.isPending}>
                <CheckCheck size={15} />
                Mark all read
              </button>
            )}
          </div>
          <div className="notification-list">
            {notifications.isLoading ? (
              <NotificationMessage message="Loading notifications…" />
            ) : notifications.isError ? (
              <NotificationMessage message="Notifications could not be loaded. Try again shortly." />
            ) : notifications.data?.length ? (
              notifications.data.map((notification) => (
                <NotificationItem
                  key={notification.id}
                  notification={notification}
                  onRead={() => markRead.mutate(notification.id)}
                  isUpdating={markRead.isPending}
                />
              ))
            ) : (
              <NotificationMessage message="New booking and account updates will appear here." />
            )}
          </div>
        </div>
      )}
    </div>
  );
}

function NotificationItem({
  notification,
  onRead,
  isUpdating,
}: {
  notification: Notification;
  onRead(): void;
  isUpdating: boolean;
}) {
  return (
    <button
      className={`notification-item ${notification.isRead ? '' : 'unread'}`}
      disabled={notification.isRead || isUpdating}
      onClick={onRead}
    >
      <span className="notification-dot" />
      <span>
        <strong>{notification.title}</strong>
        <p>{notification.message}</p>
        <time>{relativeTime(notification.createdAt)}</time>
      </span>
    </button>
  );
}

function NotificationMessage({ message }: { message: string }) {
  return <p className="notification-message">{message}</p>;
}

function relativeTime(createdAt: string) {
  const elapsedMinutes = Math.floor((Date.now() - new Date(createdAt).getTime()) / 60_000);
  if (elapsedMinutes < 1) return 'Just now';
  if (elapsedMinutes < 60) return `${elapsedMinutes}m ago`;
  const elapsedHours = Math.floor(elapsedMinutes / 60);
  if (elapsedHours < 24) return `${elapsedHours}h ago`;
  return new Date(createdAt).toLocaleDateString();
}
