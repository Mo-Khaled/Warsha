/**
 * Ports of subscription_plans_screen.dart, my_subscription_screen.dart and
 * go_pro_banner.dart. Store purchases (in_app_purchase) arrive with phase 5;
 * until then "Continue" explains that purchases aren't available yet.
 */
import { useState } from 'react';
import { I18nManager, Linking, Platform, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { LinearGradient } from 'expo-linear-gradient';
import { MaterialIcons } from '@expo/vector-icons';
import { useGetSubscriptionFeatures, useGetSubscriptionMy, useGetSubscriptionPlans, type SubscriptionPlanDto } from '@warsha/api';
import { AppButton, Card, ErrorView, InfoRow, LoadingView, PressScale, Screen, SectionHeader, Text, toast } from '@/components/ui';
import { localizeDigits } from '@/lib/locale';
import { localizePlanDescription, localizePlanFeature, localizeTier } from '@/lib/lookupLocalizations';
import { useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { formatDate } from '@/features/customer/screens/shared';
import { hasActiveSubscription, premiumPlan, UNLIMITED, yearlySavings } from './logic';

const STORE_SUBSCRIPTIONS_URL = Platform.select({
  ios: 'https://apps.apple.com/account/subscriptions',
  default: 'https://play.google.com/store/account/subscriptions',
});

/** Plans for the signed-in role, the current subscription and feature access (SubscriptionCubit.loadAll). */
function useSubscription() {
  const role = useAuthStore((s) => s.user?.role);
  const plans = useGetSubscriptionPlans({ role }, { query: { enabled: !!role } });
  const my = useGetSubscriptionMy();
  const features = useGetSubscriptionFeatures();
  const queries = [plans, my, features];
  return {
    plans: plans.data ?? [],
    my: my.data,
    features: features.data,
    isPending: queries.some((q) => q.isPending),
    error: queries.find((q) => q.error)?.error ?? null,
    refetch: () => Promise.all(queries.map((q) => q.refetch())),
  };
}

const egp = (n: number | undefined) => `EGP ${localizeDigits(Math.round(n ?? 0))}`;

export function SubscriptionPlansScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const sub = useSubscription();
  const [monthly, setMonthly] = useState(true);

  if (sub.isPending) return <Screen title={t('chooseYourPlan')}><LoadingView /></Screen>;
  if (sub.error) return <Screen title={t('chooseYourPlan')}><ErrorView error={sub.error} onRetry={() => void sub.refetch()} /></Screen>;

  const plan = premiumPlan(sub.plans);
  if (!plan) return <Screen title={t('chooseYourPlan')}><ErrorView message={t('noPlanAvailable')} /></Screen>;
  if (hasActiveSubscription(sub.my)) {
    return (
      <Screen title={t('chooseYourPlan')}>
        <ErrorView message={t('alreadyOnPlan', { plan: sub.my?.planName ?? 'Premium' })} />
      </Screen>
    );
  }
  const savings = yearlySavings(plan);

  return (
    <Screen title={t('chooseYourPlan')} scroll padding={20}>
      <View style={{ gap: 12 }}>
        <Text variant="headlineSmall" weight={800}>
          {t('unlockEverything')}
        </Text>
        {plan.description ? <Text style={{ color: colors.textMuted }}>{localizePlanDescription(plan.description)}</Text> : null}
        <View style={{ gap: 10, marginVertical: 8 }}>
          {(plan.features ?? []).map((f) => (
            <View key={f} className="flex-row items-center" style={{ gap: 10 }}>
              <MaterialIcons name="check-circle" size={18} color={colors.success} />
              <Text style={{ flex: 1 }}>{localizePlanFeature(f)}</Text>
            </View>
          ))}
        </View>
        <View className="flex-row" style={{ gap: 12 }}>
          <PriceCard label={t('monthly')} price={egp(plan.monthlyPriceEgp)} period={t('perMonth')} selected={monthly} onPress={() => setMonthly(true)} />
          <PriceCard
            label={t('yearly')}
            price={egp(plan.yearlyPriceEgp)}
            period={t('perYear')}
            badge={t('bestValue')}
            note={savings ? localizeDigits(t('yearlySavings', savings)) : undefined}
            selected={!monthly}
            onPress={() => setMonthly(false)}
          />
        </View>
        <View style={{ marginTop: 12 }}>
          <AppButton text={t('continueLabel')} onPress={() => buy(plan, monthly, t('purchasesUnavailable'))} />
        </View>
      </View>
    </Screen>
  );
}

/** Placeholder until the store purchase flow (phase 5). */
function buy(_plan: SubscriptionPlanDto, _monthly: boolean, unavailable: string) {
  toast.show(unavailable);
}

function PriceCard({ label, price, period, badge, note, selected, onPress }: { label: string; price: string; period: string; badge?: string; note?: string; selected: boolean; onPress: () => void }) {
  const { colors } = useTheme();
  return (
    <PressScale
      onPress={onPress}
      accessibilityRole="radio"
      accessibilityState={{ selected }}
      style={{ flex: 1, padding: 16, gap: 4, borderRadius: 16, borderWidth: 2, borderColor: selected ? colors.primary : colors.border, backgroundColor: colors.card }}
    >
      <Text weight={700}>{label}</Text>
      <Text weight={800} style={{ fontSize: 22 }}>
        {price}
      </Text>
      <Text style={{ color: colors.textMuted, fontSize: 12 }}>{period}</Text>
      {badge ? (
        <Text weight={700} style={{ color: colors.primary, fontSize: 12 }}>
          {badge}
        </Text>
      ) : null}
      {note ? <Text style={{ color: colors.success, fontSize: 12 }}>{note}</Text> : null}
    </PressScale>
  );
}

export function MySubscriptionScreen() {
  const { t } = useTranslation();
  const sub = useSubscription();

  if (sub.isPending) return <Screen title={t('mySubscription')}><LoadingView /></Screen>;
  if (sub.error) return <Screen title={t('mySubscription')}><ErrorView error={sub.error} onRetry={() => void sub.refetch()} /></Screen>;

  const my = sub.my;
  const active = hasActiveSubscription(my);
  const plan = sub.plans.find((p) => p.name === my?.planName);
  const yearly = my?.billingCycle === 'YEARLY';
  const price = plan ? `${egp(yearly ? plan.yearlyPriceEgp : plan.monthlyPriceEgp)}${yearly ? t('perYear') : t('perMonth')}` : null;
  const remaining = sub.features?.remainingAiMessages ?? 0;

  return (
    <Screen title={t('mySubscription')} scroll padding={20}>
      <View style={{ gap: 16 }}>
        <Card>
          <Text variant="titleLarge" weight={800}>
            {my?.planName ?? t('planSuffix', { tier: localizeTier(my?.tier ?? 'FREE') })}
          </Text>
          {price ? <Text style={{ marginTop: 4 }}>{price}</Text> : null}
        </Card>
        <SectionHeader label={t('subscriptionDetails')} />
        <Card>
          {my?.startDate ? <InfoRow icon="calendar-today" label={t('startedLabel')} value={formatDate(my.startDate)} /> : null}
          {my?.endDate ? <InfoRow icon="event-repeat" label={t('nextBilling')} value={formatDate(my.endDate)} /> : null}
          <InfoRow icon="smart-toy" label={t('remainingAiMessages')} value={remaining === UNLIMITED ? t('unlimited') : localizeDigits(remaining)} />
        </Card>
        <AppButton
          text={t('managePlan')}
          onPress={() =>
            // Apple and Google own cancellation; open their subscription page.
            active ? void Linking.openURL(STORE_SUBSCRIPTIONS_URL).catch(() => undefined) : router.push('/subscription/plans')
          }
        />
      </View>
    </Screen>
  );
}

/** "Go Pro" entry point; hidden while loading and once subscribed. */
export function GoProBanner() {
  const { t } = useTranslation();
  const { colors } = useTheme();
  const my = useGetSubscriptionMy();
  if (!my.isSuccess || hasActiveSubscription(my.data)) return null;
  return (
    <PressScale onPress={() => router.push('/subscription/plans')} accessibilityRole="button" accessibilityLabel={t('goPro')}>
      <LinearGradient colors={[colors.glowBlue, '#1E1B4B']} start={{ x: 0, y: 0 }} end={{ x: 1, y: 1 }} style={{ borderRadius: 16, padding: 16, flexDirection: 'row', alignItems: 'center', gap: 12 }}>
        <MaterialIcons name="workspace-premium" size={28} color="#FFFFFF" />
        <View style={{ flex: 1 }}>
          <Text weight={800} style={{ color: '#FFFFFF', fontSize: 16 }}>
            {t('goPro')}
          </Text>
          <Text style={{ color: '#FFFFFFCC', fontSize: 12 }}>{t('goProSubtitle')}</Text>
        </View>
        <MaterialIcons name="chevron-right" size={22} color="#FFFFFF" style={{ transform: [{ scaleX: I18nManager.isRTL ? -1 : 1 }] }} />
      </LinearGradient>
    </PressScale>
  );
}
