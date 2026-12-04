/**
 * Port of booking_launch_guard.dart: before opening Create Booking, make sure
 * the customer has a vehicle; otherwise offer to add one.
 */
import { Alert } from 'react-native';
import { router } from 'expo-router';
import { getGetVehicleQueryOptions } from '@warsha/api';
import { toast } from '@/components/ui';
import i18n from '@/i18n';
import { queryClient } from '@/lib/api';
import { errorMessage } from '@/lib/errors';

export async function startBooking(workshopId?: string): Promise<void> {
  const t = i18n.t.bind(i18n);
  try {
    const vehicles = await queryClient.fetchQuery({ ...getGetVehicleQueryOptions(), staleTime: 30_000 });
    if (vehicles.length > 0) {
      router.push({ pathname: '/customer/bookings/create', params: workshopId ? { workshopId } : {} });
      return;
    }
    Alert.alert(t('addVehicle'), t('addVehicleFirstToBook'), [
      { text: t('cancel'), style: 'cancel' },
      { text: t('addVehicle'), onPress: () => router.push('/customer/vehicles/add') },
    ]);
  } catch (e) {
    toast.error(errorMessage(e, t));
  }
}
