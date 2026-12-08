import { ApiError, ApiErrorCode, type BookingDto, type WorkshopDto } from '@warsha/api';
import {
  aiDailyLimit,
  bookingDateRange,
  canCancelBooking,
  canReviewBooking,
  filterBookings,
  hoursFor,
  serverDayOf,
  timeSlots,
  toApiDate,
  toApiTime,
  upcomingBooking,
  validateReview,
} from '../bookings';
import {
  buildPlateNumber,
  formatMileageInput,
  formatPlateNumber,
  modelYears,
  parseMileage,
  sanitizePlateDigits,
  sanitizePlateLetters,
  splitPlateNumber,
  validatePlate,
  vehicleDisplayName,
} from '../vehicles';
import {
  directionsUrl,
  isMapsLink,
  filterAndSortWorkshops,
  NO_FILTERS,
  pickFeaturedWorkshop,
  recommendWorkshops,
  workshopDistanceKm,
  type FilterContext,
} from '../workshops';

jest.mock('expo-sqlite/kv-store', () => ({
  __esModule: true,
  default: { getItemSync: jest.fn(() => null), setItemSync: jest.fn(), removeItemSync: jest.fn() },
}));

describe('plates', () => {
  it('validates like the Flutter form', () => {
    expect(validatePlate('', '')).toBeNull();
    expect(validatePlate('', '12')).toBe('plateLetterRequired');
    expect(validatePlate('أب', '')).toBe('plateNumberRequired');
    expect(validatePlate('أبجد', '1')).toBe('plateTooManyLetters');
    expect(validatePlate('أ', '12345')).toBe('plateTooManyDigits');
    expect(validatePlate('أ ب ج', '١٢٣٤')).toBeNull();
  });

  it('sanitizes, builds, splits and formats', () => {
    expect(sanitizePlateLetters('أbب1 ج')).toBe('أب ج');
    expect(sanitizePlateDigits('1a٢ 3')).toBe('1٢ 3');
    expect(buildPlateNumber('أ ب ج', '12 34')).toBe('أبج 1234');
    expect(buildPlateNumber(' ', '')).toBeNull();
    expect(splitPlateNumber('أبج 1234')).toEqual({ letters: 'أبج', numbers: '1234' });
    expect(formatPlateNumber('أبج 1234')).toBe('أ ب ج  1234');
  });

  it('handles mileage and years', () => {
    expect(formatMileageInput('12a3456')).toBe('123,456');
    expect(parseMileage('123,456')).toBe(123456);
    expect(parseMileage('')).toBeNull();
    const years = modelYears(new Date(2026, 0, 1));
    expect(years[0]).toBe(2027);
    expect(years[years.length - 1]).toBe(1970);
  });

  it('names vehicles in the app language', () => {
    const v = { brandName: 'Toyota', brandNameAr: 'تويوتا', modelName: 'Corolla', modelNameAr: null };
    expect(vehicleDisplayName(v, 'en')).toBe('Toyota Corolla');
    expect(vehicleDisplayName(v, 'ar')).toBe('تويوتا Corolla');
  });
});

describe('workshops', () => {
  const ws = (o: Partial<WorkshopDto>): WorkshopDto => ({ id: o.name ?? undefined, ratingAverage: 4, isOpen: true, ...o });
  const ctx = (o: Partial<FilterContext> = {}): FilterContext => ({
    query: '',
    categoryServiceIds: null,
    filters: NO_FILTERS,
    favoriteIds: new Set(),
    user: null,
    ...o,
  });

  it('pins featured first, then sorts by rating', () => {
    const list = [ws({ name: 'a', ratingAverage: 3 }), ws({ name: 'b', ratingAverage: 5 }), ws({ name: 'c', ratingAverage: 2, isFeatured: true })];
    expect(filterAndSortWorkshops(list, ctx()).map((w) => w.name)).toEqual(['c', 'b', 'a']);
  });

  it('ranks workshops that finish jobs through Warsha above equally rated ones', () => {
    const list = [ws({ name: 'off-app', ratingAverage: 4.5 }), ws({ name: 'busy', ratingAverage: 4.5, completedJobsCount: 40 }), ws({ name: 'top', ratingAverage: 4.9, completedJobsCount: 0 })];
    expect(filterAndSortWorkshops(list, ctx()).map((w) => w.name)).toEqual(['busy', 'top', 'off-app']);
  });

  it('applies each filter', () => {
    const list = [
      ws({ name: 'Alpha', ratingAverage: 4.6, serviceIds: ['s1'] }),
      ws({ name: 'Beta', isOpen: false, isPremium: true }),
      ws({ name: 'Gamma', latitude: 30.05, longitude: 31.24 }),
    ];
    const names = (c: FilterContext) => filterAndSortWorkshops(list, c).map((w) => w.name);
    expect(names(ctx({ query: 'alp' }))).toEqual(['Alpha']);
    expect(names(ctx({ categoryServiceIds: new Set(['s1']) }))).toEqual(['Alpha']);
    expect(names(ctx({ filters: { ...NO_FILTERS, minRating: true } }))).toEqual(['Alpha']);
    expect(names(ctx({ filters: { ...NO_FILTERS, openNow: true } }))).not.toContain('Beta');
    expect(names(ctx({ filters: { ...NO_FILTERS, premium: true } }))).toEqual(['Beta']);
    expect(names(ctx({ filters: { ...NO_FILTERS, favoritesOnly: true }, favoriteIds: new Set(['Gamma']) }))).toEqual(['Gamma']);
    expect(names(ctx({ filters: { ...NO_FILTERS, nearby: true }, user: { latitude: 30.06, longitude: 31.25 } }))).toEqual(['Gamma']);
  });

  it('uses the closest active branch, or the server distance', () => {
    const user = { latitude: 30, longitude: 31 };
    const w = ws({ latitude: 31, longitude: 31, branches: [{ isActive: true, latitude: 30.01, longitude: 31 }, { isActive: false, latitude: 30, longitude: 31 }] });
    expect(workshopDistanceKm(w, user)).toBeCloseTo(1.11, 1);
    expect(workshopDistanceKm(ws({ distanceKm: 7 }), null)).toBe(7);
    expect(workshopDistanceKm(ws({}), null)).toBeNull();
  });

  it('picks the featured workshop and recommendations', () => {
    expect(pickFeaturedWorkshop([])).toBeNull();
    expect(pickFeaturedWorkshop([ws({ name: 'a', ratingAverage: 5 }), ws({ name: 'b', isFeatured: true })])?.name).toBe('b');
    expect(pickFeaturedWorkshop([ws({ name: 'a', ratingAverage: 3 }), ws({ name: 'b', ratingAverage: 4 })])?.name).toBe('b');
    const rec = recommendWorkshops(
      [
        ws({ name: 'x', approvalStatus: 'APPROVED', serviceIds: ['brakes'], ratingAverage: 4 }),
        ws({ name: 'y', approvalStatus: 'PENDING', serviceIds: ['brakes'] }),
        ws({ name: 'z', approvalStatus: 'approved', serviceIds: ['tires'] }),
        ws({ name: 'w', approvalStatus: 'APPROVED' }),
        ws({ name: 'v', approvalStatus: 'approved', serviceIds: ['tires', 'pads'], ratingAverage: 4.5 }),
      ],
      new Set(['brakes', 'pads']),
    );
    // Only workshops that offer a wanted service: the API rejects the rest.
    expect(rec.map((w) => w.name)).toEqual(['v', 'x']);
  });

  it('builds directions links', () => {
    expect(directionsUrl(ws({ mapsUrl: ' https://maps.app.goo.gl/x ' }))).toBe('https://maps.app.goo.gl/x');
    // A non-map link (e.g. a WhatsApp chat) is never opened from Directions.
    expect(directionsUrl(ws({ mapsUrl: 'https://wa.me/2010', latitude: 1, longitude: 2 }))).toContain('query=1,2');
    expect(directionsUrl(ws({ latitude: 1, longitude: 2 }))).toContain('query=1,2');
    expect(directionsUrl(ws({}))).toBeNull();
  });

  it('accepts only map links', () => {
    for (const ok of ['https://www.google.com/maps/place/x', 'https://maps.google.com.eg/?q=1', 'https://maps.apple.com/?ll=1', 'https://waze.com/ul', '', null]) {
      expect(isMapsLink(ok)).toBe(true);
    }
    for (const bad of ['https://wa.me/2010', 'https://www.google.com/search?q=1', 'https://maps.google.com.evil.io/', 'maps.google.com', 'tel:0100']) {
      expect(isMapsLink(bad)).toBe(false);
    }
  });
});

describe('bookings, reviews, AI', () => {
  const b = (status: string, bookingDate: string): BookingDto => ({ id: `${status}-${bookingDate}`, status, bookingDate });

  it('finds the upcoming booking and filters', () => {
    const list = [b('COMPLETED', '2026-01-01'), b('CONFIRMED', '2026-03-01'), b('PENDING', '2026-02-01'), b('REJECTED', '2025-01-01')];
    const jan = new Date(2026, 0, 15);
    expect(upcomingBooking(list, jan)?.bookingDate).toBe('2026-02-01');
    // A request whose day has passed isn't upcoming.
    expect(upcomingBooking(list, new Date(2026, 1, 2))?.bookingDate).toBe('2026-03-01');
    expect(upcomingBooking(list, new Date(2026, 5, 1))).toBeNull();
    expect(upcomingBooking([b('CANCELLED', '2026-01-01')])).toBeNull();
    expect(filterBookings(list, 'PENDING')).toHaveLength(1);
    expect(filterBookings(list, null)).toHaveLength(4);
    expect(canCancelBooking(b('pending', ''))).toBe(true);
    expect(canCancelBooking(b('CONFIRMED', ''))).toBe(false);
    expect(canCancelBooking(b('CONFIRMED', ''), { status: 'WAITING' })).toBe(true);
    expect(canCancelBooking(b('CONFIRMED', ''), { status: 'IN_PROGRESS' })).toBe(false);
  });

  it('lets a customer review a stalled confirmed booking after the grace days', () => {
    const now = new Date(2026, 11, 8, 12);
    const at = (status: string, bookingDate: string): BookingDto => ({ id: 'x', status, bookingDate });
    expect(canReviewBooking(at('COMPLETED', '2026-12-08'), undefined, now)).toBe(true);
    expect(canReviewBooking(at('CONFIRMED', '2026-12-05'), { status: 'WAITING' }, now)).toBe(true);
    expect(canReviewBooking(at('CONFIRMED', '2026-12-06'), { status: 'WAITING' }, now)).toBe(false);
    expect(canReviewBooking(at('CONFIRMED', '2026-12-01'), { status: 'CANCELLED' }, now)).toBe(false);
    expect(canReviewBooking(at('PENDING', '2026-12-01'), undefined, now)).toBe(false);
  });

  it('formats API dates and the booking window', () => {
    const d = new Date(2026, 4, 7, 9, 5);
    expect(toApiDate(d)).toBe('2026-05-07');
    expect(toApiTime(d)).toBe('09:05');
    const { min, max } = bookingDateRange(d);
    expect(toApiDate(min)).toBe('2026-05-07');
    expect(toApiDate(max)).toBe('2026-08-05');
  });

  it('validates reviews', () => {
    expect(validateReview(0, '')).toBe('reviewRatingRange');
    expect(validateReview(5, 'short')).toBe('reviewCommentTooShort');
    expect(validateReview(4, '')).toBeNull();
    expect(validateReview(4, 'Great service, fast.')).toBeNull();
  });

  it('reads the AI daily limit', () => {
    expect(aiDailyLimit(new ApiError('conflict', '5', { status: 409, code: ApiErrorCode.AiDailyLimitReached }))).toBe(5);
    expect(aiDailyLimit(new ApiError('conflict', 'x', { status: 409 }))).toBeNull();
  });
});

describe('time slots', () => {
  // Server days run Monday (0) to Sunday (6).
  const hours = [
    { dayOfWeek: 0, openTime: '09:00:00', closeTime: '11:00:00' },
    { dayOfWeek: 4, isClosed: true },
  ];
  const monday = new Date(2026, 11, 7); // a Monday
  it('lists half-hour starts until the last one that fits', () => {
    expect(timeSlots(hours, monday, new Date(2026, 11, 1))).toEqual(['09:00', '09:30', '10:00', '10:30']);
  });
  it('drops past times today', () => {
    expect(timeSlots(hours, monday, new Date(2026, 11, 7, 9, 40))).toEqual(['10:00', '10:30']);
  });
  it('is empty on a closed day and null when hours are unknown', () => {
    expect(timeSlots(hours, new Date(2026, 11, 11), monday)).toEqual([]);
    expect(timeSlots(hours, new Date(2026, 11, 8), monday)).toBeNull();
    expect(timeSlots(undefined, monday, monday)).toBeNull();
  });
  it('maps calendar days to the server week', () => {
    expect(serverDayOf(monday)).toBe(0);
    expect(serverDayOf(new Date(2026, 11, 13))).toBe(6); // Sunday
    expect(hoursFor([{ dayOfWeek: 6, isClosed: true }], new Date(2026, 11, 13))?.isClosed).toBe(true);
  });
});
