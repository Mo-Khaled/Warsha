import { C } from '@/components/ui/tokens';
import type { WorkshopStatus } from '@/lib/workshopStatus';

const STATUS_LABELS: Record<WorkshopStatus, string> = {
  Approved:     'Approved',
  Pending:      'Pending',
  Rejected:     'Rejected',
  Suspended:    'Suspended',
  NeedsChanges: 'Needs Changes',
};

const STATUS_COLORS: Record<WorkshopStatus, { color: string; bg: string }> = {
  Approved:     { color: C.success,  bg: C.successBg  },
  Pending:      { color: C.warning,  bg: C.warningBg  },
  Rejected:     { color: C.error,    bg: C.errorBg    },
  Suspended:    { color: C.error,    bg: C.errorBg    },
  NeedsChanges: { color: C.warning,  bg: C.warningBg  },
};

interface WorkshopStatusBadgeProps {
  status: WorkshopStatus;
}

export function WorkshopStatusBadge({ status }: WorkshopStatusBadgeProps) {
  const c = STATUS_COLORS[status] ?? { color: C.textSecond, bg: C.borderLight };
  return (
    <span
      className="inline-flex items-center rounded-md px-2 py-0.5"
      style={{ backgroundColor: c.bg, color: c.color, fontSize: 12, fontWeight: 600 }}
    >
      {STATUS_LABELS[status] ?? status}
    </span>
  );
}
