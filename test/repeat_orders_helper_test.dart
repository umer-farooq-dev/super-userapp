import 'package:flutter_test/flutter_test.dart';
import 'package:sixam_mart/features/order/domain/models/repeat_log_model.dart';
import 'package:sixam_mart/features/order/helper/repeat_orders_helper.dart';

RepeatLogOrder _order(int id, String group, String status) => RepeatLogOrder(id: id, group: group, orderStatus: status);

void main() {
  test('all pending: the first is next and the rest are following', () {
    final RepeatOrderGroups groups = RepeatOrderGroups.from([_order(1, 'upcoming', 'pending'), _order(2, 'upcoming', 'pending'), _order(3, 'upcoming', 'pending')]);
    expect(groups.ongoing, isNull);
    expect(groups.next?.id, 1);
    expect(groups.following.map((RepeatLogOrder order) => order.id), [2, 3]);
  });

  test('an order past pending is ongoing, and the first pending one is next', () {
    final RepeatOrderGroups groups = RepeatOrderGroups.from([_order(1, 'upcoming', 'accepted'), _order(2, 'upcoming', 'pending'), _order(3, 'upcoming', 'pending')]);
    expect(groups.ongoing?.id, 1);
    expect(groups.next?.id, 2);
    expect(groups.following.single.id, 3);
  });

  test('finished orders leave ongoing and next', () {
    final RepeatOrderGroups groups = RepeatOrderGroups.from([_order(1, 'completed', 'delivered'), _order(2, 'canceled', 'canceled'), _order(3, 'ongoing', 'processing'), _order(4, 'upcoming', 'pending')]);
    expect(groups.completed.single.id, 1);
    expect(groups.canceled.single.id, 2);
    expect(groups.ongoing?.id, 3);
    expect(groups.next?.id, 4);
    expect(groups.following, isEmpty);
  });

  test('a monthly schedule lists its months once, with the chosen day and time', () {
    expect(
      monthlyScheduleText([DateTime(2026, 11, 30, 16, 30), DateTime(2027, 1, 31, 16, 30), DateTime(2027, 2, 28, 16, 30)]),
      'November, January, February  •  31st Day  •  04:30 PM',
    );
  });

  test('parses a series from the response', () {
    final RepeatLogModel log = RepeatLogModel.fromJson({'repeat_type': 'weekly', 'orders': [
      {'id': 103082, 'display_id': '103082-A', 'group': 'upcoming', 'schedule_at': '2026-11-01 21:20:00'},
    ]});
    expect(log.repeatType, 'weekly');
    expect(log.orders.single.displayId, '103082-A');
    expect(log.orders.single.scheduleAt, DateTime(2026, 11, 1, 21, 20));
  });
}

// SUMMARY
// Checks how a repeat series is parsed from the response, sorted into its groups, and written as a monthly schedule.
