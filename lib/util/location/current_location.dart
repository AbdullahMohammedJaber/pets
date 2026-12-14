import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';

/// A readable address for [position] (street, area, city, country) in
/// [languageCode]; falls back to the raw coordinates when lookup fails.
Future<String> addressOf(Position position, {String? languageCode}) async {
  final fallback =
      '${position.latitude.toStringAsFixed(6)}, '
      '${position.longitude.toStringAsFixed(6)}';
  try {
    if (languageCode != null) await setLocaleIdentifier(languageCode);
    final places = await placemarkFromCoordinates(
      position.latitude,
      position.longitude,
    );
    if (places.isEmpty) return fallback;
    final p = places.first;
    final parts = <String>[];
    for (final part in [
      p.street,
      p.subLocality,
      p.locality,
      p.administrativeArea,
      p.country,
    ]) {
      final value = part?.trim() ?? '';
      if (value.isNotEmpty && !parts.contains(value)) parts.add(value);
    }
    return parts.isEmpty ? fallback : parts.join(', ');
  } catch (_) {
    return fallback;
  }
}

/// Why [currentPosition] couldn't get a fix; each has a message under
/// `location.errors.<name>`.
enum LocationError { serviceOff, denied, deniedForever, failed }

/// The device's current position, asking for permission when needed.
/// Returns either the position or the reason it isn't available.
Future<(Position?, LocationError?)> currentPosition() async {
  try {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return (null, LocationError.serviceOff);
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      return (null, LocationError.denied);
    }
    if (permission == LocationPermission.deniedForever) {
      return (null, LocationError.deniedForever);
    }
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 15),
      ),
    );
    return (position, null);
  } catch (_) {
    return (null, LocationError.failed);
  }
}
