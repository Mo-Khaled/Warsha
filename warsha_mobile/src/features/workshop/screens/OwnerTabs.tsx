/**
 * Workshop-owner bottom tabs on the floating glass bar: Home, Requests
 * (badge = pending requests), Jobs, Settings. Port of WorkshopShellScreen
 * (core/router/shell_screens.dart).
 */
import { Tabs } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { floatingTabBar } from '@/components/ui';
import { Gauge, Gear, Tray, Wrench } from '@/components/ui/icons';
import { useBookingRequests } from '../api';

const TabBar = floatingTabBar({ index: Gauge, requests: Tray, jobs: Wrench, settings: Gear });

export function OwnerTabsLayout() {
  const { t } = useTranslation();
  const requests = useBookingRequests();
  const pending = (requests.data ?? []).filter((b) => b.status === 'PENDING').length;

  return (
    <Tabs backBehavior="firstRoute" tabBar={TabBar} screenOptions={{ headerShown: false }}>
      <Tabs.Screen name="index" options={{ title: t('home') }} />
      <Tabs.Screen name="requests" options={{ title: t('bookingRequests'), tabBarBadge: pending || undefined }} />
      <Tabs.Screen name="jobs" options={{ title: t('jobs') }} />
      <Tabs.Screen name="settings" options={{ title: t('settings') }} />
    </Tabs>
  );
}
