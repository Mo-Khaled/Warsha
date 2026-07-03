import type { ReactNode } from 'react';

interface FilterRowProps {
  children: ReactNode;
  right?: ReactNode;
}

export function FilterRow({ children, right }: FilterRowProps) {
  return (
    <div className="flex items-center gap-3">
      {children}
      <div className="flex-1" />
      {right && <div className="flex items-center gap-3">{right}</div>}
    </div>
  );
}
