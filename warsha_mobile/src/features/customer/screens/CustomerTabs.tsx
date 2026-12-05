/**
 * Customer bottom tabs: Home, Vehicles, AI, Workshops, Bookings, on the
 * floating glass tab bar.
 */
import { useEffect } from 'react';
import { Tabs } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { floatingTabBar } from '@/components/ui';
import { CalendarCheck, Car, House, Sparkle, Storefront } from '@/components/ui/icons';
import { markLocationPromptIfDecided } from '@/lib/location';

const TabBar = floatingTabBar({ index: House, vehicles: Car, ai: Sparkle, workshops: Storefront, bookings: CalendarCheck });

export function CustomerTabsLayout() {
  const { t } = useTranslation();

  useEffect(() => {
    void markLocationPromptIfDecided();
  }, []);

  return (
    <Tabs backBehavior="firstRoute" tabBar={TabBar} screenOptions={{ headerShown: false }}>
      <Tabs.Screen name="index" options={{ title: t('home') }} />
      <Tabs.Screen name="vehicles" options={{ title: t('vehicles') }} />
      <Tabs.Screen name="ai" options={{ title: t('tabAsk') }} />
      <Tabs.Screen name="workshops" options={{ title: t('workshops') }} />
      <Tabs.Screen name="bookings" options={{ title: t('bookings') }} />
    </Tabs>
  );
}
