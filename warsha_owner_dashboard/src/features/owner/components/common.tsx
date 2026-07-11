import type { ReactNode } from 'react';

export function PageHeader({
  title,
  description,
  action,
}: {
  title: string;
  description: string;
  action?: ReactNode;
}) {
  return (
    <div className="page-header">
      <div>
        <h2>{title}</h2>
        <p>{description}</p>
      </div>
      {action}
    </div>
  );
}

export function Card({ children, className = '' }: { children: ReactNode; className?: string }) {
  return <section className={`card ${className}`}>{children}</section>;
}

export function Status({ value }: { value: string }) {
  return <span className={`status ${value.toLowerCase()}`}>{value.replace('_', ' ')}</span>;
}

export function ErrorState({ message }: { message: string }) {
  return (
    <Card className="state">
      <strong>Something needs attention</strong>
      <p>{message}</p>
    </Card>
  );
}

export function Empty({ label }: { label: string }) {
  return <div className="empty">{label}</div>;
}
