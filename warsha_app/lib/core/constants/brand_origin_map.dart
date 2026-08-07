/// Maps a vehicle brand's display [name] (as stored in `vehicle_brands.Name`,
/// see `Warsha.API.Infrastructure/Data/Migrations/20260716190000_SyncVehicleCatalogFromCarsFile.cs`)
/// to its country/region of origin. Purely a client-side display grouping
/// for the brand picker — the backend has no origin field, so this list
/// needs a manual update whenever a new brand is added there.
const Map<String, String> brandOriginByName = {
  // American
  'Cadillac': 'American',
  'Chevrolet': 'American',
  'Ford': 'American',
  'Jeep': 'American',

  // German
  'Mercedes-Benz': 'German',
  'Audi': 'German',
  'BMW': 'German',
  'Volkswagen': 'German',
  'Porsche': 'German',
  'Opel': 'German',
  'Smart': 'German',

  // Japanese
  'Toyota': 'Japanese',
  'Honda': 'Japanese',
  'Nissan': 'Japanese',
  'Mazda': 'Japanese',
  'Mitsubishi': 'Japanese',
  'Suzuki': 'Japanese',
  'Lexus': 'Japanese',
  'Subaru': 'Japanese',

  // Korean
  'Kia': 'Korean',
  'Hyundai': 'Korean',
  'Genesis': 'Korean',
  'KGM': 'Korean',

  // British
  'Land Rover': 'British',
  'Jaguar': 'British',
  'Mini': 'British',
  'Aston Martin': 'British',
  'Lotus': 'British',

  // European (other)
  'Citroën': 'European',
  'Renault': 'European',
  'Peugeot': 'European',
  'Seat': 'European',
  'Skoda': 'European',
  'Volvo': 'European',
  'Cupra': 'European',
  'Alfa Romeo': 'European',
  'Fiat': 'European',
  'DS': 'European',
  'Maserati': 'European',

  // Chinese
  'Chery': 'Chinese',
  'MG': 'Chinese',
  'Changan': 'Chinese',
  'BYD': 'Chinese',
  'Geely': 'Chinese',
  'GAC': 'Chinese',
  'Jetour': 'Chinese',
  'Baic': 'Chinese',
  'Dongfeng': 'Chinese',
  'Exeed': 'Chinese',
  'Haval': 'Chinese',
  'Jac': 'Chinese',
  'Soueast': 'Chinese',
  'Arcfox': 'Chinese',
  'Bestune': 'Chinese',
  'Forthing': 'Chinese',
  'Xpeng': 'Chinese',
  'Zeekr': 'Chinese',
  'IM': 'Chinese',
  'Kaiyi': 'Chinese',
  'Deepal': 'Chinese',
  'DFSK': 'Chinese',
  'Hongqi': 'Chinese',
  'Li Auto': 'Chinese',
  'Lynkco': 'Chinese',
  'Vgv': 'Chinese',
  'Avatr': 'Chinese',
  'Voyah': 'Chinese',
  'MHERO': 'Chinese',
  'Rox': 'Chinese',

  // Other
  'Proton': 'Other',
};

/// Origin/region group for a brand [name], falling back to `'Other'` for
/// any brand the backend adds that isn't in [brandOriginByName] yet.
String originFor(String name) => brandOriginByName[name] ?? 'Other';
