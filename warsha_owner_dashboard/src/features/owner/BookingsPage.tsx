import { useState } from 'react';
import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { Check, Download, X } from 'lucide-react';
import { ownerApi } from '@/features/shared/api';
import type { Booking } from '@/features/shared/types';
import { Card, ErrorState, PageHeader, Status } from './components/common';
import { queryKeys } from './queryKeys';
import { downloadCsv } from './utils';

export function BookingsPage() {
  const queryClient = useQueryClient();
  const bookings = useQuery({ queryKey: queryKeys.bookings, queryFn: ownerApi.bookings });
  const [filter, setFilter] = useState('ALL');

  const bookingMutation = useMutation({
    mutationFn: ({ id, action }: { id: string; action: 'confirm' | 'reject' }) =>
      action === 'confirm' ? ownerApi.confirmBooking(id) : ownerApi.rejectBooking(id),
    onSuccess: () => {
      void queryClient.invalidateQueries({ queryKey: queryKeys.bookings });
      void queryClient.invalidateQueries({ queryKey: queryKeys.dashboard });
    },
  });
  const exportMutation = useMutation({
    mutationFn: ownerApi.exportBookings,
    onSuccess: ({ data }) => downloadCsv(data, 'bookings-export.csv'),
  });

  const visibleBookings = bookings.data?.filter((booking) => filter === 'ALL' || booking.status === filter) ?? [];

  return (
    <div className="page">
      <PageHeader
        title="Booking requests"
        description="Review and respond to customer service requests."
        action={
          <button
            className="secondary-button"
            disabled={exportMutation.isPending}
            onClick={() => exportMutation.mutate()}
          >
            <Download size={16} />
            Export CSV
          </button>
        }
      />
      <div className="filters">
        {['ALL', 'PENDING', 'CONFIRMED', 'REJECTED'].map((status) => (
          <button key={status} className={filter === status ? 'selected' : ''} onClick={() => setFilter(status)}>
            {status === 'ALL' ? 'All requests' : status}
          </button>
        ))}
      </div>
      {bookings.isLoading ? (
        <Card className="state">Loading booking requests…</Card>
      ) : bookings.isError ? (
        <ErrorState message="We couldn't retrieve booking requests." />
      ) : visibleBookings.length ? (
        <Card className="table-wrap">
          <table>
            <thead>
              <tr>
                <th>Customer</th>
                <th>Service</th>
                <th>Schedule</th>
                <th>Status</th>
                <th aria-label="Actions" />
              </tr>
            </thead>
            <tbody>
              {visibleBookings.map((booking) => (
                <BookingRow
                  key={booking.id}
                  booking={booking}
                  isPending={bookingMutation.isPending}
                  onAction={(action) => bookingMutation.mutate({ id: booking.id, action })}
                />
              ))}
            </tbody>
          </table>
        </Card>
      ) : (
        <Card className="state">
          <strong>No {filter === 'ALL' ? '' : filter.toLowerCase()} requests</strong>
          <p>New requests will appear here as soon as customers make them.</p>
        </Card>
      )}
    </div>
  );
}

function BookingRow({
  booking,
  isPending,
  onAction,
}: {
  booking: Booking;
  isPending: boolean;
  onAction(action: 'confirm' | 'reject'): void;
}) {
  return (
    <tr>
      <td>
        <strong>{booking.customerName}</strong>
        <span>{booking.vehicleInfo}</span>
      </td>
      <td>{booking.serviceName}</td>
      <td>
        {booking.bookingDate}
        <span>{booking.bookingTime}</span>
      </td>
      <td>
        <Status value={booking.status} />
      </td>
      <td>
        {booking.status === 'PENDING' && (
          <div className="row-actions">
            <button
              className="icon-action approve"
              disabled={isPending}
              onClick={() => onAction('confirm')}
              aria-label={`Accept ${booking.customerName}'s booking`}
            >
              <Check size={16} />
            </button>
            <button
              className="icon-action reject"
              disabled={isPending}
              onClick={() => onAction('reject')}
              aria-label={`Reject ${booking.customerName}'s booking`}
            >
              <X size={16} />
            </button>
          </div>
        )}
      </td>
    </tr>
  );
}
