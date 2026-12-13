import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart/helper/route_track_helper.dart';

LatLng point(double east, [double north = 0]) =>
    LatLng(north / 111320, east / 111320);

void main() {
  test('clips projection to distance bounds inside a sparse segment', () {
    final RouteTrack track = RouteTrack([point(0), point(1000)]);

    expect(
      track.nearestMeters(
        point(900),
        minMeters: 100,
        maxMeters: 130,
        maxOffRouteMeters: 1000,
      ),
      closeTo(130, 0.001),
    );
    expect(
      track.nearestMeters(point(900), minMeters: 100, maxMeters: 130),
      isNull,
    );
    expect(
      track.nearestMeters(point(90), minMeters: 100, maxMeters: 130),
      closeTo(100, 0.001),
    );
  });

  test('finds a reachable segment even when a later branch is nearer', () {
    final RouteTrack track = RouteTrack([
      point(0),
      point(50),
      point(100),
      point(100, 100),
      point(0, 100),
      point(0, 5),
      point(100, 5),
    ]);

    final double meters = track.nearestMeters(
      point(80, 5),
      minMeters: 40,
      maxMeters: 100,
    )!;

    expect(meters, closeTo(80, 0.001));
    expect(track.pointAt(meters).latitude, 0);
  });

  test('bounds disambiguate an overlapping return leg', () {
    final RouteTrack track = RouteTrack([
      point(0),
      point(100),
      point(100, 100),
      point(0, 100),
      point(0),
      point(100),
    ]);

    expect(track.nearestMeters(point(50)), closeTo(50, 0.001));
    final double later = track.nearestMeters(
      point(50),
      minMeters: 430,
      maxMeters: 480,
    )!;
    expect(later, closeTo(450, 0.001));
    expect(track.pointsFrom(later).first, track.pointAt(later));
  });

  test('distance bounds cover any number of tiny segments', () {
    final RouteTrack track = RouteTrack(
      List.generate(101, (int i) => point(i.toDouble())),
    );

    expect(
      track.nearestMeters(point(70), minMeters: 10, maxMeters: 90),
      closeTo(70, 0.001),
    );
  });

  test('duplicate vertices and route endpoints split consistently', () {
    final RouteTrack track = RouteTrack([
      point(0),
      point(0),
      point(50),
      point(50),
      point(100),
      point(100),
    ]);

    expect(track.nearestMeters(point(50)), closeTo(50, 0.001));
    expect(track.pointsFrom(50).first, track.pointAt(50));
    expect(track.pointsFrom(track.totalMeters), [point(100)]);
    expect(track.pointAt(-10), point(0));
    expect(track.pointAt(track.totalMeters + 10), point(100));
  });

  test('invalid bounds and off-route positions do not produce a match', () {
    final RouteTrack track = RouteTrack([point(0), point(100)]);

    expect(
      track.nearestMeters(point(50), minMeters: 80, maxMeters: 20),
      isNull,
    );
    expect(track.nearestMeters(point(50, 100)), isNull);
    expect(
      track.nearestMeters(point(50), minMeters: -10, maxMeters: 200),
      closeTo(50, 0.001),
    );
  });

  test('empty and single-point routes cannot be projected', () {
    final RouteTrack empty = RouteTrack([]);
    final RouteTrack single = RouteTrack([point(10)]);

    expect(empty.isUsable, isFalse);
    expect(empty.nearestMeters(point(10)), isNull);
    expect(empty.pointsFrom(0), isEmpty);
    expect(single.isUsable, isFalse);
    expect(single.nearestMeters(point(10)), isNull);
    expect(single.pointAt(100), point(10));
    expect(single.pointsFrom(100), [point(10)]);
  });
}
