/**
 * Three swipeable intro pages. Instead of an icon in a circle, each page
 * shows a real slice of the app (search results, a booking card, the repair
 * tracker). Each page carries one accent colour from the service palette,
 * used sparingly: the preview's icon tile, done checks and the active dot.
 */
import { useRef, useState } from 'react';
import { FlatList, useWindowDimensions, View, type ListViewToken } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useSafeAreaInsets } from 'react-native-safe-area-context';
import { AppButton, BottomActionBar, Card, Divider, Icon, JobTracker, PressScale, StatusChip, Text, type AppIcon } from '@/components/ui';
import { CalendarCheck, Car, Check, Circle, FlagCheckered, MagnifyingGlass, MapPin, Star, Wrench } from '@/components/ui/icons';
import { haptics } from '@/lib/haptics';
import { localizeDigits } from '@/lib/locale';
import { prefs, PrefKey } from '@/lib/storage';
import { useTheme } from '@/theme/ThemeProvider';
import { categoryColors } from '@/theme/tokens';
import { withAlpha } from '@/theme/color';

type PageKey = 'search' | 'book' | 'track';
type Page = { key: PageKey; title: string; description: string; accent: string };

export function OnboardingScreen() {
  const { t } = useTranslation();
  const { colors, scheme } = useTheme();
  const { width } = useWindowDimensions();
  const insets = useSafeAreaInsets();
  const listRef = useRef<FlatList<Page>>(null);
  const [current, setCurrent] = useState(0);
  const palette = categoryColors[scheme];

  const pages: Page[] = [
    { key: 'search', title: t('onboardingTitle1'), description: t('onboardingDesc1'), accent: palette.ac },
    { key: 'book', title: t('onboardingTitle2'), description: t('onboardingDesc2'), accent: palette.inspection },
    { key: 'track', title: t('onboardingTitle3'), description: t('onboardingDesc3'), accent: palette.tires },
  ];
  const isLast = current === pages.length - 1;

  // FlatList requires a stable onViewableItemsChanged; setCurrent is stable.
  const [onViewable] = useState(() => ({ viewableItems }: { viewableItems: ListViewToken[] }) => {
    const first = viewableItems[0];
    if (first?.index != null) setCurrent(first.index);
  });

  const next = () => {
    haptics.light();
    listRef.current?.scrollToIndex({ index: current + 1, animated: true });
  };

  const finish = () => {
    haptics.light();
    prefs.setBool(PrefKey.onboardingCompleted, true);
    router.replace('/login');
  };

  return (
    <View style={{ flex: 1, backgroundColor: colors.background, paddingTop: insets.top }}>
      <View className="flex-row" style={{ justifyContent: 'flex-start', paddingHorizontal: 20, minHeight: 44 }}>
        {!isLast ? (
          <PressScale onPress={finish} haptic={false} accessibilityRole="button" style={{ minHeight: 44, justifyContent: 'center' }}>
            <Text weight={500} style={{ fontSize: 16, color: colors.textSecondary }}>
              {t('skip')}
            </Text>
          </PressScale>
        ) : null}
      </View>
      <FlatList
        ref={listRef}
        data={pages}
        horizontal
        pagingEnabled
        showsHorizontalScrollIndicator={false}
        keyExtractor={(p) => p.key}
        onViewableItemsChanged={onViewable}
        viewabilityConfig={{ itemVisiblePercentThreshold: 60 }}
        renderItem={({ item, index }) => (
          <View style={{ width, paddingHorizontal: 20, paddingTop: 8 }}>
            {item.key === 'search' ? <SearchPreview accent={item.accent} /> : item.key === 'book' ? <BookingPreview accent={item.accent} /> : <TrackPreview accent={item.accent} />}
            <Text accessibilityRole="header" variant="title" style={{ marginTop: 32 }}>
              {item.title}
            </Text>
            <Text variant="body" style={{ color: colors.textSecondary, marginTop: 10, fontSize: 17, lineHeight: 26 }}>
              {item.description}
            </Text>
            <View className="flex-row" style={{ gap: 6, marginTop: 24 }} accessibilityRole="progressbar" accessibilityValue={{ min: 1, max: pages.length, now: index + 1 }}>
              {pages.map((p, i) => (
                <View key={p.key} style={{ width: i === index ? 24 : 8, height: 8, borderRadius: 4, backgroundColor: i === index ? item.accent : colors.cardHighlightStrong }} />
              ))}
            </View>
          </View>
        )}
        contentContainerStyle={{ paddingBottom: 132 }}
      />
      <View style={{ position: 'absolute', left: 0, right: 0, bottom: 0 }}>
        <BottomActionBar>
          <AppButton text={isLast ? t('getStarted') : t('next')} onPress={isLast ? finish : next} />
        </BottomActionBar>
      </View>
    </View>
  );
}

/** Rounded icon tile tinted with the page accent. */
function AccentTile({ icon, accent }: { icon: AppIcon; accent: string }) {
  return (
    <View style={{ width: 34, height: 34, borderRadius: 11, backgroundColor: withAlpha(accent, 0.16), alignItems: 'center', justifyContent: 'center' }}>
      <Icon icon={icon} size={19} color={accent} weight="fill" />
    </View>
  );
}

function SearchPreview({ accent }: { accent: string }) {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const shops = [
    { name: t('obShop1'), rating: '4.8', km: '1.2' },
    { name: t('obShop2'), rating: '4.6', km: '2.5' },
  ];
  return (
    <Card padding={20} accessibilityLabel={t('onboardingTitle1')}>
      <View className="flex-row items-center" style={{ gap: 10, backgroundColor: colors.cardHighlight, borderRadius: 14, paddingHorizontal: 14, minHeight: 46 }}>
        <Icon icon={MagnifyingGlass} size={19} color={colors.textSecondary} weight="bold" />
        <Text style={{ fontSize: 16 }}>{t('obSearchQuery')}</Text>
      </View>
      {shops.map((s, i) => (
        <View key={s.name}>
          {i > 0 ? <Divider /> : null}
          <View className="flex-row items-center" style={{ gap: 12, paddingVertical: 14 }}>
            <AccentTile icon={Wrench} accent={accent} />
            <View style={{ flex: 1 }}>
              <Text weight={600} style={{ fontSize: 17 }}>
                {s.name}
              </Text>
              <View className="flex-row items-center" style={{ gap: 4, marginTop: 2 }}>
                <Icon icon={MapPin} size={14} color={colors.textTertiary} />
                <Text style={{ color: colors.textSecondary, fontSize: 14 }}>{t('obDistance', { km: localizeDigits(s.km) })}</Text>
              </View>
            </View>
            <View className="flex-row items-center" style={{ gap: 4 }}>
              <Icon icon={Star} size={15} color={colors.textPrimary} weight="fill" />
              <Text weight={600} style={{ fontSize: 15 }}>
                {localizeDigits(s.rating)}
              </Text>
            </View>
          </View>
        </View>
      ))}
    </Card>
  );
}

function BookingPreview({ accent }: { accent: string }) {
  const { t } = useTranslation();
  const { colors, scheme } = useTheme();
  // The dark palette's accents are light, so the check on them is dark.
  const onAccent = scheme === 'dark' ? '#000000' : '#FFFFFF';
  const steps = [
    { label: t('obPickedService'), done: true },
    { label: t('obPickedTime'), done: true },
    { label: t('obWorkshopConfirms'), done: false },
  ];
  return (
    <Card padding={20} accessibilityLabel={t('onboardingTitle2')}>
      <View className="flex-row items-center" style={{ gap: 10 }}>
        <AccentTile icon={CalendarCheck} accent={accent} />
        <Text weight={600} style={{ flex: 1, fontSize: 17 }}>
          {t('obYourBooking')}
        </Text>
        <StatusChip status="CONFIRMED" size="small" />
      </View>
      <Text variant="title" style={{ marginTop: 14 }}>
        {t('obBookingTime')}
      </Text>
      <Text style={{ color: colors.textSecondary, fontSize: 15, marginTop: 2, marginBottom: 14 }}>{t('obBookingWhere')}</Text>
      <Divider />
      <View style={{ gap: 10, marginTop: 14 }}>
        {steps.map((s) => (
          <View key={s.label} className="flex-row items-center" style={{ gap: 12 }}>
            <View style={{ width: 28, height: 28, borderRadius: 14, backgroundColor: s.done ? accent : colors.cardHighlight, alignItems: 'center', justifyContent: 'center' }}>
              <Icon icon={s.done ? Check : Circle} size={s.done ? 15 : 12} color={s.done ? onAccent : colors.textTertiary} weight="bold" />
            </View>
            <Text weight={s.done ? 600 : 400} style={{ fontSize: 16, color: s.done ? colors.textPrimary : colors.textTertiary }}>
              {s.label}
            </Text>
          </View>
        ))}
      </View>
    </Card>
  );
}

function TrackPreview({ accent }: { accent: string }) {
  const { t } = useTranslation();
  return (
    <Card padding={20} accessibilityLabel={t('onboardingTitle3')}>
      <View className="flex-row items-center" style={{ gap: 10, marginBottom: 16 }}>
        <AccentTile icon={Wrench} accent={accent} />
        <Text weight={600} style={{ flex: 1, fontSize: 17 }}>
          {t('obRepairProgress')}
        </Text>
        <StatusChip status="IN_PROGRESS" size="small" />
      </View>
      <JobTracker
        current={1}
        steps={[
          { key: 'arrived', title: t('obCarArrived'), subtitle: t('obCarArrivedAt'), icon: Car },
          { key: 'repair', title: t('obRepairing'), subtitle: t('obRepairingNote'), icon: Wrench },
          { key: 'ready', title: t('obReady'), icon: FlagCheckered },
        ]}
      />
    </Card>
  );
}
