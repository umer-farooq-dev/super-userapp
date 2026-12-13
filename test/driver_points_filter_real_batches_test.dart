import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/helper/driver_points_filter.dart';

/// Five consecutive `points` batches captured off a real ride down Shagufta New Rd and round the
/// corner into Mirpur Ceramic Rd. Batch 3 repeats the whole of batch 2 before carrying on, which is
/// the overlapping window the backend sends by design.
const List<List<Map<String, dynamic>>> realBatches = [
  [
    {'latitude': 23.8289553, 'longitude': 90.3768989, 'accuracy_m': 5.0, 'device_time_ms': 1793513988654},
    {'latitude': 23.8294202, 'longitude': 90.3768215, 'accuracy_m': 5.0, 'device_time_ms': 1793513990335},
    {'latitude': 23.8297805, 'longitude': 90.3767406, 'accuracy_m': 5.0, 'device_time_ms': 1793513991978},
    {'latitude': 23.8300489, 'longitude': 90.3766772, 'accuracy_m': 5.0, 'device_time_ms': 1793513993666},
    {'latitude': 23.8301256, 'longitude': 90.3764361, 'accuracy_m': 5.0, 'device_time_ms': 1793513995254},
    {'latitude': 23.8300636, 'longitude': 90.3761315, 'accuracy_m': 5.0, 'device_time_ms': 1793513997441},
  ],
  [
    {'latitude': 23.8300293, 'longitude': 90.3759311, 'accuracy_m': 5.0, 'device_time_ms': 1793513999682},
    {'latitude': 23.82999, 'longitude': 90.3756594, 'accuracy_m': 5.0, 'device_time_ms': 1793514001674},
    {'latitude': 23.8299406, 'longitude': 90.375318, 'accuracy_m': 5.0, 'device_time_ms': 1793514003555},
    {'latitude': 23.8298919, 'longitude': 90.3750317, 'accuracy_m': 5.0, 'device_time_ms': 1793514005598},
    {'latitude': 23.8298433, 'longitude': 90.3747537, 'accuracy_m': 5.0, 'device_time_ms': 1793514007572},
  ],
  [
    // The whole of batch 2 again — the window overlaps.
    {'latitude': 23.8300293, 'longitude': 90.3759311, 'accuracy_m': 5.0, 'device_time_ms': 1793513999682},
    {'latitude': 23.82999, 'longitude': 90.3756594, 'accuracy_m': 5.0, 'device_time_ms': 1793514001674},
    {'latitude': 23.8299406, 'longitude': 90.375318, 'accuracy_m': 5.0, 'device_time_ms': 1793514003555},
    {'latitude': 23.8298919, 'longitude': 90.3750317, 'accuracy_m': 5.0, 'device_time_ms': 1793514005598},
    {'latitude': 23.8298433, 'longitude': 90.3747537, 'accuracy_m': 5.0, 'device_time_ms': 1793514007572},
    {'latitude': 23.829795, 'longitude': 90.3744753, 'accuracy_m': 5.0, 'device_time_ms': 1793514009555},
    {'latitude': 23.8297518, 'longitude': 90.374242, 'accuracy_m': 5.0, 'device_time_ms': 1793514011211},
    {'latitude': 23.8296951, 'longitude': 90.3739661, 'accuracy_m': 5.0, 'device_time_ms': 1793514013129},
    {'latitude': 23.8296656, 'longitude': 90.3738185, 'accuracy_m': 5.0, 'device_time_ms': 1793514014710},
    {'latitude': 23.82961, 'longitude': 90.3735494, 'accuracy_m': 5.0, 'device_time_ms': 1793514016713},
    {'latitude': 23.8295511, 'longitude': 90.3732597, 'accuracy_m': 5.0, 'device_time_ms': 1793514018231},
  ],
  [
    {'latitude': 23.8294787, 'longitude': 90.3729627, 'accuracy_m': 5.0, 'device_time_ms': 1793514020303},
    {'latitude': 23.8294298, 'longitude': 90.3727303, 'accuracy_m': 5.0, 'device_time_ms': 1793514021971},
    {'latitude': 23.8294086, 'longitude': 90.3725622, 'accuracy_m': 5.0, 'device_time_ms': 1793514023730},
    {'latitude': 23.8293995, 'longitude': 90.37226, 'accuracy_m': 5.0, 'device_time_ms': 1793514025748},
    {'latitude': 23.8293996, 'longitude': 90.3719966, 'accuracy_m': 5.0, 'device_time_ms': 1793514027247},
    {'latitude': 23.8293904, 'longitude': 90.3717803, 'accuracy_m': 5.0, 'device_time_ms': 1793514028762},
  ],
  [
    {'latitude': 23.8293996, 'longitude': 90.3715635, 'accuracy_m': 5.0, 'device_time_ms': 1793514030748},
    {'latitude': 23.829392, 'longitude': 90.3712078, 'accuracy_m': 5.0, 'device_time_ms': 1793514032631},
    {'latitude': 23.8293751, 'longitude': 90.3709169, 'accuracy_m': 5.0, 'device_time_ms': 1793514034559},
    {'latitude': 23.8293583, 'longitude': 90.3706331, 'accuracy_m': 5.0, 'device_time_ms': 1793514036580},
    {'latitude': 23.8293496, 'longitude': 90.3704577, 'accuracy_m': 5.0, 'device_time_ms': 1793514038781},
  ],
];

void main() {
  test('every distinct point of a real ride reaches the queue, and only the repeats are dropped', () {
    final filter = DriverPointsFilter();
    final List<DriverFix> drawn = [];
    final List<int> perBatch = [];

    for(final batch in realBatches) {
      final accepted = filter.accept(batch);
      perBatch.add(accepted.length);
      drawn.addAll(accepted);
    }

    // 33 sent, 28 distinct by device_time_ms: batch 3 repeats the whole of batch 2.
    expect(perBatch, [6, 5, 6, 6, 5]);
    expect(drawn, hasLength(28));

    // Strictly forward in time, which is what the playback is paced by.
    for(int i = 1; i < drawn.length; i++) {
      expect(drawn[i].timeMs, greaterThan(drawn[i - 1].timeMs));
    }
  });

  test('the corner is kept — the four points describing the left turn all survive', () {
    final filter = DriverPointsFilter();
    final List<DriverFix> drawn = [];
    for(final batch in realBatches) {
      drawn.addAll(filter.accept(batch));
    }

    // Points 3..6 of the ride: the approach, the junction, and the two points on the new road.
    // These are the ones a vehicle that cuts the corner never draws.
    expect(drawn[2].point.longitude, 90.3767406);
    expect(drawn[3].point.longitude, 90.3766772);
    expect(drawn[4].point.longitude, 90.3764361);
    expect(drawn[5].point.longitude, 90.3761315);
  });

  test('a real ride at 112 km/h is not mistaken for a spike', () {
    final filter = DriverPointsFilter();

    // The fastest leg in the capture: 52 m in 1.68 s.
    final accepted = filter.accept(realBatches.first);

    expect(accepted, hasLength(6));
  });

  test('a window already drawn is not drawn again after the filter is reset', () {
    final filter = DriverPointsFilter();
    final drawn = filter.accept(realBatches.first);
    final int newest = drawn.last.timeMs;

    filter.reset();
    final again = filter.accept(realBatches.first);

    // The filter forgot, so it hands the same window back...
    expect(again, hasLength(6));
    // ...and the playback check is what keeps the marker from driving it a second time.
    expect(newerThanDrawn(again, newest), isEmpty);
    expect(newerThanDrawn(filter.accept(realBatches[1]), newest), isNotEmpty);
  });

  test('a point without a device time has nothing to compare and is kept', () {
    final untimed = DriverPointsFilter().accept([
      {'latitude': 23.83, 'longitude': 90.37},
    ]);

    expect(untimed.single.fromDevice, isFalse);
    expect(newerThanDrawn(untimed, 9999999999999), hasLength(1));
  });
}
