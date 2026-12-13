import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/checkout/domain/models/place_order_body_model.dart';

PlaceOrderBodyModel _body({int? offerId, List<int>? offerItemIds}) {
  return PlaceOrderBodyModel(
    cart: [OnlineCart(null, 1, null, '10', '', null, null, 1, const [], null, const [], 'Item')],
    couponDiscountAmount: null, couponCode: null, orderAmount: 10, orderType: 'delivery', paymentMethod: 'cash_on_delivery',
    storeId: 2, distance: 1, discountAmount: 0, orderNote: '', receiverDetails: null, parcelCategoryId: null, chargePayer: null,
    dmTips: '', unavailableItemNote: '', cutlery: 0, partialPayment: 0, guestId: 0, isBuyNow: 1, extraPackagingAmount: 0,
    createNewUser: 0, password: null, prescriptionOfferId: offerId, prescriptionOfferItemIds: offerItemIds,
  );
}

void main() {
  test('an offer order sends its lines instead of a cart', () {
    final Map<String, String> json = _body(offerId: 34, offerItemIds: [56, 59]).toJson();
    expect(json['prescription_offer_id'], '34');
    expect(json['prescription_offer_item_ids[0]'], '56');
    expect(json['prescription_offer_item_ids[1]'], '59');
    expect(json.containsKey('cart'), isFalse);
  });

  test('a normal order keeps its cart and has no offer fields', () {
    final Map<String, String> json = _body().toJson();
    expect(json.containsKey('cart'), isTrue);
    expect(json.containsKey('prescription_offer_id'), isFalse);
  });

  test('BOGO and bundle rows send only their group id and quantity beside a normal row', () {
    final OnlineCart normal = OnlineCart(null, 1, null, '10', '', null, null, 1, const [], null, const [], 'Item');
    expect(OnlineCart.bogo('g1', 2).toJson(), {'bogo_group_id': 'g1', 'quantity': 2});
    expect(OnlineCart.bundle('g2', 3).toJson(), {'bundle_group_id': 'g2', 'quantity': 3});
    expect(normal.toJson()['item_id'], 1);
    expect(normal.toJson().containsKey('bogo_group_id'), isFalse);
    final List<dynamic> cart = jsonDecode(_body().toJson()['cart']!);
    expect(cart.single['item_id'], 1);
  });
}

// SUMMARY
// Checks that a prescription offer order replaces the cart with its offer lines and a normal order is unchanged, and that BOGO and bundle rows carry only a group id and quantity.
