import { ApiError } from '@warsha/api';
import {
  approvalBanner,
  branchAddress,
  buildPhoneNumbers,
  copyFirstDayToOpenDays,
  dateToTime,
  invalidDays,
  isCategorySelected,
  isMissingLocation,
  isNotFound,
  mainBranchOf,
  newPhoneEntry,
  parsePrice,
  phoneEntriesFrom,
  servicesByCategory,
  timeToDate,
  toggleCategory,
  toWorkingHoursRequest,
  validateWorkshopSelections,
  weekFromServer,
} from '../logic';
import { hasActiveSubscription, premiumPlan, yearlySavings } from '@/features/subscription/logic';

// The digit helpers load i18n, which reads saved prefs from native storage.
jest.mock('expo-sqlite/kv-store', () => ({
  __esModule: true,
  default: { getItemSync: jest.fn(() => null), setItemSync: jest.fn(), removeItemSync: jest.fn() },
}));

describe('dashboard', () => {
  it('maps approval status to a banner', () => {
    expect(approvalBanner('APPROVED')).toBeNull();
    expect(approvalBanner('REJECTED')?.action).toBe('contactUs');
    expect(approvalBanner('SUSPENDED')?.tone).toBe('error');
    expect(approvalBanner('NEEDS_CHANGES')?.action).toBe('editAndResubmit');
    expect(approvalBanner('PENDING')?.fallbackKey).toBe('workshopPendingApprovalMessage');
  });

  it('flags a missing location', () => {
    expect(isMissingLocation({ latitude: 1, longitude: 2, mapsUrl: 'x' })).toBe(false);
    expect(isMissingLocation({ latitude: 1, longitude: 2, mapsUrl: '  ' })).toBe(true);
    expect(isMissingLocation({ latitude: null, longitude: 2, mapsUrl: 'x' })).toBe(true);
  });

  it('treats 404 as not found', () => {
    expect(isNotFound(new ApiError('notFound', 'x', { status: 404 }))).toBe(true);
    expect(isNotFound(new ApiError('server', 'x', { status: 500 }))).toBe(false);
    expect(isNotFound(new Error('x'))).toBe(false);
  });
});

describe('working hours', () => {
  it('fills a week from the server', () => {
    const week = weekFromServer([{ dayOfWeek: 2, isClosed: true }, { dayOfWeek: 0, openTime: '08:30:00', closeTime: '17:00:00' }, { dayOfWeek: 9 }]);
    expect(week).toHaveLength(7);
    expect(week[0]).toEqual({ dayOfWeek: 0, isClosed: false, openTime: '08:30', closeTime: '17:00' });
    expect(week[2]?.isClosed).toBe(true);
    expect(week[3]?.openTime).toBe('09:00');
  });

  it('copies Monday to open days only and builds the request', () => {
    const week = weekFromServer([{ dayOfWeek: 0, openTime: '10:00', closeTime: '20:00' }, { dayOfWeek: 4, isClosed: true }]);
    const copied = copyFirstDayToOpenDays(week);
    expect(copied[1]?.openTime).toBe('10:00');
    expect(copied[4]).toEqual(week[4]);
    const req = toWorkingHoursRequest(copied);
    expect(req[4]).toEqual({ dayOfWeek: 4, isClosed: true, openTime: null, closeTime: null });
    expect(req[1]).toEqual({ dayOfWeek: 1, isClosed: false, openTime: '10:00', closeTime: '20:00' });
  });

  it('finds days that close before they open', () => {
    const week = weekFromServer([{ dayOfWeek: 1, openTime: '18:00', closeTime: '09:00' }, { dayOfWeek: 2, isClosed: true, openTime: '18:00', closeTime: '09:00' }]);
    expect(invalidDays(week)).toEqual([1]);
  });

  it('round-trips times', () => {
    expect(dateToTime(timeToDate('07:05'))).toBe('07:05');
  });
});

describe('workshop form', () => {
  it('builds phone numbers with landline area codes', () => {
    const landline = { ...newPhoneEntry('LANDLINE', ' 1234567 '), areaCode: '02' };
    expect(buildPhoneNumbers([newPhoneEntry('MOBILE', '010'), landline])).toEqual([
      { type: 'MOBILE', number: '010' },
      { type: 'LANDLINE', number: '021234567' },
    ]);
    expect(phoneEntriesFrom({ phoneNumbers: [] })).toHaveLength(1);
    expect(phoneEntriesFrom({ phoneNumbers: [{ number: '19000', type: 'HOTLINE' }] })[0]?.type).toBe('HOTLINE');
  });

  it('selects services by category', () => {
    const map = servicesByCategory([
      { id: 'a', categoryId: 'c1' },
      { id: 'b', categoryId: 'c1' },
      { id: 'c', categoryId: 'c2' },
      { id: 'd' },
    ]);
    let selected = toggleCategory(map.get('c1'), new Set(['a']));
    expect([...selected].sort()).toEqual(['a', 'b']);
    expect(isCategorySelected(map.get('c1'), selected)).toBe(true);
    selected = toggleCategory(map.get('c1'), selected);
    expect(selected.size).toBe(0);
    expect(isCategorySelected(undefined, selected)).toBe(false);
  });

  it('validates services and brands', () => {
    const none = new Set<string>();
    const one = new Set(['x']);
    expect(validateWorkshopSelections({ isCreate: true, serviceIds: none, brandIds: one, servesAllBrands: false })).toBe('selectAtLeastOneService');
    expect(validateWorkshopSelections({ isCreate: false, serviceIds: none, brandIds: none, servesAllBrands: false })).toBe('selectAtLeastOneBrand');
    expect(validateWorkshopSelections({ isCreate: true, serviceIds: one, brandIds: none, servesAllBrands: true })).toBeNull();
  });
});

describe('branches and subscription', () => {
  it('builds the main branch and addresses', () => {
    const main = mainBranchOf({ id: 'w', name: 'Shop', city: 'Cairo', street: 'Tahrir', phoneNumbers: [{ number: '010' }], isActive: true });
    expect(main.phoneNumber).toBe('010');
    expect(branchAddress(main)).toBe('Tahrir, Cairo');
    expect(branchAddress({ city: 'Giza' })).toBe('Giza');
    expect(branchAddress({})).toBeNull();
  });

  it('reads plans and savings', () => {
    expect(hasActiveSubscription({ id: 's', status: 'ACTIVE' })).toBe(true);
    expect(hasActiveSubscription({ status: 'ACTIVE' })).toBe(false);
    expect(premiumPlan([{ tier: 'FREE' }, { tier: 'PREMIUM', name: 'Pro' }])?.name).toBe('Pro');
    expect(yearlySavings({ monthlyPriceEgp: 100, yearlyPriceEgp: 1000 })).toEqual({ price: 83, percent: 17 });
    expect(yearlySavings({ monthlyPriceEgp: 100, yearlyPriceEgp: 1200 })).toBeNull();
    expect(yearlySavings({ monthlyPriceEgp: 0, yearlyPriceEgp: 0 })).toBeNull();
  });
});

describe('parsePrice', () => {
  it('reads Latin and Arabic digits with separators', () => {
    expect(parsePrice('1500')).toBe(1500);
    expect(parsePrice(' 1,250.50 ')).toBe(1250.5);
    expect(parsePrice('١٢٥٠')).toBe(1250);
    expect(parsePrice('٢٬٥٠٠٫٧٥')).toBe(2500.75);
  });
  it('rejects empty, zero, too large or malformed amounts', () => {
    expect(parsePrice('')).toBeNull();
    expect(parsePrice('0')).toBeNull();
    expect(parsePrice('2000000')).toBeNull();
    expect(parsePrice('12.345')).toBeNull();
    expect(parsePrice('abc')).toBeNull();
  });
});
