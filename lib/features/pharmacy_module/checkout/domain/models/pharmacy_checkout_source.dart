import 'package:sixam_mart/features/cart/domain/models/cart_model.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/models/prescription_request_model.dart';

sealed class PharmacyCheckoutSource {
  const PharmacyCheckoutSource();
}

class CartCheckoutSource extends PharmacyCheckoutSource {
  final List<CartModel> cartList;
  const CartCheckoutSource({required this.cartList});
}

class PrescriptionCheckoutSource extends PharmacyCheckoutSource {
  final PrescriptionRequestModel request;
  final PharmacyResponseModel response;
  final List<PrescriptionItemModel> items;
  const PrescriptionCheckoutSource({required this.request, required this.response, required this.items});

  // The offer's own line ids, not catalogue item ids; the server prices and orders by these.
  List<int> get offerItemIds => [for(final PrescriptionItemModel item in items) ?item.id];
}

// SUMMARY
// What a pharmacy checkout is ordering: either the customer's pharmacy cart, or a pharmacy's
// response to a prescription request together with the items chosen from it, and the offer line ids
// that go to the quote and the order.
