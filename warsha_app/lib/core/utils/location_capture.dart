import 'package:geolocator/geolocator.dart';

/// Requests location permission (if needed) and captures the device's
/// current GPS position. Returns null if permission/service is unavailable
/// or capture otherwise fails â€” callers decide how to surface that.
///
/// Shared by workshop location capture (creation and re-capture) and branch
/// location capture, so the permission/error handling stays in one place.
Future<Position?> captureCurrentPosition() async {
  try {
    final permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      await Geolocator.requestPermission();
    }
    if (!await Geolocator.isLocationServiceEnabled()) return null;
    return await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.medium,
      ),
    );
  } catch (_) {
    return null;
  }
}
