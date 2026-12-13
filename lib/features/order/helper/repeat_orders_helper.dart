import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sixam_mart/features/order/domain/models/repeat_log_model.dart';
import 'package:sixam_mart/helper/date_converter.dart';

class RepeatOrderGroups {
  final RepeatLogOrder? ongoing;
  final RepeatLogOrder? next;
  final List<RepeatLogOrder> following;
  final List<RepeatLogOrder> completed;
  final List<RepeatLogOrder> canceled;

  const RepeatOrderGroups({this.ongoing, this.next, this.following = const [], this.completed = const [], this.canceled = const []});

  factory RepeatOrderGroups.from(List<RepeatLogOrder> orders) {
    List<RepeatLogOrder> inGroup(String group) => orders.where((RepeatLogOrder order) => order.group == group).toList();
    final List<RepeatLogOrder> completed = inGroup('completed');
    final List<RepeatLogOrder> canceled = inGroup('canceled');
    final List<RepeatLogOrder> unfinished = orders.where((RepeatLogOrder order) => !completed.contains(order) && !canceled.contains(order)).toList();
    final List<RepeatLogOrder> upcoming = unfinished.where((RepeatLogOrder order) => order.orderStatus == 'pending').toList();
    final List<RepeatLogOrder> ongoing = unfinished.where((RepeatLogOrder order) => order.orderStatus != 'pending').toList();
    return RepeatOrderGroups(
      ongoing: ongoing.isEmpty ? null : ongoing.first,
      next: upcoming.isEmpty ? null : upcoming.first,
      following: upcoming.skip(1).toList(),
      completed: completed,
      canceled: canceled,
    );
  }
}

String monthlyScheduleText(List<DateTime> dates) {
  final String months = dates.map(DateFormat('MMMM').format).toSet().join(', ');
  // A short month delivers on its last day, so the latest day is the one the customer chose.
  final int chosenDay = dates.map((DateTime date) => date.day).reduce((int first, int second) => first > second ? first : second);
  return '$months  •  ${DateConverter.ordinalDay(chosenDay)} ${'day'.tr.capitalizeFirst}  •  ${DateFormat('hh:mm a').format(dates.first)}';
}

// SUMMARY
// Sorts a repeat series' orders by status into the ongoing order (any unfinished order past pending), the next order, the following orders, and the completed and canceled ones,
// and writes a monthly series' schedule as its months, chosen day and time.
