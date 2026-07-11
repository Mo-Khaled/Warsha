import { useQuery } from '@tanstack/react-query';
import { Star } from 'lucide-react';
import { ownerApi } from '@/features/shared/api';
import { Card, Empty, ErrorState, PageHeader } from './components/common';
import { AvailabilityToggle } from './components/AvailabilityToggle';
import { queryKeys } from './queryKeys';

export function DashboardPage() {
  const dashboard = useQuery({ queryKey: queryKeys.dashboard, queryFn: ownerApi.dashboard });
  const workshop = useQuery({ queryKey: queryKeys.workshop, queryFn: ownerApi.workshop });
  const bookings = useQuery({ queryKey: queryKeys.bookings, queryFn: ownerApi.bookings });

  if (dashboard.isLoading || workshop.isLoading) return <DashboardSkeleton />;
  if (dashboard.isError || workshop.isError) {
    return <ErrorState message="We couldn't load your workshop overview. Refresh the page to try again." />;
  }

  const summary = dashboard.data!;
  const currentWorkshop = workshop.data!;
  const pending = bookings.data?.filter((booking) => booking.status === 'PENDING').length ?? 0;

  return (
    <div className="page">
      <PageHeader title="Overview" description={`A live picture of ${currentWorkshop.name}.`} />
      <div className="metric-grid">
        <Metric label="Today's bookings" value={summary.todaysBookings} />
        <Metric label="Pending requests" value={pending} tone="attention" />
        <Metric label="Active jobs" value={summary.activeJobs} />
        <Metric label="Customers served" value={summary.totalCustomers} />
      </div>
      <div className="dashboard-grid">
        <Card>
          <div className="card-heading">
            <div>
              <h3>Recent feedback</h3>
              <p>Latest customer sentiment</p>
            </div>
            <span className="rating">
              <Star size={16} fill="currentColor" />
              {summary.ratingAverage.toFixed(1)} <small>({summary.reviewCount})</small>
            </span>
          </div>
          {summary.recentReviews.length ? (
            <div className="feedback-list">
              {summary.recentReviews.map((review, index) => (
                <div className="feedback" key={`${review.createdAt}-${index}`}>
                  <div className="star-row">
                    {Array.from({ length: 5 }, (_, star) => (
                      <Star key={star} size={13} fill={star < review.rating ? 'currentColor' : 'none'} />
                    ))}
                  </div>
                  <p>{review.comment || 'Customer left a rating without a written review.'}</p>
                  <time>{new Date(review.createdAt).toLocaleDateString()}</time>
                </div>
              ))}
            </div>
          ) : (
            <Empty label="Reviews will appear here once customers share their experience." />
          )}
        </Card>
        <Card>
          <div className="card-heading">
            <div>
              <h3>Workshop availability</h3>
              <p>Control what customers can see right now</p>
            </div>
          </div>
          <AvailabilityToggle workshop={currentWorkshop} />
        </Card>
      </div>
    </div>
  );
}

function Metric({ label, value, tone }: { label: string; value: number; tone?: string }) {
  return (
    <Card className={`metric ${tone ?? ''}`}>
      <p>{label}</p>
      <strong>{value}</strong>
    </Card>
  );
}

function DashboardSkeleton() {
  return (
    <div className="page">
      <div className="skeleton heading" />
      <div className="metric-grid">
        {Array.from({ length: 4 }, (_, index) => (
          <div className="skeleton metric-skeleton" key={index} />
        ))}
      </div>
    </div>
  );
}
