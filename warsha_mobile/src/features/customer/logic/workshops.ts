/**
 * Workshop search filtering and sorting, ported from workshop_search_screen.dart
 * and dashboard_extra_sections.dart (featured workshop pick).
 */
import type { WorkshopDto } from '@warsha/api';

export interface LatLng {
  latitude: number;
  longitude: number;
}

export interface WorkshopFilters {
  /** Rated 4.5 or higher. */
  minRating: boolean;
  openNow: boolean;
  premium: boolean;
  /** Within NEARBY_RADIUS_KM of the user. */
  nearby: boolean;
  favoritesOnly: boolean;
}

export const NO_FILTERS: WorkshopFilters = { minRating: false, openNow: false, premium: false, nearby: false, favoritesOnly: false };
/** Same radius as the API's nearby search, so nothing it returns is hidden. */
export const NEARBY_RADIUS_KM = 10;
export const MIN_RATING = 4.5;
/** Live search starts at 3 characters, 300 ms after typing stops. */
export const MIN_LIVE_SEARCH_LENGTH = 3;
export const LIVE_SEARCH_DEBOUNCE_MS = 300;

export const activeFilterCount = (f: WorkshopFilters) => Object.values(f).filter(Boolean).length;

/** Great-circle distance in km (Geolocator.distanceBetween). */
export function distanceKm(a: LatLng, b: LatLng): number {
  const R = 6371;
  const toRad = (d: number) => (d * Math.PI) / 180;
  const dLat = toRad(b.latitude - a.latitude);
  const dLng = toRad(b.longitude - a.longitude);
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(toRad(a.latitude)) * Math.cos(toRad(b.latitude)) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}

/**
 * The backend's precomputed distance when present (nearby endpoint), else the
 * closest of the main location and active branches.
 */
export function workshopDistanceKm(w: WorkshopDto, user: LatLng | null): number | null {
  if (w.distanceKm != null) return w.distanceKm;
  if (!user) return null;
  let closest: number | null = null;
  const consider = (lat?: number | null, lng?: number | null) => {
    if (lat == null || lng == null) return;
    const d = distanceKm(user, { latitude: lat, longitude: lng });
    if (closest == null || d < closest) closest = d;
  };
  consider(w.latitude, w.longitude);
  for (const b of w.branches ?? []) if (b.isActive) consider(b.latitude, b.longitude);
  return closest;
}

export interface FilterContext {
  query: string;
  /** Service ids of the selected category, or null for all categories. */
  categoryServiceIds: Set<string> | null;
  filters: WorkshopFilters;
  favoriteIds: Set<string>;
  user: LatLng | null;
}

export function matchesFilters(w: WorkshopDto, ctx: FilterContext): boolean {
  const q = ctx.query.trim().toLowerCase();
  if (q && !(w.name ?? '').toLowerCase().includes(q)) return false;
  if (ctx.categoryServiceIds && !(w.serviceIds ?? []).some((id) => ctx.categoryServiceIds!.has(id))) return false;
  const f = ctx.filters;
  if (f.minRating && (w.ratingAverage ?? 0) < MIN_RATING) return false;
  if (f.openNow && !w.isOpen) return false;
  if (f.premium && !w.isPremium && !w.isFeatured) return false;
  if (f.favoritesOnly && !ctx.favoriteIds.has(w.id ?? '')) return false;
  if (f.nearby) {
    const d = workshopDistanceKm(w, ctx.user);
    if (d == null || d > NEARBY_RADIUS_KM) return false;
  }
  return true;
}

/** Featured first, then highest rated (Flutter's fixed default sort). */
/**
 * Ranking score: the rating, plus a bonus for jobs completed through Warsha
 * (log scale: 9 jobs add 1 point, 99 add 2). Workshops that keep their
 * business in the app rank higher, which is what keeps them doing so.
 */
export const workshopScore = (w: WorkshopDto) => (w.ratingAverage ?? 0) + Math.log10(1 + (w.completedJobsCount ?? 0));

export function compareWorkshops(a: WorkshopDto, b: WorkshopDto): number {
  if (a.isFeatured && !b.isFeatured) return -1;
  if (b.isFeatured && !a.isFeatured) return 1;
  return workshopScore(b) - workshopScore(a);
}

export function filterAndSortWorkshops(list: WorkshopDto[], ctx: FilterContext): WorkshopDto[] {
  return list.filter((w) => matchesFilters(w, ctx)).sort(compareWorkshops);
}

/** Home "featured workshop": a flagged one, else the highest rated. */
export function pickFeaturedWorkshop(list: WorkshopDto[]): WorkshopDto | null {
  if (list.length === 0) return null;
  return list.find((w) => w.isFeatured) ?? [...list].sort((a, b) => (b.ratingAverage ?? 0) - (a.ratingAverage ?? 0))[0]!;
}

/**
 * Workshops suggested on Create Booking when none was preselected: approved,
 * offering one of the wanted services (the chosen one, or any in the chosen
 * category), best ranked, top 4. The API rejects a booking for a service the
 * workshop doesn't offer, so this matches by service id, not by name.
 */
export function recommendWorkshops(list: WorkshopDto[], wantedServiceIds: ReadonlySet<string>): WorkshopDto[] {
  return list
    .filter((w) => (w.approvalStatus ?? '').toUpperCase() === 'APPROVED' && (w.serviceIds ?? []).some((id) => wantedServiceIds.has(id)))
    .sort((a, b) => workshopScore(b) - workshopScore(a))
    .slice(0, 4);
}

/** Address line from the workshop's location fields. */
export function workshopAddress(w: Pick<WorkshopDto, 'street' | 'city' | 'landmark'>): string {
  return [w.street, w.city].filter(Boolean).join('، ') + (w.landmark ? ` (${w.landmark})` : '');
}

/** Google Maps link: the stored mapsUrl, else coordinates, else the address. */
/**
 * Whether a link opens a map (Google Maps, Apple Maps, Waze). Mirrors the
 * server's MapsLinkRule: workshops can't set anything else, and links saved
 * before that rule are ignored rather than opened from "Directions".
 */
export function isMapsLink(url: string | null | undefined): boolean {
  const text = url?.trim();
  if (!text) return true;
  const m = /^https?:\/\/([^/?#@]+)([^?#]*)/i.exec(text);
  if (!m) return false;
  const host = m[1].toLowerCase().replace(/:\d+$/, '');
  const path = m[2].toLowerCase();
  if (host === 'maps.app.goo.gl' || host === 'maps.apple.com') return true;
  if (host === 'goo.gl' && path.startsWith('/maps')) return true;
  if (host === 'waze.com' || host === 'www.waze.com' || host === 'ul.waze.com') return true;
  const g = /^(?:(maps|www)\.)?google\.(?:[a-z]{2,3}|(?:com|co)\.[a-z]{2})$/.exec(host);
  if (!g) return false;
  return g[1] === 'maps' || path === '/maps' || path.startsWith('/maps/');
}

export function directionsUrl(w: WorkshopDto): string | null {
  const maps = w.mapsUrl?.trim();
  if (maps && isMapsLink(maps)) return maps;
  if (w.latitude != null && w.longitude != null) {
    return `https://www.google.com/maps/search/?api=1&query=${w.latitude},${w.longitude}`;
  }
  const address = workshopAddress(w);
  return address ? `https://www.google.com/maps/search/?api=1&query=${encodeURIComponent(address)}` : null;
}
