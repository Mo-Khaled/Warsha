import { useState, useCallback } from 'react';

export type ToastKind = 'success' | 'error' | 'warning' | 'info';

export interface ToastItem {
  id:   number;
  kind: ToastKind;
  msg:  string;
}

export function useToast() {
  const [toasts, setToasts] = useState<ToastItem[]>([]);

  const dismiss = useCallback((id: number) => {
    setToasts((prev) => prev.filter((t) => t.id !== id));
  }, []);

  const toast = useCallback(
    (kind: ToastKind, msg: string) => {
      const id = Date.now();
      setToasts((prev) => [...prev, { id, kind, msg }]);
      setTimeout(() => dismiss(id), 4000);
    },
    [dismiss],
  );

  return [toasts, toast, dismiss] as const;
}
