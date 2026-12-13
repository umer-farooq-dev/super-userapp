import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart/util/app_constants.dart';

/// One driver position and when the device collected it, in the device's own clock.
///
/// The time is kept because the marker is animated by it: a leg is drawn over however long the
/// driver actually took to drive it. Only differences between these are ever used, never the
/// absolute value, so the driver's clock being minutes off the customer's does not matter.
// fromDevice: the time is the driver's own device_time_ms, so the point is proven newer than any drawn before it.
typedef DriverFix = ({LatLng point, int timeMs, bool fromDevice});

/// Turns a `points` list off any driver feed into the positions worth drawing.
///
/// The driver app buffers its fixes and sends them as a list, so one message now carries the whole
/// path driven since the last one instead of a single position. Two things follow from that, and
/// this is where both are handled:
///
/// * **the same point arrives more than once.** `get-routes` returns a fixed window — the last
///   fifteen seconds or so, the server not tracking what any one client has already seen — and the
///   poll runs every five, so each point comes back about three times. `device_time_ms` is what
///   tells them apart.
/// * **the points are raw.** The backend's own validators guard its tracker, not this list, so a
///   bad fix that used to be stopped on the server now reaches the app. Dropping it is this app's
///   job from here on.
///
/// One instance for all three feeds, deliberately: they carry the same driver's path, so a point
/// already drawn off the socket should not be drawn again when the poll repeats it.
///
/// TODO: dummy until the backend sends `points`. The field names here are the ones agreed in
/// `driver-gps-list-backend-reply-2.md` and nothing has been parsed off a live server yet, so
/// re-check them — and the `device_time_ms` promise this leans on — once it lands.
class DriverPointsFilter {
  int? _lastTimeMs;

  /// When the last accepted point arrived, by this phone's clock. Only ever used as a difference,
  /// to put a point that carries no `device_time_ms` somewhere sensible on the same timeline.
  DateTime? _lastAcceptedAt;

  /// When a point was last accepted, or the filter last reset — what the accuracy grace runs from.
  DateTime _quietSince = DateTime.now();

  /// The points of [raw] worth drawing, oldest first, each with the time it was collected. Empty
  /// where there are none, which is the caller's signal that nothing here is worth moving for.
  List<DriverFix> accept(List<dynamic>? raw) {
    if(raw == null || raw.isEmpty) {
      return const [];
    }

    final List<DriverFix> accepted = [];
    for(final dynamic entry in raw) {
      if(entry is! Map) {
        continue;
      }
      final double? latitude = double.tryParse('${entry['latitude']}');
      final double? longitude = double.tryParse('${entry['longitude']}');
      if(latitude == null || longitude == null) {
        continue;
      }

      final int? timeMs = _timeOf(entry);
      // Already drawn, or older than what is. Equal counts as seen: the window overlaps by design.
      if(timeMs != null && _lastTimeMs != null && timeMs <= _lastTimeMs!) {
        continue;
      }

      final double? accuracy = double.tryParse('${entry['accuracy_m']}');
      // A non-positive accuracy means the device reported none, which is not the same as a bad fix.
      if(accuracy != null && accuracy > 0 && accuracy > AppConstants.driverPointMaxAccuracyMeters) {
        final bool graced = accuracy <= AppConstants.driverPointMaxAccuracyMeters + AppConstants.driverPointAccuracyGraceSlackMeters
            && DateTime.now().difference(_quietSince) >= AppConstants.driverPointAccuracyGraceInterval;
        if(!graced) {
          continue;
        }
      }

      accepted.add((point: LatLng(latitude, longitude), timeMs: timeMs ?? _syntheticTime(), fromDevice: timeMs != null));
      _lastTimeMs = accepted.last.timeMs;
      _lastAcceptedAt = DateTime.now();
      _quietSince = _lastAcceptedAt!;
    }
    return accepted;
  }

  /// The collection time of one point, or null where the feed did not send one.
  int? _timeOf(Map<dynamic, dynamic> entry) => int.tryParse('${entry['device_time_ms']}');

  /// A place on the timeline for a point that carries no time of its own.
  ///
  /// The old single-position feeds have none, and the marker is paced by these differences, so one
  /// has to be invented rather than left out. Taken as the last accepted time plus however long
  /// this point took to arrive after it — which for a position that is current is exactly right,
  /// and for the first point of a ride only has to be the origin everything after is measured from.
  int _syntheticTime() {
    final int? last = _lastTimeMs;
    final DateTime? lastAt = _lastAcceptedAt;
    if(last == null || lastAt == null) {
      return DateTime.now().millisecondsSinceEpoch;
    }
    return last + DateTime.now().difference(lastAt).inMilliseconds;
  }

  /// Forgets the path, for the end of a ride: the next ride's first point is nobody's duplicate.
  void reset() {
    _lastTimeMs = null;
    _lastAcceptedAt = null;
    _quietSince = DateTime.now();
  }
}

/// The fixes of [fixes] the driver's own clock proves are newer than [newestDeviceMs], the newest
/// device time already handed to the marker. An untimed fix has no device time to compare and passes.
List<DriverFix> newerThanDrawn(List<DriverFix> fixes, int? newestDeviceMs) => newestDeviceMs == null
    ? fixes
    : fixes.where((DriverFix fix) => !fix.fromDevice || fix.timeMs > newestDeviceMs).toList();

// SUMMARY
// Reads a `points` list off any of the driver feeds and answers with the positions worth drawing:
// duplicates of the overlapping `get-routes` window dropped by `device_time_ms`, fixes the device
// itself was unsure of dropped by `accuracy_m`, and every other point accepted only when its device
// time is newer than the last accepted one. One instance across all three feeds, so a point drawn
// off the socket is not drawn again when the poll repeats it.
