import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/features/order/domain/models/repeat_log_model.dart';
import 'package:sixam_mart/features/order/helper/repeat_orders_helper.dart';
import 'package:sixam_mart/features/order/widgets/cancellation_dialogue_widget.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RepeatOrderDatesRow extends StatelessWidget {
  final RepeatLogModel repeatLog;
  final DateTime? singleOrderDate;
  const RepeatOrderDatesRow({super.key, required this.repeatLog, this.singleOrderDate});

  @override
  Widget build(BuildContext context) {
    final List<DateTime> dates = repeatLog.orders.map((RepeatLogOrder order) => order.scheduleAt).whereType<DateTime>().toList();
    final TextStyle mutedStyle = robotoRegular.copyWith(color: Theme.of(context).disabledColor);

    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        height: 28, width: 28,
        decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: Icon(Icons.edit_calendar_outlined, size: 16, color: Theme.of(context).disabledColor),
      ),
      const SizedBox(width: Dimensions.paddingSizeSmall),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('date_and_time'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
        const SizedBox(height: 2),
        if(singleOrderDate != null)
          Text(DateFormat('EEEE, d MMM yy  •  h:mm a').format(singleOrderDate!), style: mutedStyle)
        else if(dates.isNotEmpty) switch(repeatLog.repeatType) {
          'custom' => InkWell(
            onTap: () => Get.bottomSheet(_CustomDatesSheet(dates: dates), backgroundColor: Colors.transparent, isScrollControlled: true),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Flexible(child: Text('see_order_date_and_time'.tr, style: robotoMedium.copyWith(color: Colors.blue.shade600))),
              Icon(Icons.chevron_right_rounded, size: 20, color: Colors.blue.shade600),
            ]),
          ),
          'monthly' => Text(monthlyScheduleText(dates), style: mutedStyle),
          _ => Text('${dates.map(DateFormat('EEEE, d MMM yy').format).join('  •  ')}\n${DateFormat('h:mm a').format(dates.first)}', style: mutedStyle),
        },
      ])),
    ]);
  }
}

class RepeatOrdersSection extends StatelessWidget {
  final RepeatLogModel repeatLog;
  final int? currentOrderId;
  final ValueChanged<int> onOpenOrder;
  const RepeatOrdersSection({super.key, required this.repeatLog, required this.currentOrderId, required this.onOpenOrder});

  @override
  Widget build(BuildContext context) {
    final RepeatOrderGroups groups = RepeatOrderGroups.from(repeatLog.orders);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        Expanded(child: Text('orders'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge))),
        InkWell(
          onTap: () => Get.bottomSheet(
            _MultipleOrdersSheet(groups: groups, currentOrderId: currentOrderId, onOpenOrder: onOpenOrder),
            backgroundColor: Colors.transparent, isScrollControlled: true,
          ),
          child: Text('view_all'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.blue.shade600)),
        ),
      ]),
      _CurrentOrderCards(groups: groups, onOpenOrder: onOpenOrder),
    ]);
  }
}

class _CurrentOrderCards extends StatelessWidget {
  final RepeatOrderGroups groups;
  final ValueChanged<int> onOpenOrder;
  final bool closesSheet;
  const _CurrentOrderCards({required this.groups, required this.onOpenOrder, this.closesSheet = false});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if(groups.ongoing != null)
        _HighlightedOrderCard(
          label: groups.ongoing!.isOverdue ? '${'ongoing'.tr} (${'overdue'.tr})' : 'ongoing'.tr, order: groups.ongoing!, color: Colors.amber.withValues(alpha: 0.1),
          onOpen: () => _openOrder(groups.ongoing!, onOpenOrder, closesSheet: closesSheet),
        ),
      if(groups.next != null)
        _HighlightedOrderCard(
          label: groups.next!.isOverdue ? 'overdue'.tr : 'next'.tr, order: groups.next!, color: Colors.blue.withValues(alpha: 0.08),
          onOpen: () => _openOrder(groups.next!, onOpenOrder, closesSheet: closesSheet),
        ),
    ]);
  }
}

void _openOrder(RepeatLogOrder order, ValueChanged<int> onOpenOrder, {required bool closesSheet}) {
  if(closesSheet) {
    Get.back();
  }
  if(order.id != null) {
    onOpenOrder(order.id!);
  }
}

String _scheduleText(RepeatLogOrder order) {
  return order.scheduleAt == null ? '' : DateFormat('d MMM yy,  hh:mm a').format(order.scheduleAt!);
}

class _HighlightedOrderCard extends StatelessWidget {
  final String label;
  final RepeatLogOrder order;
  final Color color;
  final VoidCallback onOpen;
  const _HighlightedOrderCard({required this.label, required this.order, required this.color, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
      child: InkWell(
        onTap: onOpen,
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(label, style: robotoRegular),
              const SizedBox(height: 2),
              Text('#ID ${order.displayId ?? ''}', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
              const SizedBox(height: 2),
              Text(_scheduleText(order), style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
            ])),
            Container(
              height: 28, width: 28,
              decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
              child: Icon(Icons.arrow_forward_rounded, size: 16, color: Colors.blue.shade600),
            ),
          ]),
        ),
      ),
    );
  }
}

class _RepeatSheet extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _RepeatSheet({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          Row(children: [
            Expanded(child: Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge))),
            InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Get.back(),
              child: Container(
                height: 36, width: 36,
                decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                child: const Icon(Icons.close, size: 18),
              ),
            ),
          ]),
          ...children,
        ]),
      )),
    );
  }
}

class _CustomDatesSheet extends StatelessWidget {
  final List<DateTime> dates;
  const _CustomDatesSheet({required this.dates});

  @override
  Widget build(BuildContext context) {
    final Color dividerColor = Theme.of(context).disabledColor.withValues(alpha: 0.2);
    return _RepeatSheet(title: 'custom_order_date_and_time'.tr, children: [
      const SizedBox(height: Dimensions.paddingSizeLarge),
      Container(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        decoration: BoxDecoration(
          color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('${'selected_days_and_time'.tr} ${dates.length} ${'times'.tr.capitalizeFirst}', style: robotoBold),
          for(int index = 0; index < dates.length; index++) ...[
            if(index > 0) Divider(height: 1, color: dividerColor),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
              child: Row(children: [
                Expanded(child: Text(DateFormat('EEE, d MMM y').format(dates[index]), style: robotoRegular)),
                Text(DateFormat('hh:mm a').format(dates[index]), style: robotoRegular),
              ]),
            ),
          ],
        ]),
      ),
    ]);
  }
}

class _MultipleOrdersSheet extends StatelessWidget {
  final RepeatOrderGroups groups;
  final int? currentOrderId;
  final ValueChanged<int> onOpenOrder;
  const _MultipleOrdersSheet({required this.groups, required this.currentOrderId, required this.onOpenOrder});

  Widget _orderList(String title, List<RepeatLogOrder> orders, {bool canCancel = false}) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const SizedBox(height: Dimensions.paddingSizeLarge),
      Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
      for(final RepeatLogOrder order in orders)
        _PlainOrderCard(order: order, currentOrderId: currentOrderId, onOpenOrder: onOpenOrder, canCancel: canCancel),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return _RepeatSheet(title: 'multiple_orders'.tr, children: [
      _CurrentOrderCards(groups: groups, onOpenOrder: onOpenOrder, closesSheet: true),
      if(groups.following.isNotEmpty) _orderList('following_orders'.tr, groups.following, canCancel: true),
      if(groups.completed.isNotEmpty) _orderList('completed'.tr, groups.completed),
      if(groups.canceled.isNotEmpty) _orderList('canceled'.tr, groups.canceled),
    ]);
  }
}

class _PlainOrderCard extends StatelessWidget {
  final RepeatLogOrder order;
  final int? currentOrderId;
  final ValueChanged<int> onOpenOrder;
  final bool canCancel;
  const _PlainOrderCard({required this.order, required this.currentOrderId, required this.onOpenOrder, required this.canCancel});

  void _cancel() {
    Get.back();
    Get.find<OrderController>().setOrderCancelReason('');
    Get.dialog(CancellationDialogueWidget(orderId: order.id, reloadOrderId: currentOrderId));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
      ),
      child: InkWell(
        onTap: () => _openOrder(order, onOpenOrder, closesSheet: true),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: Row(children: [
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('#ID ${order.displayId ?? ''}', style: robotoBold),
              const SizedBox(height: 2),
              Text(_scheduleText(order), style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
            ])),
            if(canCancel)
              PopupMenuButton<VoidCallback>(
                padding: EdgeInsets.zero,
                icon: const Icon(Icons.more_vert),
                onSelected: (VoidCallback action) => action(),
                itemBuilder: (_) => [PopupMenuItem<VoidCallback>(
                  value: _cancel,
                  child: Row(children: [
                    Icon(Icons.highlight_off, size: 20, color: Theme.of(context).colorScheme.error),
                    const SizedBox(width: Dimensions.paddingSizeSmall),
                    Text('cancel_order'.tr, style: robotoRegular),
                  ]),
                )],
              ),
          ]),
        ),
      ),
    );
  }
}

// SUMMARY
// Repeat order parts of pharmacy order details: the Date & Time row, showing one date on a single order, whose custom link opens a sheet listing each date and time, the Orders section with the ongoing and next order (marked overdue when late),
// and the View All sheet listing every order in the series, where a following order can be opened or canceled.
