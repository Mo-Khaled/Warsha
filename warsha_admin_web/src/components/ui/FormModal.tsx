import type { ReactNode } from 'react';
import { X } from 'lucide-react';
import { ModalBackdrop } from './ModalBackdrop';
import { C } from './tokens';

interface FormModalProps {
  title:    string;
  onClose:  () => void;
  footer:   ReactNode;
  children: ReactNode;
  width?:   number;
}

export function FormModal({ title, onClose, footer, children, width = 580 }: FormModalProps) {
  return (
    <ModalBackdrop onClose={onClose}>
      <div
        className="flex max-h-[90vh] w-full flex-col overflow-hidden rounded-2xl bg-white"
        style={{ maxWidth: width, boxShadow: C.shadowLg }}
      >
        {/* Header */}
        <div
          className="flex items-center justify-between border-b px-6 py-4"
          style={{ borderColor: C.border }}
        >
          <h3 style={{ color: C.text, fontSize: 20, fontWeight: 700 }}>{title}</h3>
          <button
            onClick={onClose}
            className="flex h-8 w-8 items-center justify-center rounded-lg"
            style={{ backgroundColor: C.borderLight }}
          >
            <X size={16} color={C.textSecond} strokeWidth={2} />
          </button>
        </div>

        {/* Body */}
        <div className="flex-1 overflow-y-auto px-6 py-5">{children}</div>

        {/* Footer */}
        <div
          className="flex items-center justify-end gap-3 border-t px-6 py-4"
          style={{ borderColor: C.border }}
        >
          {footer}
        </div>
      </div>
    </ModalBackdrop>
  );
}
