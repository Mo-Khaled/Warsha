import type { ReactNode } from 'react';

interface ModalBackdropProps {
  children:           ReactNode;
  onClose?:           () => void;
  allowBackdropClose?: boolean;
}

export function ModalBackdrop({
  children,
  onClose,
  allowBackdropClose = true,
}: ModalBackdropProps) {
  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center px-4"
      style={{ backgroundColor: 'rgba(0,0,0,0.45)' }}
      onClick={allowBackdropClose ? onClose : undefined}
    >
      <div onClick={(e) => e.stopPropagation()}>{children}</div>
    </div>
  );
}
