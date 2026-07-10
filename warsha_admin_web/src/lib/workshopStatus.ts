export type WorkshopStatus = 'Approved' | 'Pending' | 'Rejected' | 'Suspended';

export function mapWorkshopStatus(s: string): WorkshopStatus {
  if (s === 'APPROVED')  return 'Approved';
  if (s === 'REJECTED')  return 'Rejected';
  if (s === 'SUSPENDED') return 'Suspended';
  return 'Pending';
}
