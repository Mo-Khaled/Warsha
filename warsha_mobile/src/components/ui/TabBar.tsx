/**
 * Floating tab bar: a 62px pill, 14px from the sides and 26px from the
 * bottom, clear glass (the content shows through) and the only resting shadow
 * in the app. The selection is a frosted "drop" that flows between tabs: its
 * leading edge springs ahead and the trailing edge catches up, so it stretches
 * and settles like water. It can also be dragged along the bar; letting go
 * selects the tab under it. Badges are red counts (pending requests).
 *
 * <Tabs tabBar={floatingTabBar({ index: House, jobs: Wrench })}> wires it to
 * expo-router; FloatingTabBar itself is presentational (used by the gallery).
 */
import { useEffect, useState } from 'react';
import { View, type LayoutChangeEvent } from 'react-native';
import type { BottomTabBarProps } from 'expo-router/tabs';
import { GestureDetector, usePanGesture } from 'react-native-gesture-handler';
import Animated, { useAnimatedStyle, useSharedValue, withSpring } from 'react-native-reanimated';
import { scheduleOnRN } from 'react-native-worklets';
import { haptics } from '@/lib/haptics';
import { localizeDigits } from '@/lib/locale';
import { useTheme } from '@/theme/ThemeProvider';
import { withAlpha } from '@/theme/color';
import { Glass, floatShadow } from './Glass';
import { Icon, useIsRTL, type AppIcon } from './Icon';
import { PressScale } from './PressScale';
import { Text } from './Text';

export const TAB_BAR_HEIGHT = 62;
export const TAB_BAR_BOTTOM = 26;
/** Bottom padding a tab screen's scroll content needs to clear the bar. */
export const TAB_BAR_SPACE = TAB_BAR_HEIGHT + TAB_BAR_BOTTOM + 16;

const PAD = 4;
/** The edge moving towards the new tab leads; the other one trails. */
const LEAD = { damping: 18, stiffness: 260, mass: 0.7 };
const TRAIL = { damping: 16, stiffness: 120, mass: 0.9 };

export interface TabItem {
  key: string;
  label: string;
  icon: AppIcon;
  badge?: number;
}

export function FloatingTabBar({ items, activeKey, onSelect, floating = true }: { items: TabItem[]; activeKey: string; onSelect: (key: string) => void; floating?: boolean }) {
  const { colors, scheme } = useTheme();
  const rtl = useIsRTL();
  const count = items.length;
  const activeIndex = Math.max(0, items.findIndex((i) => i.key === activeKey));
  // While dragging, the tab under the drop shows as active.
  const [hover, setHover] = useState<number | null>(null);
  const shown = hover ?? activeIndex;

  const barWidth = useSharedValue(0);
  const left = useSharedValue(0); // the drop's physical edges, in bar coordinates
  const right = useSharedValue(0);
  const lift = useSharedValue(0);
  const hovered = useSharedValue(-1);

  // Physical x of tab `index`'s left edge: tabs run right to left in Arabic.
  const slotLeft = (width: number, index: number) => {
    'worklet';
    const slot = (width - PAD * 2) / count;
    return PAD + (rtl ? count - 1 - index : index) * slot;
  };
  const flowTo = (width: number, index: number) => {
    'worklet';
    const slot = (width - PAD * 2) / count;
    const l = slotLeft(width, index);
    const r = l + slot;
    if (left.get() === right.get()) {
      left.set(l); // first layout: no animation
      right.set(r);
      return;
    }
    const forward = l > left.get();
    left.set(withSpring(l, forward ? TRAIL : LEAD));
    right.set(withSpring(r, forward ? LEAD : TRAIL));
  };

  useEffect(() => {
    if (barWidth.get() > 0) flowTo(barWidth.get(), activeIndex);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [activeIndex, rtl, count]);

  const onLayout = (e: LayoutChangeEvent) => {
    barWidth.set(e.nativeEvent.layout.width);
    left.set(0);
    right.set(0);
    flowTo(barWidth.get(), activeIndex);
  };

  const indexAt = (x: number) => {
    'worklet';
    const slot = (barWidth.get() - PAD * 2) / count;
    const visual = Math.min(count - 1, Math.max(0, Math.floor((x - PAD) / slot)));
    return rtl ? count - 1 - visual : visual;
  };
  const select = (index: number) => {
    setHover(null);
    const item = items[index];
    if (item) onSelect(item.key);
  };
  const tick = (index: number) => {
    setHover(index);
    haptics.selection();
  };

  const pan = usePanGesture({
    activeOffsetX: [-8, 8],
    failOffsetY: [-24, 24],
    onActivate: () => {
      'worklet';
      lift.set(withSpring(1, LEAD));
      hovered.set(-1);
    },
    onUpdate: (e) => {
      'worklet';
      const slot = (barWidth.get() - PAD * 2) / count;
      const l = Math.min(barWidth.get() - PAD - slot, Math.max(PAD, e.x - slot / 2));
      left.set(withSpring(l, LEAD));
      right.set(withSpring(l + slot, LEAD));
      const index = indexAt(e.x);
      if (index !== hovered.get()) {
        hovered.set(index);
        scheduleOnRN(tick, index);
      }
    },
    onDeactivate: (e) => {
      'worklet';
      lift.set(withSpring(0, TRAIL));
      const index = indexAt(e.x);
      flowTo(barWidth.get(), index);
      scheduleOnRN(select, index);
    },
  });

  const dropStyle = useAnimatedStyle(() => {
    const width = Math.max(0, right.get() - left.get());
    const slot = (barWidth.get() - PAD * 2) / count || 1;
    // Stretched drops get a little thinner, lifted ones a little bigger.
    const stretch = Math.min(1, Math.max(0, width / slot - 1));
    return {
      width,
      transform: [{ translateX: left.get() }, { scaleY: 1 - stretch * 0.14 + lift.get() * 0.08 }, { scaleX: 1 + lift.get() * 0.04 }],
    };
  });

  const dark = scheme === 'dark';
  return (
    <GestureDetector gesture={pan}>
      <View
        accessibilityRole="tablist"
        onLayout={onLayout}
        style={[{ borderRadius: TAB_BAR_HEIGHT / 2 }, floatShadow(scheme), floating ? { position: 'absolute', left: 14, right: 14, bottom: TAB_BAR_BOTTOM } : null]}
      >
        <Glass radius={TAB_BAR_HEIGHT / 2} variant="clear" style={{ flexDirection: 'row', height: TAB_BAR_HEIGHT, padding: PAD }}>
          {/* Laid out left to right in both languages: the drop is placed in physical x. */}
          <View pointerEvents="none" style={{ position: 'absolute', top: PAD, bottom: PAD, left: 0, right: 0, direction: 'ltr', flexDirection: 'row' }}>
            <Animated.View
              style={[
                {
                  height: '100%',
                  borderRadius: (TAB_BAR_HEIGHT - PAD * 2) / 2,
                  backgroundColor: withAlpha(colors.background, dark ? 0.6 : 0.7),
                  borderWidth: 1,
                  borderColor: dark ? 'rgba(255,255,255,0.14)' : 'rgba(255,255,255,0.9)',
                  shadowColor: '#000',
                  shadowOpacity: dark ? 0.35 : 0.1,
                  shadowRadius: 8,
                  shadowOffset: { width: 0, height: 2 },
                },
                dropStyle,
              ]}
            />
          </View>
          {items.map((item, index) => {
            const active = index === shown;
            const badge = item.badge && item.badge > 0 ? localizeDigits(item.badge > 99 ? '99+' : String(item.badge)) : null;
            return (
              <PressScale
                key={item.key}
                haptic={false}
                onPress={() => {
                  if (item.key !== activeKey) haptics.selection();
                  onSelect(item.key);
                }}
                accessibilityRole="tab"
                accessibilityState={{ selected: item.key === activeKey }}
                accessibilityLabel={badge ? `${item.label}, ${badge}` : item.label}
                style={{ flex: 1, alignItems: 'center', justifyContent: 'center', gap: 2 }}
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
    </GestureDetector>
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
