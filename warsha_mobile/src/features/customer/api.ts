/**
 * Customer data hooks on top of the generated client. Most screens call the
 * generated hooks directly; this file holds the few that need hand-written
 * types (the spec has no response schema for them) or shared selection.
 */
import { useMemo } from 'react';
import {
  useGetDashboardCustomer,
  useGetFavoriteWorkshop,
  useGetLookupServiceCategories,
  useGetLookupServices,
} from '@warsha/api';

/** /Dashboard/customer (dashboard_model.dart); the spec doesn't describe it. */
export interface CustomerDashboard {
  vehiclesCount: number;
  upcomingBookings: number;
  unreadNotifications: number;
  serviceReminders: number;
}

export function useCustomerDashboard() {
  const q = useGetDashboardCustomer();
  return { ...q, data: q.data as unknown as CustomerDashboard | undefined };
}

/** Ids of the customer's favourite workshops. */
export function useFavoriteIds(): Set<string> {
  const { data } = useGetFavoriteWorkshop();
  return useMemo(() => new Set((data ?? []).map((f) => f.workshopId ?? '')), [data]);
}

/** Service categories with their services (lookups change rarely). */
export function useServiceCatalog() {
  const categories = useGetLookupServiceCategories({ query: { staleTime: 10 * 60_000 } });
  const services = useGetLookupServices({ query: { staleTime: 10 * 60_000 } });
  return { categories: categories.data ?? [], services: services.data ?? [], isPending: categories.isPending || services.isPending };
}
