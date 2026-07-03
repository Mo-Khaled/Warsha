import type { ReactNode } from 'react';
import { C } from './tokens';

interface TextLinkProps {
  onClick?: () => void;
  children: ReactNode;
}

export function TextLink({ onClick, children }: TextLinkProps) {
  return (
    <button onClick={onClick} style={{ color: C.accent, fontSize: 13, fontWeight: 600 }}>
      {children}
    </button>
  );
}
