import { useMutation, useQueryClient } from '@tanstack/react-query';
import { ownerApi } from '@/features/shared/api';
import type { Workshop } from '@/features/shared/types';
import { queryKeys } from '../queryKeys';

export function AvailabilityToggle({ workshop }: { workshop: Workshop }) {
  const queryClient = useQueryClient();
  const mutation = useMutation({
    mutationFn: () => ownerApi.toggleOpen(workshop.id),
    onSuccess: () => void queryClient.invalidateQueries({ queryKey: queryKeys.workshop }),
  });

  return (
    <div className="availability">
      <div>
        <strong>{workshop.isOpen ? 'Open for bookings' : 'Temporarily closed'}</strong>
        <p>
          {workshop.isOpen
            ? 'Customers can submit new booking requests.'
            : 'New customer booking requests are paused.'}
        </p>
      </div>
      <button
        className={workshop.isOpen ? 'toggle open' : 'toggle'}
        disabled={mutation.isPending}
        onClick={() => mutation.mutate()}
        aria-pressed={workshop.isOpen}
      >
        <span />
      </button>
    </div>
  );
}
