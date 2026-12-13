class RideLiveLocation {
  String? id;
  int? routeVersion;
  double? latitude;
  double? longitude;
  double? matchedLatitude;
  double? matchedLongitude;
  double? heading;
  double? remainingRouteDistanceM;
  String? etaAt;
  String? phase;
  String? state;
  int? confidence;
  List<dynamic>? points;

  RideLiveLocation({this.id, this.routeVersion, this.latitude, this.longitude, this.matchedLatitude,
    this.matchedLongitude, this.heading, this.remainingRouteDistanceM, this.etaAt, this.phase,
    this.state, this.confidence, this.points});

  RideLiveLocation.fromJson(Map<String, dynamic> json) {
    id = json['id']?.toString();
    routeVersion = json['route_version'];
    latitude = double.tryParse('${json['latitude']}');
    longitude = double.tryParse('${json['longitude']}');
    /// The fix after the backend has snapped it to the route being driven, which is a better
    /// position than the raw one and better than anything the app can match locally.
    matchedLatitude = double.tryParse('${json['matched_latitude']}');
    matchedLongitude = double.tryParse('${json['matched_longitude']}');
    heading = double.tryParse('${json['heading']}');
    remainingRouteDistanceM = double.tryParse('${json['remaining_route_distance_m']}');
    etaAt = json['eta_at']?.toString();
    phase = json['phase']?.toString();
    state = json['state']?.toString();
    confidence = json['confidence'];
    points = json['points'] as List?;
  }
}

// SUMMARY
// One driver position from the driver-location-updated socket channel. Holds the ride it belongs
// to, the position both raw and map-matched, the way the vehicle points, how much route and time
// are left, which phase of the trip it is and whether the vehicle is moving, plus how much the
// backend trusts the fix.
