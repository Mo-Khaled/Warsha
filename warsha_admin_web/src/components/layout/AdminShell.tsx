import { Outlet } from 'react-router';
import { AdminSidebar } from './AdminSidebar';

export function AdminShell() {
  return (
    <div
      className="flex h-screen w-full overflow-hidden"
      style={{ backgroundColor: '#F5F5F5', fontFamily: 'var(--font-warsha)' }}
    >
      <AdminSidebar />
      <main className="relative flex-1 overflow-hidden">
        {/* Each page owns its own AdminTopbar + scrollable content */}
        <Outlet />
      </main>
    </div>
  );
}
