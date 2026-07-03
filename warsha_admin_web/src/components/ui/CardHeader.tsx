import type { ReactNode } from 'react';
import { C } from './tokens';

interface CardHeaderProps {
  title: string;
  action?: ReactNode;
  borderBottom?: boolean;
}

export function CardHeader({ title, action, borderBottom = true }: CardHeaderProps) {
  return (
    <div
      className="flex items-center justify-between px-5 py-4"
      style={borderBottom ? { borderBottom: `1px solid ${C.border}` } : undefined}
    >
      <h2 style={{ color: C.text, fontSize: 18, fontWeight: 600 }}>{title}</h2>
      {action}
    </div>
  );
}
