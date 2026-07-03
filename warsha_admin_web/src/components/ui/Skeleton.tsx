interface SkeletonProps {
  w:         number | string;
  h?:        number;
  className?: string;
}

export function Skeleton({ w, h = 14, className = '' }: SkeletonProps) {
  return (
    <div
      className={`animate-pulse rounded ${className}`}
      style={{ width: w, height: h, backgroundColor: '#E5E7EB' }}
    />
  );
}
