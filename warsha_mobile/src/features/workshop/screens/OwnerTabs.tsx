/**
 * Workshop-owner bottom tabs. Port of WorkshopShellScreen
 * (core/router/shell_screens.dart): Home, Requests, Jobs, Settings.
 * Standard tab bar for now; the floating glass bar is left to the redesign.
 */
import { Tabs } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { MaterialIcons } from '@expo/vector-icons';
import { useTheme } from '@/theme/ThemeProvider';

type IconName = keyof typeof MaterialIcons.glyphMap;

export function OwnerTabsLayout() {
  const { t } = useTranslation();
  const { colors } = useTheme();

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
      <Tabs.Screen name="requests" options={{ title: t('bookingRequests'), tabBarIcon: icon('calendar-today') }} />
      <Tabs.Screen name="jobs" options={{ title: t('jobs'), tabBarIcon: icon('build') }} />
      <Tabs.Screen name="settings" options={{ title: t('settings'), tabBarIcon: icon('settings') }} />
    </Tabs>
  );
}
