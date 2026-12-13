import 'dart:math';

import 'package:google_maps_flutter/google_maps_flutter.dart';

/// The route expressed as distances along it, so the vehicle can be animated down the road rather
/// than across the gap between two fixes.
///
/// At a four-to-five second cadence a straight line between fixes spans sixty to a hundred metres
/// of road. Every bend is cut and then corrected by the next fix, which is what reads as a lurch
/// however smooth the frames themselves are. Projecting both ends onto the route and interpolating
/// in metres keeps every frame on the road.
class RouteTrack {
  RouteTrack(List<LatLng> points) : _points = List<LatLng>.unmodifiable(points) {
    double running = 0;
    _metersAt.add(0);
    for(int i = 1; i < _points.length; i++) {
      running += _metersBetween(_points[i - 1], _points[i]);
      _metersAt.add(running);
    }
  }

  final List<LatLng> _points;
  final List<double> _metersAt = [];

  /// A single point is a position, not a route — nothing can be interpolated along it.
  bool get isUsable => _points.length > 1;

  double get totalMeters => _metersAt.isEmpty ? 0 : _metersAt.last;

  /// How far along the route [point] sits, or null when it is further than [maxOffRouteMeters] from
  /// every segment of it. A vehicle that is not on this route cannot be animated along it, and
  /// pretending otherwise would slide the marker onto a road the driver is not on.
  /// Optional distance bounds keep a continuing vehicle on its reachable leg
  /// where the route crosses or runs beside itself. They constrain each
  /// projection before comparison, rather than rejecting the global winner.
  /// With [preferNearMeters], a match on the stretch nearest that distance along the route wins over a
  /// closer one further from it, so a route running beside itself keeps the leg being driven.
  double? nearestMeters(LatLng point, {double maxOffRouteMeters = 40, double? minMeters, double? maxMeters,
      double? preferNearMeters}) {
    if(!isUsable) {
      return null;
    }
    final double lower = (minMeters ?? 0).clamp(0.0, totalMeters);
    final double upper = (maxMeters ?? totalMeters).clamp(0.0, totalMeters);
    if(lower > upper) {
      return null;
    }
    double bestOff = double.infinity;
    double bestAlong = 0;
    final List<({double along, double off})> candidates = [];
    for(int i = 1; i < _points.length; i++) {
      final double segmentStart = _metersAt[i - 1];
      final double segmentLength = _metersAt[i] - segmentStart;
      if(_metersAt[i] < lower) continue;
      if(segmentStart > upper) break;
      final double minT = segmentLength <= 0
          ? 0
          : ((lower - segmentStart) / segmentLength).clamp(0.0, 1.0);
      final double maxT = segmentLength <= 0
          ? 1
          : ((upper - segmentStart) / segmentLength).clamp(0.0, 1.0);
      final _Projection projection = _project(point, _points[i - 1], _points[i], minT: minT, maxT: maxT);
      if(projection.offMeters < bestOff) {
        bestOff = projection.offMeters;
        bestAlong = segmentStart + segmentLength * projection.t;
      }
      if(preferNearMeters != null && projection.offMeters <= maxOffRouteMeters) {
        candidates.add((along: segmentStart + segmentLength * projection.t, off: projection.offMeters));
      }
    }
    if(preferNearMeters != null && candidates.isNotEmpty) {
      final double closestGap = candidates.map((c) => (c.along - preferNearMeters).abs()).reduce(min);
      ({double along, double off})? preferred;
      for(final candidate in candidates) {
        if((candidate.along - preferNearMeters).abs() <= closestGap + maxOffRouteMeters
            && (preferred == null || candidate.off < preferred.off)) {
          preferred = candidate;
        }
      }
      return preferred!.along;
    }
    return bestOff <= maxOffRouteMeters ? bestAlong : null;
  }

  /// The first point at or past [minMeters] within [maxOffRouteMeters] of [point], on a segment
  /// running within 90° of [movementBearing] when one is given.
  double? firstMetersAhead(LatLng point, {required double minMeters, required double maxOffRouteMeters,
      double? movementBearing}) {
    if(!isUsable) {
      return null;
    }
    for(int i = 1; i < _points.length; i++) {
      final double segmentStart = _metersAt[i - 1];
      final double segmentLength = _metersAt[i] - segmentStart;
      if(_metersAt[i] < minMeters) continue;
      final double minT = segmentLength <= 0 ? 0 : ((minMeters - segmentStart) / segmentLength).clamp(0.0, 1.0);
      final _Projection projection = _project(point, _points[i - 1], _points[i], minT: minT);
      if(projection.offMeters > maxOffRouteMeters) continue;
      if(movementBearing != null) {
        final double diff = (_bearing(_points[i - 1], _points[i]) - movementBearing).abs() % 360;
        if((diff > 180 ? 360 - diff : diff) >= 90) continue;
      }
      return segmentStart + segmentLength * projection.t;
    }
    return null;
  }

  /// Bearing of the segment holding [meters].
  double bearingAt(double meters) {
    if(!isUsable) {
      return 0;
    }
    int index = 1;
    while(index < _metersAt.length - 1 && _metersAt[index] < meters) {
      index++;
    }
    return _bearing(_points[index - 1], _points[index]);
  }

  static double _bearing(LatLng from, LatLng to) {
    final double cosLat = cos(from.latitude * pi / 180);
    final double dx = (to.longitude - from.longitude) * cosLat;
    final double dy = to.latitude - from.latitude;
    return (atan2(dx, dy) * 180 / pi + 360) % 360;
  }

  /// The coordinate [meters] along the route, clamped to its two ends.
  LatLng pointAt(double meters) {
    if(_points.isEmpty) {
      return const LatLng(0, 0);
    }
    if(!isUsable || meters <= 0) {
      return _points.first;
    }
    if(meters >= totalMeters) {
      return _points.last;
    }
    int index = 1;
    while(index < _metersAt.length - 1 && _metersAt[index] < meters) {
      index++;
    }
    final double segmentStart = _metersAt[index - 1];
    final double segmentLength = _metersAt[index] - segmentStart;
    final double t = segmentLength <= 0 ? 0 : (meters - segmentStart) / segmentLength;
    final LatLng from = _points[index - 1];
    final LatLng to = _points[index];
    return LatLng(
      from.latitude + (to.latitude - from.latitude) * t,
      from.longitude + (to.longitude - from.longitude) * t,
    );
  }

  /// The route still ahead of [meters]: the exact point there, then every vertex past it.
  List<LatLng> pointsFrom(double meters) {
    if(!isUsable || meters <= 0) {
      return _points;
    }
    if(meters >= totalMeters) {
      return [_points.last];
    }
    int index = 1;
    while(index < _metersAt.length - 1 && _metersAt[index] <= meters) {
      index++;
    }
    return [pointAt(meters), ..._points.sublist(index)];
  }

  /// Both distances in one pass: how far along the segment the nearest point is, and how far the
  /// point lies off it. Done on a local flat plane, which holds at the length of a route segment.
  static _Projection _project(LatLng point, LatLng a, LatLng b, {double minT = 0, double maxT = 1}) {
    final double cosLat = cos(a.latitude * pi / 180);
    double x(LatLng q) => (q.longitude - a.longitude) * _metersPerDegree * cosLat;
    double y(LatLng q) => (q.latitude - a.latitude) * _metersPerDegree;

    final double bx = x(b), by = y(b);
    final double px = x(point), py = y(point);
    final double segmentSquared = bx * bx + by * by;

    if(segmentSquared <= 0) {
      return _Projection(t: 0, offMeters: sqrt(px * px + py * py));
    }
    final double t = ((px * bx + py * by) / segmentSquared).clamp(minT, maxT);
    final double dx = px - bx * t;
    final double dy = py - by * t;
    return _Projection(t: t, offMeters: sqrt(dx * dx + dy * dy));
  }

  static double _metersBetween(LatLng from, LatLng to) {
    final double cosLat = cos(from.latitude * pi / 180);
    final double dx = (to.longitude - from.longitude) * _metersPerDegree * cosLat;
    final double dy = (to.latitude - from.latitude) * _metersPerDegree;
    return sqrt(dx * dx + dy * dy);
  }

  static const double _metersPerDegree = 111320;
}

class _Projection {
  final double t;
  final double offMeters;

  const _Projection({required this.t, required this.offMeters});
}
