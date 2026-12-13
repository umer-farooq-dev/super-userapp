import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart/features/order/domain/models/order_model.dart';
import 'package:sixam_mart/features/order/helper/reviewable_items_helper.dart';

OrderDetailsModel line(int itemId, {bool? isReviewed}) =>
    OrderDetailsModel(itemId: itemId, isReviewed: isReviewed, itemDetails: Item(id: itemId, name: 'item $itemId', price: 1));

void main() {
  final List<OrderDetailsModel> details = <OrderDetailsModel>[line(1), line(2), line(3)];

  test('every item is pending when nothing has been reviewed', () {
    expect(ReviewableItemsHelper.unreviewed(details, null).map((OrderDetailsModel e) => e.itemDetails!.id), <int?>[1, 2, 3]);
  });

  test('a reviewed item drops out and the others stay pending', () {
    final List<Reviews> reviews = <Reviews>[Reviews(itemId: 2)];
    expect(ReviewableItemsHelper.unreviewed(details, reviews).map((OrderDetailsModel e) => e.itemDetails!.id), <int?>[1, 3]);
  });

  test('nothing is pending once every item is reviewed', () {
    final List<Reviews> reviews = <Reviews>[Reviews(itemId: 1), Reviews(itemId: 2), Reviews(itemId: 3)];
    expect(ReviewableItemsHelper.unreviewed(details, reviews), isEmpty);
  });

  test('the is_reviewed flag from the order wins over its reviews', () {
    final List<OrderDetailsModel> flagged = <OrderDetailsModel>[line(1, isReviewed: true), line(2, isReviewed: false), line(3)];
    final List<Reviews> reviews = <Reviews>[Reviews(itemId: 2), Reviews(itemId: 3)];
    expect(ReviewableItemsHelper.unreviewed(flagged, reviews).map((OrderDetailsModel e) => e.itemDetails!.id), <int?>[2]);
  });
}

// SUMMARY
// Checks which of an order's items still need a rating: all of them before any review, only the unrated ones after
// some, none once every item has been rated, and the order's own is_reviewed flag taking priority over its reviews.
