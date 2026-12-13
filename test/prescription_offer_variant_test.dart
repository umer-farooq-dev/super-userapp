import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/checkout/domain/models/place_order_body_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/pharmacy_checkout_source.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/repositories/pharmacy_checkout_repository_interface.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/services/pharmacy_checkout_service.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/models/prescription_request_model.dart';

class _UnusedRepository implements PharmacyCheckoutRepositoryInterface {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}

void main() {
  final PharmacyCheckoutService service = PharmacyCheckoutService(pharmacyCheckoutRepositoryInterface: _UnusedRepository());

  List<OnlineCart> rowsFor(List<Map<String, dynamic>> items) => service.orderRows(PrescriptionCheckoutSource(
    request: PrescriptionRequestModel(), response: PharmacyResponseModel(),
    items: items.map(PrescriptionItemModel.fromJson).toList(),
  ));

  test('an offered medicine with a variation sends that variant', () {
    final List<OnlineCart> rows = rowsFor([{'id': 7, 'item_id': 490, 'variant': 'Omeprazole10mg', 'price': 95.0, 'quantity': 1}]);

    expect(rows.single.variant, 'Omeprazole10mg');
  });

  test('a medicine without a variation sends an empty variant', () {
    final List<OnlineCart> rows = rowsFor([{'id': 8, 'item_id': 489, 'variant': null, 'price': 112.0, 'quantity': 2}]);

    expect(rows.single.variant, '');
  });

  test('the variant survives the model round trip', () {
    final PrescriptionItemModel item = PrescriptionItemModel.fromJson({'id': 7, 'item_id': 490, 'variant': 'Omeprazole20mg'});

    expect(PrescriptionItemModel.fromJson(item.toJson()).variant, 'Omeprazole20mg');
  });
}

// SUMMARY
// Tests that a prescription offer's chosen variant reaches the order rows sent to get-tax and place order,
// that a medicine without one sends an empty variant, and that the variant survives the model round trip.
