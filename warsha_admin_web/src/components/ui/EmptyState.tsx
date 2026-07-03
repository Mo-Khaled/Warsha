import type { ReactNode } from 'react';
import { C } from './tokens';

interface EmptyStateProps {
  icon:     ReactNode;
  heading:  string;
  body:     string;
  action?:  ReactNode;
}

export function EmptyState({ icon, heading, body, action }: EmptyStateProps) {
  return (
    <div className="flex flex-col items-center py-16">
      <div
        className="flex h-16 w-16 items-center justify-center rounded-full"
        style={{ backgroundColor: C.borderLight }}
      >
        {icon}
      </div>
      <h3 className="mt-4" style={{ color: C.text, fontSize: 18, fontWeight: 600 }}>
        {heading}
      </h3>
      <p
        className="mt-1 max-w-xs text-center"
        style={{ color: C.textSecond, fontSize: 14, lineHeight: 1.55 }}
      >
        {body}
      </p>
      {action && <div className="mt-5">{action}</div>}
    </div>
  );
}
