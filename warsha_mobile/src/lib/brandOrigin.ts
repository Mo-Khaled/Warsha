/**
 * Maps a vehicle brand's display name to its country/region of origin.
 * Copied from warsha_owner_dashboard/src/features/owner/brandOrigin.ts, which mirrors
 * `warsha_app/lib/core/constants/brand_origin_map.dart` — keep the
 * two in sync when a new brand is added on the backend. Purely a client-side
 * display grouping; the backend has no origin field.
 */
export const brandOriginByName: Record<string, string> = {
  // American
  Cadillac: 'American',
  Chevrolet: 'American',
  Ford: 'American',
  Jeep: 'American',

  // German
  'Mercedes-Benz': 'German',
  Audi: 'German',
  BMW: 'German',
  Volkswagen: 'German',
  Porsche: 'German',
  Opel: 'German',
  Smart: 'German',

  // Japanese
  Toyota: 'Japanese',
  Honda: 'Japanese',
  Nissan: 'Japanese',
  Mazda: 'Japanese',
  Mitsubishi: 'Japanese',
  Suzuki: 'Japanese',
  Lexus: 'Japanese',
  Subaru: 'Japanese',

  // Korean
  Kia: 'Korean',
  Hyundai: 'Korean',
  Genesis: 'Korean',
  KGM: 'Korean',

  // British
  'Land Rover': 'British',
  Jaguar: 'British',
  Mini: 'British',
  'Aston Martin': 'British',
  Lotus: 'British',

  // European (other)
  Citroën: 'European',
  Renault: 'European',
  Peugeot: 'European',
  Seat: 'European',
  Skoda: 'European',
  Volvo: 'European',
  Cupra: 'European',
  'Alfa Romeo': 'European',
  Fiat: 'European',
  DS: 'European',
  Maserati: 'European',

  // Chinese
  Chery: 'Chinese',
  MG: 'Chinese',
  Changan: 'Chinese',
  BYD: 'Chinese',
  Geely: 'Chinese',
  GAC: 'Chinese',
  Jetour: 'Chinese',
  Baic: 'Chinese',
  Dongfeng: 'Chinese',
  Exeed: 'Chinese',
  Haval: 'Chinese',
  Jac: 'Chinese',
  Soueast: 'Chinese',
  Arcfox: 'Chinese',
  Bestune: 'Chinese',
  Forthing: 'Chinese',
  Xpeng: 'Chinese',
  Zeekr: 'Chinese',
  IM: 'Chinese',
  Kaiyi: 'Chinese',
  Deepal: 'Chinese',
  DFSK: 'Chinese',
  Hongqi: 'Chinese',
  'Li Auto': 'Chinese',
  Lynkco: 'Chinese',
  Vgv: 'Chinese',
  Avatr: 'Chinese',
  Voyah: 'Chinese',
  MHERO: 'Chinese',
  Rox: 'Chinese',

  // Other
  Proton: 'Other',
};

/** Origin/region group for a brand name, falling back to "Other". */
export function originFor(name: string): string {
  return brandOriginByName[name] ?? 'Other';
}
