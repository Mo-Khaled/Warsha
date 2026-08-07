import 'package:dio/dio.dart';

/// Resolves GPS coordinates to a short human-readable address (road + city)
/// via OpenStreetMap's free Nominatim reverse-geocoding endpoint — no API
/// key needed. Used everywhere "use current location" previously just
/// showed raw coordinates. Returns null if the lookup fails; callers should
/// fall back to displaying the coordinates themselves in that case.
///
/// Deliberately uses a bare [Dio] instance rather than the app's shared
/// `DioClient` — that client attaches our own API's bearer token to every
/// request via its auth interceptor, which must never be sent to a
/// third-party host.
Future<String?> reverseGeocode(double latitude, double longitude) async {
  try {
    final response = await Dio().get<Map<String, dynamic>>(
      'https://nominatim.openstreetmap.org/reverse',
      queryParameters: {'format': 'json', 'lat': latitude, 'lon': longitude},
      options: Options(headers: {'Accept': 'application/json'}),
    );
    final data = response.data;
    if (data == null) return null;

    final address = data['address'] as Map<String, dynamic>?;
    if (address != null) {
      final road = address['road'] as String?;
      final area =
          (address['suburb'] ??
                  address['city'] ??
                  address['town'] ??
                  address['village'])
              as String?;
      final parts = [road, area].whereType<String>().toList();
      if (parts.isNotEmpty) return parts.join(', ');
    }
    return data['display_name'] as String?;
  } catch (_) {
    return null;
  }
}
