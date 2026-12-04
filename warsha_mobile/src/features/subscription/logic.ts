/** Subscription helpers shared by the customer and owner screens. */
import type { SubscriptionPlanDto, UserSubscriptionDto } from '@warsha/api';

/** Sentinel the backend uses for "unlimited" counters. */
export const UNLIMITED = 2147483647;

export const hasActiveSubscription = (s: UserSubscriptionDto | null | undefined) => !!s?.id && s.status === 'ACTIVE';

export const premiumPlan = (plans: SubscriptionPlanDto[] | undefined) => (plans ?? []).find((p) => p.tier === 'PREMIUM') ?? null;

/** Effective monthly price and percent saved on the yearly plan, or null when it doesn't save anything. */
export function yearlySavings(plan: Pick<SubscriptionPlanDto, 'monthlyPriceEgp' | 'yearlyPriceEgp'>): { price: number; percent: number } | null {
  const monthly = plan.monthlyPriceEgp ?? 0;
  const yearly = plan.yearlyPriceEgp ?? 0;
  if (monthly <= 0) return null;
  const ifMonthly = monthly * 12;
  if (ifMonthly <= yearly) return null;
  return { price: Math.round(yearly / 12), percent: Math.round(((ifMonthly - yearly) / ifMonthly) * 100) };
}
