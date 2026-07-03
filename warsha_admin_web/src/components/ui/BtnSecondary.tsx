import type { CSSProperties, ReactNode } from 'react';
import { C } from './tokens';

interface BtnSecondaryProps {
  onClick?: () => void;
  disabled?: boolean;
  children: ReactNode;
  style?: CSSProperties;
  type?: 'button' | 'submit';
}

export function BtnSecondary({ onClick, disabled, children, style, type = 'button' }: BtnSecondaryProps) {
  return (
    <button
      type={type}
      onClick={onClick}
      disabled={disabled}
      className="flex items-center gap-2 rounded-lg border px-4 transition-colors"
      style={{
        height:          40,
        backgroundColor: C.surface,
        borderColor:     disabled ? C.borderLight : C.border,
        color:           disabled ? C.textDisabled : C.text,
        fontSize:        14,
        fontWeight:      600,
        cursor:          disabled ? 'not-allowed' : 'pointer',
        ...style,
      }}
    >
      {children}
    </button>
  );
}
