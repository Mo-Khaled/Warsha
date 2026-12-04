/**
 * Port of DomainRefreshNotifier (warsha_app/lib/core/utils/domain_refresh_notifier.dart).
 * Generated query keys are URL paths (e.g. ['/Vehicle/123']), so a domain is
 * refreshed by invalidating every query whose path starts with its prefix.
 */
import { queryClient } from './api';

const DOMAIN_PATHS = {
  vehicles: ['/Vehicle', '/Dashboard/customer'],
  bookings: ['/Booking', '/Job', '/Dashboard'],
  jobs: ['/Job', '/Dashboard'],
  reviews: ['/Review', '/Workshop'],
  favorites: ['/FavoriteWorkshop'],
  notifications: ['/Notification', '/Dashboard'],
  profile: ['/User/me'],
  ai: ['/Ai', '/Subscription'],
  support: ['/SupportTicket'],
  subscription: ['/Subscription'],
  workshop: ['/Workshop'],
  promotions: ['/Announcement'],
} as const;

export type RefreshDomain = keyof typeof DOMAIN_PATHS;

export function refresh(...domains: RefreshDomain[]): Promise<void> {
  const prefixes = domains.flatMap((d) => DOMAIN_PATHS[d]);
  return queryClient.invalidateQueries({
    predicate: (q) => {
      const path = q.queryKey[0];
      return typeof path === 'string' && prefixes.some((p) => path.startsWith(p));
    },
  });
}
