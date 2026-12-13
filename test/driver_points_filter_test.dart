import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/helper/driver_points_filter.dart';

Map<String, dynamic> point(double lat, int timeMs, {double? accuracy}) => {
  'latitude': lat, 'longitude': 90.0, 'device_time_ms': timeMs, 'accuracy_m': accuracy,
};

void main() {
  late DriverPointsFilter filter;

  setUp(() => filter = DriverPointsFilter());

  test('no list means no path, so the caller keeps its single position', () {
    expect(filter.accept(null), isEmpty);
    expect(filter.accept(const []), isEmpty);
  });

  test('takes the whole list, oldest first', () {
    final path = filter.accept([point(23.1, 1000), point(23.1001, 2000)]);

    expect(path, hasLength(2));
    expect(path.first.point.latitude, 23.1);
  });

  test('drops what the overlapping get-routes window repeats', () {
    filter.accept([point(23.1, 1000), point(23.1001, 2000)]);

    // The next poll returns the same window plus one new point.
    final path = filter.accept([point(23.1, 1000), point(23.1001, 2000), point(23.1002, 3000)]);

    expect(path, hasLength(1));
    expect(path.single.point.latitude, 23.1002);
  });

  test('drops a fix the device itself was unsure of', () {
    final path = filter.accept([point(23.1, 1000, accuracy: 300), point(23.1001, 2000, accuracy: 5)]);

    expect(path.map((p) => p.point.latitude), [23.1001]);
  });

  test('a reported accuracy of zero is no reading, not a bad one', () {
    expect(filter.accept([point(23.1, 1000, accuracy: 0)]), hasLength(1));
  });

  test('a newer point is kept however far it is from the last one', () {
    filter.accept([point(23.1, 1000)]);

    // Two degrees of latitude — about 220 km — one second later: order by device time is the only check.
    final path = filter.accept([point(25.1, 2000), point(23.1001, 3000)]);

    expect(path.map((p) => p.point.latitude), [25.1, 23.1001]);
  });

  test('an older point is dropped whichever feed sends it', () {
    filter.accept([point(23.1002, 3000)]);

    expect(filter.accept([point(23.1001, 2000), point(23.1003, 4000)]).map((p) => p.point.latitude), [23.1003]);
  });

  test('a fast leg is not a spike — 52 m in 1.68 s, as captured on a real ride', () {
    filter.accept([
      {'latitude': 23.8289553, 'longitude': 90.3768989, 'device_time_ms': 1793513988654},
    ]);

    final path = filter.accept([
      {'latitude': 23.8294202, 'longitude': 90.3768215, 'device_time_ms': 1793513990335},
    ]);

    expect(path, hasLength(1));
  });

  test('without device times it filters on accuracy alone', () {
    final path = filter.accept([
      {'latitude': 23.1, 'longitude': 90.0},
      {'latitude': 25.1, 'longitude': 90.0},
    ]);

    expect(path, hasLength(2));
  });

  test('each point keeps the time the device collected it', () {
    final path = filter.accept([point(23.1, 1000), point(23.1001, 2500)]);

    expect(path.map((p) => p.timeMs), [1000, 2500]);
  });

  test('a point with no device time is placed on the same timeline, not this phone\'s clock', () {
    filter.accept([point(23.1, 1000)]);

    // The old single-position shape, which carries no time of its own.
    final path = filter.accept([{'latitude': 23.1001, 'longitude': 90.0}]);

    expect(path, hasLength(1));
    // Just after the last accepted point, not an epoch 56 years away from it.
    expect(path.single.timeMs, greaterThanOrEqualTo(1000));
    expect(path.single.timeMs, lessThan(1000 + 5000));
  });

  test('reset lets the same path through again', () {
    filter.accept([point(23.1, 1000)]);
    expect(filter.accept([point(23.1, 1000)]), isEmpty);

    filter.reset();
    expect(filter.accept([point(23.1, 1000)]), hasLength(1));
  });
}
