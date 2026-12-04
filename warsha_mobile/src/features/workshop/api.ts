/** Owner data hooks over the generated client. */
import { useQuery } from '@tanstack/react-query';
import {
  getBookingWorkshopRequests,
  getGetBookingWorkshopRequestsQueryKey,
  getGetWorkshopIdWorkingHoursQueryKey,
  getGetWorkshopMyQueryKey,
  getWorkshopIdWorkingHours,
  getWorkshopMy,
  type BookingDto,
  type WorkingHoursDto,
} from '@warsha/api';
import { isNotFound } from './logic';

/** The owner's workshop; `null` when they haven't created one yet (404). */
export function useMyWorkshop() {
  return useQuery({
    queryKey: getGetWorkshopMyQueryKey(),
    queryFn: ({ signal }) =>
      getWorkshopMy(undefined, signal).catch((e: unknown) => {
        if (isNotFound(e)) return null;
        throw e;
      }),
  });
}

/** Working hours; the spec has no response schema for this endpoint. */
export function useWorkingHours(workshopId: string | undefined) {
  return useQuery({
    queryKey: getGetWorkshopIdWorkingHoursQueryKey(workshopId ?? ''),
    queryFn: ({ signal }) => getWorkshopIdWorkingHours(workshopId!, undefined, signal) as unknown as Promise<WorkingHoursDto[]>,
    enabled: !!workshopId,
  });
}

/** Booking requests; a 404 means the workshop isn't active yet, shown as an empty list. */
export function useBookingRequests() {
  return useQuery({
    queryKey: getGetBookingWorkshopRequestsQueryKey(),
    queryFn: ({ signal }) =>
      getBookingWorkshopRequests(undefined, signal).catch((e: unknown): BookingDto[] => {
        if (isNotFound(e)) return [];
        throw e;
      }),
  });
}
