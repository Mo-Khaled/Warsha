import type { ReactNode } from 'react';
import { C } from './tokens';

interface AdminCardProps {
  children: ReactNode;
  className?: string;
}

export function AdminCard({ children, className = '' }: AdminCardProps) {
  return (
    <div
      className={`overflow-hidden rounded-xl bg-white ${className}`}
      style={{ boxShadow: C.shadow }}
    >
      {children}
    </div>
  );
}
