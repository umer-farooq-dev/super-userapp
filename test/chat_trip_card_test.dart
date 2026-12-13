import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/config_model.dart' hide DownloadUserAppLinks;
import 'package:sixam_mart/features/chat/widgets/chat_trip_card_widget.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/domain/services/taxi_order_service_interface.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/splash/domain/services/splash_service_interface.dart';

class FakeTripService implements TaxiOrderServiceInterface {
  final Map<int, TripDetailsModel> trips;
  final List<int> requested = [];
  FakeTripService(this.trips);

  @override
  Future<TripDetailsModel?> getTripDetails({required int id, String? phone, bool handleError = true}) async {
    requested.add(id);
    return trips[id];
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value(null);
}

class _SplashService implements SplashServiceInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => Future.value(null);
}

class _Splash extends SplashController {
  _Splash() : super(splashServiceInterface: _SplashService());

  @override
  ConfigModel? get configModel => ConfigModel.fromJson({'currency_symbol': '\$', 'currency_symbol_direction': 'left', 'digit_after_decimal_point': 2});
}

TripDetailsModel trip(int id, {double amount = 254, String status = 'confirmed', String? pickup = '1005 Avenue 11, Dhaka, Bangladesh'}) => TripDetailsModel(
  id: id, tripAmount: amount, tripStatus: status, createdAt: '2026-11-08T09:38:16.000000Z',
  pickupLocation: pickup == null ? null : PickupLocation(locationName: pickup),
);

Future<FakeTripService> pumpCard(WidgetTester tester, Map<int, TripDetailsModel> trips, int tripId) async {
  Get.reset();
  final FakeTripService service = FakeTripService(trips);
  Get.put<SplashController>(_Splash());
  Get.put(TaxiOrderController(taxiOrderServiceInterface: service));
  await tester.pumpWidget(GetMaterialApp(home: Scaffold(body: Center(child: ChatTripCardWidget(tripId: tripId)))));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return service;
}

void main() {
  testWidgets('shows the trip like the order card: id, total, status, date and pickup', (tester) async {
    await pumpCard(tester, {100555: trip(100555)}, 100555);
    expect(find.textContaining('#100555', findRichText: true), findsOneWidget);
    expect(find.textContaining('254.00'), findsOneWidget);
    expect(find.text('confirmed'), findsOneWidget);
    expect(find.text('1005 Avenue 11, Dhaka, Bangladesh'), findsOneWidget);
    expect(find.text('pickup_location'), findsOneWidget);
  });

  testWidgets('a trip that cannot be read still shows its id and nothing else', (tester) async {
    await pumpCard(tester, {}, 100571);
    expect(find.textContaining('#100571', findRichText: true), findsOneWidget);
    expect(find.textContaining('total'), findsNothing);
    expect(find.text('pickup_location'), findsNothing);
  });

  testWidgets('a trip with no pickup leaves out the pickup block', (tester) async {
    await pumpCard(tester, {7: trip(7, pickup: null)}, 7);
    expect(find.textContaining('#7', findRichText: true), findsOneWidget);
    expect(find.text('pickup_location'), findsNothing);
  });

  testWidgets('each trip is loaded once, however many messages show its card', (tester) async {
    Get.reset();
    final FakeTripService service = FakeTripService({1: trip(1)});
    Get.put<SplashController>(_Splash());
    Get.put(TaxiOrderController(taxiOrderServiceInterface: service));
    await tester.pumpWidget(const GetMaterialApp(home: Scaffold(body: Column(children: [ChatTripCardWidget(tripId: 1), ChatTripCardWidget(tripId: 1)]))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(service.requested, [1]);
    expect(find.textContaining('#1', findRichText: true), findsNWidgets(2));
    expect(find.text('confirmed'), findsNWidgets(2));
  });
}
