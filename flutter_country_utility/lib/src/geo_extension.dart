import 'dart:math' as math;

import 'package:country/country.dart';

/// Geographic distance and containment helpers for [Coordinate].
extension CoordinateExtension on Coordinate {
  static const double _earthRadiusKm = 6371.0088;
  static const double _earthRadiusMiles = 3958.7613;

  /// Great-circle Haversine distance from this coordinate to [other].
  double distanceTo(
    Coordinate other, {
    DistanceUnit unit = DistanceUnit.kilometres,
  }) {
    final lat1 = _toRadians(latitude);
    final lat2 = _toRadians(other.latitude);
    final dLat = _toRadians(other.latitude - latitude);
    final dLon = _toRadians(other.longitude - longitude);

    final sinHalfLat = math.sin(dLat / 2);
    final sinHalfLon = math.sin(dLon / 2);

    final a = sinHalfLat * sinHalfLat +
        math.cos(lat1) * math.cos(lat2) * sinHalfLon * sinHalfLon;
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(math.max(0.0, 1.0 - a)));

    final radius = unit == DistanceUnit.miles
        ? _earthRadiusMiles
        : _earthRadiusKm;
    return radius * c;
  }

  static double _toRadians(double degrees) => degrees * math.pi / 180.0;
}

/// Containment and midpoint helpers for [BoundingBox].
extension BoundingBoxExtension on BoundingBox {
  /// Returns `true` if [coordinate] lies within this bounding box, handling
  /// antimeridian-crossing boxes (where `southwest.longitude > northeast.longitude`).
  bool contains(Coordinate coordinate) {
    final inLat = coordinate.latitude >= southwest.latitude &&
        coordinate.latitude <= northeast.latitude;
    if (!inLat) {
      return false;
    }

    if (southwest.longitude <= northeast.longitude) {
      return coordinate.longitude >= southwest.longitude &&
          coordinate.longitude <= northeast.longitude;
    }

    // Antimeridian wrap-around (e.g., Fiji, Russia, United States).
    return coordinate.longitude >= southwest.longitude ||
        coordinate.longitude <= northeast.longitude;
  }

  /// Geographic center of this bounding box.
  Coordinate get center {
    final lat = (southwest.latitude + northeast.latitude) / 2.0;
    double lon;
    if (southwest.longitude <= northeast.longitude) {
      lon = (southwest.longitude + northeast.longitude) / 2.0;
    } else {
      final span = (180.0 - southwest.longitude) + (northeast.longitude + 180.0);
      lon = southwest.longitude + span / 2.0;
      if (lon > 180.0) {
        lon -= 360.0;
      }
    }
    return Coordinate(latitude: lat, longitude: lon);
  }
}

/// Geographic helpers for [Country].
extension CountryGeoExtension on Country {
  /// Great-circle distance from this country's center coordinate to [other]'s
  /// center coordinate.
  ///
  /// Defaults to this country's [distanceUnit] when [unit] is omitted.
  double distanceTo(Country other, {DistanceUnit? unit}) {
    return geo.coordinate.distanceTo(
      other.geo.coordinate,
      unit: unit ?? distanceUnit,
    );
  }

  /// Returns `true` if ([latitude], [longitude]) falls within this country's
  /// bounding box ([GeoData.boundary]).
  bool containsCoordinate(double latitude, double longitude) {
    return geo.boundary
        .contains(Coordinate(latitude: latitude, longitude: longitude));
  }
}
