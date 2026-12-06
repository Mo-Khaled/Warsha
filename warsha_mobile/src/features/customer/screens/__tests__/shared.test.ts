import { timeAgo } from '../shared';

// jest.mock is hoisted above the import: i18n reads saved prefs from native storage.
jest.mock('@/lib/storage', () => {
  const actual = jest.requireActual('@/lib/storage');
  return { ...actual, prefs: { get: () => null, set: () => undefined, remove: () => undefined, getBool: () => false } };
});
jest.mock('expo-sqlite/kv-store', () => ({ __esModule: true, default: {} }));
jest.mock('@/components/ui/Sheet', () => ({ confirmSheet: jest.fn() }));

describe('timeAgo without Intl.RelativeTimeFormat (Hermes)', () => {
  const original = Intl.RelativeTimeFormat;
  const now = Date.parse('2026-12-05T12:00:00Z');
  beforeAll(() => {
    // Hermes ships without it; the screens crashed with "undefined cannot be used as a constructor".
    (Intl as { RelativeTimeFormat?: unknown }).RelativeTimeFormat = undefined;
  });
  afterAll(() => {
    (Intl as { RelativeTimeFormat?: unknown }).RelativeTimeFormat = original;
  });

  it('falls back to translated short forms', () => {
    expect(timeAgo('2026-12-05T11:59:50Z', 'en', now)).toBe('Just now');
    expect(timeAgo('2026-12-05T11:48:00Z', 'en', now)).toBe('12 min ago');
    expect(timeAgo('2026-12-05T09:00:00Z', 'en', now)).toBe('3 h ago');
    expect(timeAgo('2026-12-03T12:00:00Z', 'ar', now)).toBe('منذ ٢ يوم');
  });

  it('returns empty for missing or invalid dates', () => {
    expect(timeAgo(null, 'en', now)).toBe('');
    expect(timeAgo('nope', 'en', now)).toBe('');
  });
});
