import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';

void main() {
  test('a store reads its discount and its own variations', () {
    final ItemStoreModel store = ItemStoreModel.fromJson(<String, dynamic>{
      'store_id': 44, 'price': 100.0, 'discount': 10.0, 'discount_type': 'amount', 'discounted_price': 90.0, 'in_stock': true,
      'variations': <Map<String, dynamic>>[<String, dynamic>{'type': 'Omeprazole20mg', 'price': 105, 'stock': 99934}],
    });

    expect(store.discount, 10.0);
    expect(store.discountType, 'amount');
    expect(store.variations.single.type, 'Omeprazole20mg');
    expect(store.variations.single.price, 105.0);
  });

  test('a store with no variations has an empty list', () {
    expect(ItemStoreModel.fromJson(<String, dynamic>{'store_id': 6, 'variations': <dynamic>[]}).variations, isEmpty);
  });
}

// SUMMARY
// Checks that a medicine's store reads the discount and per-store variations the item details API sends.
