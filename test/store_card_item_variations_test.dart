import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/store/domain/models/store_category_item_model.dart';

void main() {
  test('reads the variation names a pharmacy store item sends', () {
    final StoreCardItem item = StoreCardItem.fromJson({
      'id': 490, 'name': 'Omeprazole', 'unit_type': 'Pcs',
      'variations': [
        {'variant_key': 'Omeprazole10mg', 'name': 'Omeprazole10mg', 'price': 105.0, 'stock': 179},
        {'variant_key': 'Omeprazole20mg', 'name': 'Omeprazole20mg', 'price': 110.0, 'stock': 100},
        {'name': ''},
      ],
    });

    expect(item.variationNames, ['Omeprazole10mg', 'Omeprazole20mg']);
  });

  test('an item without variations has none', () {
    expect(StoreCardItem.fromJson({'id': 489, 'variations': []}).variationNames, isEmpty);
    expect(StoreCardItem.fromJson({'id': 489}).variationNames, isEmpty);
  });

  test('variation names survive the cache round trip', () {
    final StoreCardItem item = StoreCardItem.fromJson({'id': 493, 'variations': [{'name': 'asdfa'}]});

    expect(StoreCardItem.fromJson(item.toJson()).variationNames, ['asdfa']);
  });
}

// SUMMARY
// Tests that a store catalog item keeps the variation names the pharmacy store list sends, skips blank ones,
// and keeps them after being written to and read back from the cache.
