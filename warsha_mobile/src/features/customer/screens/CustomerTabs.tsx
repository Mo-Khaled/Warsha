/**
 * Customer bottom tabs. Port of CustomerShellScreen (core/router/shell_screens.dart):
 * Home, Vehicles, AI (centre), Workshops, Bookings. Standard tab bar for now;
 * the floating glass bar is left to the redesign.
 */
import { useEffect } from 'react';
import { Tabs } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { MaterialIcons } from '@expo/vector-icons';
import { markLocationPromptIfDecided } from '@/lib/location';
import { useTheme } from '@/theme/ThemeProvider';

type IconName = keyof typeof MaterialIcons.glyphMap;

export function CustomerTabsLayout() {
  const { t } = useTranslation();
  const { colors } = useTheme();

  useEffect(() => {
    void markLocationPromptIfDecided();
  }, []);

  const icon = (name: IconName) =>
    function TabIcon({ color, size }: { color: unknown; size: number }) {
      return <MaterialIcons name={name} color={color as string} size={size} />;
    };

  return (
    <Tabs
      backBehavior="firstRoute"
      screenOptions={{
        headerShown: false,
        tabBarActiveTintColor: colors.primary,
        tabBarInactiveTintColor: colors.textTertiary,
        tabBarStyle: { backgroundColor: colors.card, borderTopColor: colors.border },
      }}
    >
      <Tabs.Screen name="index" options={{ title: t('home'), tabBarIcon: icon('home') }} />
      <Tabs.Screen name="vehicles" options={{ title: t('vehicles'), tabBarIcon: icon('directions-car') }} />
      <Tabs.Screen name="ai" options={{ title: t('aiAssistant'), tabBarIcon: icon('smart-toy') }} />
      <Tabs.Screen name="workshops" options={{ title: t('workshops'), tabBarIcon: icon('store') }} />
      <Tabs.Screen name="bookings" options={{ title: t('bookings'), tabBarIcon: icon('calendar-month') }} />
    </Tabs>
  );
}
