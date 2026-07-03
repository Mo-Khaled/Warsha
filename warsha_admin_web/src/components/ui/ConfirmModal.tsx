import type { ReactNode } from 'react';
import { ModalBackdrop } from './ModalBackdrop';
import { C } from './tokens';

interface ConfirmModalProps {
  icon:          ReactNode;
  iconBg:        string;
  heading:       string;
  body:          string;
  note?:         string;
  confirmLabel:  string;
  confirmColor:  string;
  onConfirm:     () => void;
  onClose:       () => void;
  destructive?:  boolean;
}

export function ConfirmModal({
  icon,
  iconBg,
  heading,
  body,
  note,
  confirmLabel,
  confirmColor,
  onConfirm,
  onClose,
  destructive = false,
}: ConfirmModalProps) {
  return (
    <ModalBackdrop onClose={onClose} allowBackdropClose={!destructive}>
      <div
        className="w-full max-w-[440px] rounded-2xl bg-white"
        style={{ boxShadow: C.shadowLg }}
      >
        <div className="px-6 pt-6 pb-5">
          {/* Icon */}
          <div
            className="mx-auto mb-4 flex h-14 w-14 items-center justify-center rounded-full"
            style={{ backgroundColor: iconBg }}
          >
            {icon}
          </div>

          {/* Text */}
          <h3
            className="text-center"
            style={{ color: C.text, fontSize: 20, fontWeight: 700 }}
          >
            {heading}
          </h3>
          <p
            className="mt-2 text-center"
            style={{ color: C.textSecond, fontSize: 14, lineHeight: 1.65 }}
          >
            {body}
          </p>
          {note && (
            <p
              className="mt-1.5 text-center"
              style={{ color: C.textMuted, fontSize: 12 }}
            >
              {note}
            </p>
          )}
        </div>

        {/* Actions */}
        <div
          className="flex flex-col gap-2 border-t px-6 py-4"
          style={{ borderColor: C.border }}
        >
          <button
            onClick={onConfirm}
            className="flex h-10 w-full items-center justify-center rounded-lg"
            style={{ backgroundColor: confirmColor, color: '#FFFFFF', fontSize: 14, fontWeight: 600 }}
          >
            {confirmLabel}
          </button>
          <button
            onClick={onClose}
            className="h-9 w-full rounded-lg text-center"
            style={{ color: C.textSecond, fontSize: 14, fontWeight: 500 }}
          >
            Cancel
          </button>
        </div>
      </div>
    </ModalBackdrop>
  );
}
