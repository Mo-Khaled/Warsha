import type { CSSProperties, ReactNode } from 'react';
import { C } from './tokens';

interface BtnPrimaryProps {
  onClick?: () => void;
  disabled?: boolean;
  children: ReactNode;
  style?: CSSProperties;
  type?: 'button' | 'submit';
}

export function BtnPrimary({ onClick, disabled, children, style, type = 'button' }: BtnPrimaryProps) {
  return (
    <button
      type={type}
      onClick={onClick}
      disabled={disabled}
      className="flex items-center gap-2 rounded-lg px-4 transition-opacity"
      style={{
        height:          40,
        backgroundColor: disabled ? '#93B4FB' : C.accent,
        color:           '#FFFFFF',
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
