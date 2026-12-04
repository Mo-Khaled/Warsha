import type { Href } from 'expo-router';
import { UserRole } from '@/stores/auth';

/** Landing route per role (Flutter: /admin/home, /workshop/home, /customer/home). */
export function homeForRole(role: UserRole): Href {
  if (role === UserRole.Admin) return '/admin';
  if (role === UserRole.WorkshopOwner) return '/workshop';
  return '/customer';
}
