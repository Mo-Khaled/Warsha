/**
 * Floating tab bar: a 62px pill, 14px from the sides and 26px from the
 * bottom, clear glass (the content shows through) and the only resting shadow
 * in the app. The active tab is the accent colour on a frosted pill that keeps
 * it readable over any colour. Badges are red counts (pending requests).
 *
 * <Tabs tabBar={floatingTabBar({ index: House, jobs: Wrench })}> wires it to
 * expo-router; FloatingTabBar itself is presentational (used by the gallery).
 */
import { View } from 'react-native';
import type { BottomTabBarProps } from 'expo-router/tabs';
import { haptics } from '@/lib/haptics';
import { localizeDigits } from '@/lib/locale';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { Glass, floatShadow } from './Glass';
import { Icon, type AppIcon } from './Icon';
import { PressScale } from './PressScale';
import { Text } from './Text';

export const TAB_BAR_HEIGHT = 62;
export const TAB_BAR_BOTTOM = 26;
/** Bottom padding a tab screen's scroll content needs to clear the bar. */
export const TAB_BAR_SPACE = TAB_BAR_HEIGHT + TAB_BAR_BOTTOM + 16;

export interface TabItem {
  key: string;
  label: string;
  icon: AppIcon;
  badge?: number;
}

export function FloatingTabBar({ items, activeKey, onSelect, floating = true }: { items: TabItem[]; activeKey: string; onSelect: (key: string) => void; floating?: boolean }) {
  const { colors, scheme } = useTheme();
  return (
    <View accessibilityRole="tablist" style={[{ borderRadius: TAB_BAR_HEIGHT / 2 }, floatShadow(scheme), floating ? { position: 'absolute', left: 14, right: 14, bottom: TAB_BAR_BOTTOM } : null]}>
    <Glass radius={TAB_BAR_HEIGHT / 2} variant="clear" style={{ flexDirection: 'row', height: TAB_BAR_HEIGHT, padding: 4 }}>
      {items.map((item) => {
        const active = item.key === activeKey;
        const badge = item.badge && item.badge > 0 ? localizeDigits(item.badge > 99 ? '99+' : String(item.badge)) : null;
        return (
          <PressScale
            key={item.key}
            haptic={false}
            onPress={() => {
              if (!active) haptics.selection();
              onSelect(item.key);
            }}
            accessibilityRole="tab"
            accessibilityState={{ selected: active }}
            accessibilityLabel={badge ? `${item.label}, ${badge}` : item.label}
            style={{ flex: 1, borderRadius: (TAB_BAR_HEIGHT - 8) / 2, backgroundColor: active ? withAlpha(colors.background, scheme === 'dark' ? 0.6 : 0.7) : 'transparent', alignItems: 'center', justifyContent: 'center', gap: 2 }}
          >
            <View>
              <Icon icon={item.icon} size={24} color={active ? colors.accent : colors.textPrimary} weight="fill" />
              {badge ? (
                <View
                  style={{
                    position: 'absolute',
                    top: -6,
                    start: -10,
                    minWidth: 18,
                    height: 18,
                    paddingHorizontal: 4,
                    borderRadius: 9,
                    backgroundColor: colors.error,
                    alignItems: 'center',
                    justifyContent: 'center',
                  }}
                >
                  <Text weight={700} allowFontScaling={false} style={{ color: '#FFFFFF', fontSize: 11, lineHeight: 14 }}>
                    {badge}
                  </Text>
                </View>
              ) : null}
            </View>
            <Text weight={600} numberOfLines={1} maxFontSizeMultiplier={1.15} style={{ fontSize: 12, lineHeight: 16, color: active ? colors.accent : colors.textPrimary }}>
              {item.label}
            </Text>
          </PressScale>
        );
      })}
    </Glass>
    </View>
  );
}

/** Adapter for expo-router's <Tabs tabBar>. Labels come from each screen's `title`, badges from `tabBarBadge`. */
export function floatingTabBar(icons: Record<string, AppIcon>) {
  return function TabBar({ state, descriptors, emitter, navigateToTab }: BottomTabBarProps) {
    const items: TabItem[] = state.routes.map((route) => {
      const { options } = descriptors[route.key]!;
      const badge = typeof options.tabBarBadge === 'number' ? options.tabBarBadge : options.tabBarBadge ? Number(options.tabBarBadge) : undefined;
      return { key: route.key, label: options.title ?? route.name, icon: icons[route.name] ?? 'circle', badge };
    });
    const activeKey = state.routes[state.index]!.key;
    return (
      <FloatingTabBar
        items={items}
        activeKey={activeKey}
        onSelect={(key) => {
          const event = emitter.emit({ type: 'tabPress', target: key, canPreventDefault: true });
          if (key !== activeKey && !event.defaultPrevented) navigateToTab(key);
        }}
      />
    );
  };
}
