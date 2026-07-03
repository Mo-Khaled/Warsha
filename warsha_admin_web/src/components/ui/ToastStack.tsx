import { CheckCircle2, XCircle, AlertTriangle, X } from 'lucide-react';
import type { ReactNode } from 'react';
import type { ToastItem, ToastKind } from '@/hooks/useToast';
import { C } from './tokens';

const TOAST_CFG: Record<ToastKind, { border: string; icon: ReactNode }> = {
  success: { border: C.success, icon: <CheckCircle2 size={16} color={C.success} strokeWidth={2} /> },
  error:   { border: C.error,   icon: <XCircle      size={16} color={C.error}   strokeWidth={2} /> },
  warning: { border: C.warning, icon: <AlertTriangle size={16} color={C.warning} strokeWidth={2} /> },
  info:    { border: C.accent,  icon: <CheckCircle2 size={16} color={C.accent}  strokeWidth={2} /> },
};

interface ToastStackProps {
  toasts:  ToastItem[];
  dismiss: (id: number) => void;
}

export function ToastStack({ toasts, dismiss }: ToastStackProps) {
  return (
    <div className="fixed right-5 top-5 z-[100] flex flex-col gap-2" style={{ width: 340 }}>
      {toasts.map((t) => {
        const cfg = TOAST_CFG[t.kind];
        return (
          <div
            key={t.id}
            className="flex items-start gap-3 rounded-xl bg-white px-4 py-3"
            style={{ boxShadow: C.shadowMd, borderLeft: `4px solid ${cfg.border}` }}
          >
            <span className="mt-0.5 shrink-0">{cfg.icon}</span>
            <span
              className="flex-1"
              style={{ color: C.text, fontSize: 14, lineHeight: 1.45 }}
            >
              {t.msg}
            </span>
            <button onClick={() => dismiss(t.id)} className="mt-0.5 shrink-0">
              <X size={13} color={C.textMuted} strokeWidth={2} />
            </button>
          </div>
        );
      })}
    </div>
  );
}
