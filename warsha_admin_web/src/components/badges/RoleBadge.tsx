import { C } from '@/components/ui/tokens';

type Role = 'Customer' | 'Workshop Owner' | 'Admin';

const ROLE_COLORS: Record<Role, { color: string; bg: string }> = {
  Customer:        { color: C.accent,   bg: C.accentBg   },
  'Workshop Owner':{ color: C.success,  bg: C.successBg  },
  Admin:           { color: '#7C3AED',  bg: '#F5F3FF'    },
};

interface RoleBadgeProps {
  role: Role;
}

export function RoleBadge({ role }: RoleBadgeProps) {
  const c = ROLE_COLORS[role] ?? { color: C.textSecond, bg: C.borderLight };
  return (
    <span
      className="inline-flex items-center rounded-md px-2 py-0.5"
      style={{ backgroundColor: c.bg, color: c.color, fontSize: 12, fontWeight: 600 }}
    >
      {role}
    </span>
  );
}
