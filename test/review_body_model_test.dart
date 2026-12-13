import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/review/domain/models/review_body_model.dart';

void main() {
  test('a pharmacy store review sends only the order, rating and comment', () {
    final Map<String, dynamic> json = ReviewBodyModel(orderId: '100009', rating: '5', comment: 'Nice', isStoreReview: true).toJson();
    expect(json, {'order_id': '100009', 'rating': '5', 'comment': 'Nice'});
  });

  test('other reviews keep every key', () {
    final Map<String, dynamic> json = ReviewBodyModel(productId: '490', orderId: '100009', rating: '5', comment: 'Nice').toJson();
    expect(json.keys, containsAll(['item_id', 'delivery_man_id', 'comment', 'order_id', 'rating', 'attachment']));
    expect(json['item_id'], '490');
  });
}

// SUMMARY
// Checks that a pharmacy store review leaves out the item and delivery man keys, and other reviews keep them.
