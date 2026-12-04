/**
 * Location access, ported from the Workshops screen's _ensureLocation and
 * location_permission_prompt.dart.
 */
import { Alert, Linking } from 'react-native';
import * as Location from 'expo-location';
import i18n from '@/i18n';
import { prefs, PrefKey } from './storage';
import type { LatLng } from '@/features/customer/logic/workshops';

export type LocationIssue = 'permissionNeeded' | 'servicesDisabled';
export type LocationResult = { ok: true; position: LatLng } | { ok: false; issue: LocationIssue | null };

/** Location services can take a moment to report "on" right after the user enables them. */
const SERVICE_RETRY_DELAYS_MS = [300, 600, 900];
const sleep = (ms: number) => new Promise((r) => setTimeout(r, ms));

/**
 * Resolves the current position. With `request`, asks the OS for permission
 * if it hasn't been decided. `issue` is null when the user simply hasn't been
 * asked (silent check), so callers know not to show a banner.
 */
export async function getLocation({ request }: { request: boolean }): Promise<LocationResult> {
  try {
    let perm = await Location.getForegroundPermissionsAsync();
    if (perm.status === Location.PermissionStatus.UNDETERMINED && request) {
      perm = await Location.requestForegroundPermissionsAsync();
    }
    if (perm.status !== Location.PermissionStatus.GRANTED) {
      return { ok: false, issue: request ? 'permissionNeeded' : null };
    }

    let enabled = await Location.hasServicesEnabledAsync();
    for (const delay of SERVICE_RETRY_DELAYS_MS) {
      if (enabled) break;
      await sleep(delay);
      enabled = await Location.hasServicesEnabledAsync();
    }
    if (!enabled) return { ok: false, issue: 'servicesDisabled' };

    const pos = await Location.getCurrentPositionAsync({ accuracy: Location.Accuracy.High });
    return { ok: true, position: { latitude: pos.coords.latitude, longitude: pos.coords.longitude } };
  } catch {
    return { ok: false, issue: request ? 'permissionNeeded' : null };
  }
}

/** True when the OS already granted location (no prompt shown). */
export async function hasLocationPermission(): Promise<boolean> {
  try {
    return (await Location.getForegroundPermissionsAsync()).granted;
  } catch {
    return false;
  }
}

/**
 * Called when the customer area opens: if the OS has already decided
 * (granted or denied for good), mark the in-app prompt as handled.
 */
export async function markLocationPromptIfDecided(): Promise<void> {
  if (prefs.getBool(PrefKey.locationPromptShown)) return;
  try {
    const perm = await Location.getForegroundPermissionsAsync();
    if (perm.status !== Location.PermissionStatus.UNDETERMINED) prefs.setBool(PrefKey.locationPromptShown, true);
  } catch {
    /* handled when the Workshops screen asks */
  }
}

/** The one-time "show nearby workshops?" rationale dialog. Resolves true for "Enable". */
export function askLocationRationale(): Promise<boolean> {
  const t = i18n.t.bind(i18n);
  // Persist first so leaving and re-entering the tab can't show it twice.
  prefs.setBool(PrefKey.locationPromptShown, true);
  return new Promise((resolve) => {
    Alert.alert(
      t('allowLocationAccessTitle'),
      t('enableLocationToSeeNearby'),
      [
        { text: t('notNow'), style: 'cancel', onPress: () => resolve(false) },
        { text: t('enableLocationAction'), onPress: () => resolve(true) },
      ],
      { cancelable: true, onDismiss: () => resolve(false) },
    );
  });
}

export const openAppSettings = () => void Linking.openSettings().catch(() => undefined);

/**
 * One-shot position for the owner forms (location_capture.dart): asks for
 * permission if undecided, null on any failure.
 */
export async function captureLocation(): Promise<LatLng | null> {
  const r = await getLocation({ request: true });
  return r.ok ? r.position : null;
}

/**
 * "Road, Area" for a coordinate. Flutter called Nominatim; the OS geocoder
 * avoids sending the owner's position to a third party.
 */
export async function reverseGeocode({ latitude, longitude }: LatLng): Promise<string | null> {
  try {
    const [a] = await Location.reverseGeocodeAsync({ latitude, longitude });
    if (!a) return null;
    const parts = [a.street ?? a.name, a.district ?? a.subregion ?? a.city].filter((p): p is string => !!p);
    return parts.length ? parts.join(', ') : null;
  } catch {
    return null;
  }
}
