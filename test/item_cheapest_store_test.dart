import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';

void main() {
  test('a list card reads its cheapest pharmacy', () {
    final Item item = Item.fromJson({'id': 489, 'name': 'Napa Extra 500', 'price': 110.0, 'cheapest_store': {
      'store_id': 6, 'store_name': 'Daily Care', 'price': 110.0, 'discount': 10.0, 'discount_type': 'amount', 'discounted_price': 100.0, 'in_stock': true,
    }});
    expect(item.cheapestStore?.storeId, 6);
    expect(item.cheapestStore?.storeName, 'Daily Care');
    expect(item.cheapestStore?.price, 110.0);
    expect(item.cheapestStore?.discountedPrice, 100.0);
  });

  test('an item without one stays empty', () {
    expect(Item.fromJson({'id': 1, 'name': 'Other', 'price': 10.0}).cheapestStore, isNull);
  });
}

// SUMMARY
// Checks that an item reads the cheapest pharmacy from a list response, and that it is optional.
