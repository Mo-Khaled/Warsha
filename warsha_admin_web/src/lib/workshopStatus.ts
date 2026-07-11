export type WorkshopStatus = 'Approved' | 'Pending' | 'Rejected' | 'Suspended' | 'NeedsChanges';

export function mapWorkshopStatus(s: string): WorkshopStatus {
  if (s === 'APPROVED')      return 'Approved';
  if (s === 'REJECTED')      return 'Rejected';
  if (s === 'SUSPENDED')     return 'Suspended';
  if (s === 'NEEDS_CHANGES') return 'NeedsChanges';
  return 'Pending';
}
