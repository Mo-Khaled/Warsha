import { Star } from 'lucide-react';
import { C } from './tokens';

interface StarsProps {
  rating: number;
  size?: number;
}

export function Stars({ rating, size = 13 }: StarsProps) {
  return (
    <span className="inline-flex items-center gap-0.5">
      {Array.from({ length: 5 }).map((_, i) => (
        <Star
          key={i}
          size={size}
          color={i < rating ? C.warning : C.border}
          fill={i < rating ? C.warning : C.border}
          strokeWidth={0}
        />
      ))}
    </span>
  );
}
