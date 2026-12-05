/**
 * Paywall, my subscription and the Go Pro entry. The paywall: crown eyebrow,
 * a large headline, the plan's features with check tiles, yearly and monthly
 * as stacked radio cards (selected one outlined), and continue with the
 * renewal terms in the bottom bar. No gradients. Ports of
 * subscription_plans_screen.dart, my_subscription_screen.dart and
 * go_pro_banner.dart. Store purchases (in_app_purchase) arrive with phase 5;
 * until then "Continue" explains that purchases aren't available yet.
 */
import { useState } from 'react';
import { Linking, Platform, View } from 'react-native';
import { router } from 'expo-router';
import { useTranslation } from 'react-i18next';
import { useGetSubscriptionFeatures, useGetSubscriptionMy, useGetSubscriptionPlans, type SubscriptionPlanDto } from '@warsha/api';
import { AppButton, Badge, BottomActionBar, Card, ErrorView, Icon, IconTile, InfoRow, ListGroup, LoadingView, PressScale, Screen, SectionHeader, Text, toast } from '@/components/ui';
import { CalendarCheck, CaretRight, Check, Crown, Sparkle } from '@/components/ui/icons';
import { localizeDigits } from '@/lib/locale';
import { localizePlanDescription, localizePlanFeature, localizeTier } from '@/lib/lookupLocalizations';
import { useAuthStore } from '@/stores/auth';
import { useTheme } from '@/theme/ThemeProvider';
import { formatDate } from '@/features/customer/screens/shared';
import i18n from '@/i18n';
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

const egp = (n: number | undefined) => i18n.t('priceEgp', { n: localizeDigits(Math.round(n ?? 0)) });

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
  const renewal = monthly ? `${egp(plan.monthlyPriceEgp)}${t('perMonth')}` : `${egp(plan.yearlyPriceEgp)}${t('perYear')}`;

  return (
    <Screen
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <View style={{ gap: 10 }}>
            <AppButton text={t('continueLabel')} onPress={() => buy(plan, monthly, t('purchasesUnavailable'))} />
            <Text style={{ color: colors.textTertiary, fontSize: 12, lineHeight: 17, textAlign: 'center' }}>{t('renewsNote', { price: renewal })}</Text>
          </View>
        </BottomActionBar>
      }
    >
      <View style={{ gap: 16 }}>
        <View>
          <View className="flex-row items-center" style={{ gap: 6 }}>
            <Icon icon={Crown} size={18} color={colors.warning} weight="fill" />
            <Text weight={600} style={{ fontSize: 15 }}>
              {plan.name || t('premiumPlanName')}
            </Text>
          </View>
          <Text variant="largeTitle" style={{ marginTop: 6 }}>
            {t('unlockEverything')}
          </Text>
          {plan.description ? <Text style={{ color: colors.textSecondary, fontSize: 15, lineHeight: 21, marginTop: 6 }}>{localizePlanDescription(plan.description)}</Text> : null}
        </View>

        {(plan.features ?? []).length > 0 ? (
          <Card>
            <View style={{ gap: 14 }}>
              {(plan.features ?? []).map((f) => (
                <View key={f} className="flex-row items-center" style={{ gap: 12 }}>
                  <IconTile icon={Check} size={32} color={colors.success} />
                  <Text weight={500} style={{ flex: 1, fontSize: 16 }}>
                    {localizePlanFeature(f)}
                  </Text>
                </View>
              ))}
            </View>
          </Card>
        ) : null}

        <View style={{ gap: 10 }} accessibilityRole="radiogroup">
          <PlanOption
            label={t('yearly')}
            note={savings ? t('perMonthEquivalent', { price: localizeDigits(savings.price) }) : undefined}
            badge={savings ? t('savePercent', { percent: localizeDigits(savings.percent) }) : undefined}
            price={egp(plan.yearlyPriceEgp)}
            selected={!monthly}
            onPress={() => setMonthly(false)}
          />
          <PlanOption label={t('monthly')} note={t('cancelAnytime')} price={egp(plan.monthlyPriceEgp)} selected={monthly} onPress={() => setMonthly(true)} />
        </View>
      </View>
    </Screen>
  );
}

/** Placeholder until the store purchase flow (phase 5). */
function buy(_plan: SubscriptionPlanDto, _monthly: boolean, unavailable: string) {
  toast.show(unavailable);
}

function PlanOption({ label, note, badge, price, selected, onPress }: { label: string; note?: string; badge?: string; price: string; selected: boolean; onPress: () => void }) {
  const { colors } = useTheme();
  return (
    <PressScale profile="card" haptic onPress={onPress} accessibilityRole="radio" accessibilityState={{ selected }} accessibilityLabel={`${label}, ${price}`}>
      <View
        className="flex-row items-center"
        style={{ gap: 14, padding: 16, borderRadius: 22, backgroundColor: colors.card, borderWidth: 2, borderColor: selected ? colors.textPrimary : 'transparent' }}
      >
        <View
          style={{
            width: 24,
            height: 24,
            borderRadius: 12,
            borderWidth: selected ? 0 : 2,
            borderColor: colors.textTertiary,
            backgroundColor: selected ? colors.primary : 'transparent',
            alignItems: 'center',
            justifyContent: 'center',
          }}
        >
          {selected ? <Icon icon={Check} size={14} color={colors.onPrimary} weight="bold" /> : null}
        </View>
        <View style={{ flex: 1 }}>
          <View className="flex-row items-center" style={{ gap: 8 }}>
            <Text variant="headline" weight={700}>
              {label}
            </Text>
            {badge ? <Badge label={badge} tone="solid" size="small" /> : null}
          </View>
          {note ? <Text style={{ color: colors.textSecondary, fontSize: 14, marginTop: 2 }}>{note}</Text> : null}
        </View>
        <Text weight={700} style={{ fontSize: 18 }}>
          {price}
        </Text>
      </View>
    </PressScale>
  );
}

export function MySubscriptionScreen() {
  const { t } = useTranslation();
  const { colors } = useTheme();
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
    <Screen
      title={t('mySubscription')}
      scroll
      padding={20}
      footer={
        <BottomActionBar>
          <AppButton
            text={t('managePlan')}
            onPress={() =>
              // Apple and Google own cancellation; open their subscription page.
              active ? void Linking.openURL(STORE_SUBSCRIPTIONS_URL).catch(() => undefined) : router.push('/subscription/plans')
            }
          />
        </BottomActionBar>
      }
    >
      <View style={{ gap: 8 }}>
        <Card>
          <View className="flex-row items-center" style={{ gap: 14 }}>
            <IconTile icon={Crown} size={52} color={active ? colors.warning : undefined} />
            <View style={{ flex: 1 }}>
              <Text variant="title2" weight={700}>
                {my?.planName ?? t('planSuffix', { tier: localizeTier(my?.tier ?? 'FREE') })}
              </Text>
              {price ? <Text style={{ color: colors.textSecondary, fontSize: 15, marginTop: 2 }}>{price}</Text> : null}
            </View>
            {active ? <Badge label={t('active')} tone="filled" size="small" /> : null}
          </View>
        </Card>
        <SectionHeader label={t('subscriptionDetails')} />
        <ListGroup>
          {my?.startDate ? <InfoRow icon={CalendarCheck} label={t('startedLabel')} value={formatDate(my.startDate)} /> : null}
          {my?.endDate ? <InfoRow icon={CalendarCheck} label={t('nextBilling')} value={formatDate(my.endDate)} /> : null}
          <InfoRow icon={Sparkle} label={t('remainingAiMessages')} value={remaining === UNLIMITED ? t('unlimited') : localizeDigits(remaining)} />
        </ListGroup>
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
    <Card inverted onPress={() => router.push('/subscription/plans')} accessibilityLabel={t('goPro')}>
      <View className="flex-row items-center" style={{ gap: 12 }}>
        <Icon icon={Crown} size={26} color={colors.warning} weight="fill" />
        <View style={{ flex: 1 }}>
          <Text weight={700} style={{ color: colors.onPrimary, fontSize: 16 }}>
            {t('goPro')}
          </Text>
          <Text style={{ color: colors.onPrimary, opacity: 0.75, fontSize: 13 }}>{t('goProSubtitle')}</Text>
        </View>
        <Icon icon={CaretRight} size={18} color={colors.onPrimary} directional />
      </View>
    </Card>
  );
}
