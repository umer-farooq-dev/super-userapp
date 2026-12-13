import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/order/domain/models/order_model.dart';

void main() {
  test('a series parent shows the current order status', () {
    final OrderModel order = OrderModel.fromJson({'id': 1, 'order_status': 'pending', 'is_repeat_parent': true, 'active_order_status': 'processing', 'child_orders_count': 3});
    expect(order.currentStatus, 'processing');
    expect(order.childOrdersCount, 3);
  });

  test('any other order shows its own status', () {
    expect(OrderModel.fromJson({'id': 1, 'order_status': 'delivered', 'active_order_status': 'pending'}).currentStatus, 'delivered');
  });
}

// SUMMARY
// Checks which status an order shows, for a repeat series parent and for any other order.
