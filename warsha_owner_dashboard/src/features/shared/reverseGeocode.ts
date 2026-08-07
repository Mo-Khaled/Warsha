/**
 * Resolves GPS coordinates to a short human-readable address (road + city)
 * via OpenStreetMap's free Nominatim reverse-geocoding endpoint — no API key
 * needed. Used everywhere "use current location" previously just showed raw
 * coordinates. Returns null if the lookup fails; callers should fall back to
 * displaying the coordinates themselves in that case.
 */
export async function reverseGeocode(latitude: number, longitude: number): Promise<string | null> {
  try {
    const response = await fetch(
      `https://nominatim.openstreetmap.org/reverse?format=json&lat=${latitude}&lon=${longitude}`,
      { headers: { Accept: 'application/json' } },
    );
    if (!response.ok) return null;
    const data = (await response.json()) as {
      address?: { road?: string; suburb?: string; city?: string; town?: string; village?: string };
      display_name?: string;
    };
    const address = data.address;
    if (address) {
      const area = address.suburb ?? address.city ?? address.town ?? address.village;
      const parts = [address.road, area].filter(Boolean);
      if (parts.length > 0) return parts.join(', ');
    }
    return data.display_name ?? null;
  } catch {
    return null;
  }
}
