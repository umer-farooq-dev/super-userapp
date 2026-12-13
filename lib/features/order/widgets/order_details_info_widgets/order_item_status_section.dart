import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_utils/get_utils.dart';
import 'package:intl/intl.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/order/domain/models/order_model.dart';
import 'package:sixam_mart/theme/light_theme.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class OrderItemStatusSection extends StatelessWidget {
  final OrderModel order;
  final double total;
  final String? repeatType;
  final String? displayId;

  const OrderItemStatusSection({super.key, required this.order, required this.total, this.repeatType, this.displayId});

  @override
  Widget build(BuildContext context) {
    final colors = StatusBadgeColors.resolve(context, order.currentStatus);
    final formatted = order.createdAt == null ? '' : DateFormat('d MMM, y h:mm a').format(DateTime.parse(order.createdAt!).toLocal());
    final type = (order.orderType == 'delivery' ? 'home_delivery'.tr : order.orderType!.tr);
    final payment = order.paymentMethod == 'cash_on_delivery' ? 'cash_on_delivery'.tr
                  : order.paymentMethod == 'wallet' ? 'wallet_payment'.tr
                  : order.paymentMethod == 'partial_payment' ? 'partial_payment'.tr
                  : order.paymentMethod == 'offline_payment' ? 'offline_payment'.tr : 'digital_payment'.tr;
    return Column( mainAxisAlignment: MainAxisAlignment.start, crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Header Row
        Row(children: [
          Text(
            '#ID ${displayId ?? order.id}',
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),

          InkWell(
            onTap: () {
              Clipboard.setData(ClipboardData(text: order.id.toString()));
              showCustomSnackBar('order_id_copied'.tr, isError: false);
            },
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            child: Padding(
              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              child: Image.asset(Images.copyIcon, width: 14, height: 14),
            ),
          ),
          const SizedBox(width: Dimensions.paddingSizeExtraSmall),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 3),
            decoration: BoxDecoration(
              color: colors.background,
              borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
            ),
            child: Text(
              (order.currentStatus ?? '').tr.capitalizeFirst ?? '',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: colors.text),
            ),
          ),

          if(repeatType != null) ...[
            const SizedBox(width: Dimensions.paddingSizeExtraSmall),
            Expanded(child: Align(alignment: AlignmentDirectional.centerEnd, child: Container(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 3),
              decoration: BoxDecoration(
                color: Theme.of(context).disabledColor.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
              ),
              child: Text('multiple_order'.tr, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall)),
            ))),
          ],
        ]),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        // Order Placed date time
        Text(
          '${'order_placed'.tr.capitalize}: $formatted',
          style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: Theme.of(context).disabledColor,
          ),
        ),
        // Order type and payment method
        Text(
          repeatType != null
              ? '${'multiple_order'.tr} - $type (${repeatType!.tr}) & ${'paid_by'.tr} $payment.'
              : '${'order_type_is'.tr.capitalize} $type & ${'paid_by'.tr} $payment.',
          style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeSmall,
            color: Theme.of(context).disabledColor,
          ),
        ),
        if(order.cutlery ?? false)
          Text(
            '${'need_cutlery'.tr}.',
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Theme.of(context).disabledColor,
            ),
          ),
        const SizedBox(height: Dimensions.paddingSizeSmall)
      ],
    );
  }
}

class StatusBadgeColors {
  final Color background;
  final Color text;

  const StatusBadgeColors(this.background, this.text);

  static StatusBadgeColors resolve(BuildContext context, String? status) {
    if (status == 'refunded' || status == 'refund_requested' || status == 'refund_request_canceled') {
      return const StatusBadgeColors(Color(0x1AF44747), Color(0xFFF44747));
    }
    final mappedKey = _mapStatusKey(status);
    final bg = buttonBackgroundColorMap[mappedKey];
    final fg = buttonTextColorMap[mappedKey];
    if (bg != null && fg != null) {
      return StatusBadgeColors(bg, fg);
    }
    final fallback = Theme.of(context).disabledColor;
    return StatusBadgeColors(fallback.withValues(alpha: 0.15), fallback);
  }

  static String _mapStatusKey(String? status) {
    switch (status) {
      case 'pending':
        return 'pending';
      case 'accepted':
      case 'confirmed':
      case 'processing':
      case 'handover':
      case 'picked_up':
        return 'accepted';
      case 'delivered':
      case 'completed':
        return 'completed';
      case 'ongoing':
        return 'ongoing';
      // Rides spell it with two Ls.
      case 'canceled':
      case 'cancelled':
      case 'failed':
        return 'canceled';
      case 'refunded':
      case 'refund_requested':
      case 'refund_request_canceled':
        return 'expired';
      default:
        return 'pending';
    }
  }
}

// SUMMARY
// Top of order details: the order ID with copy, status badge, placed date, order type and payment, a cutlery note when asked for, plus a Multiple Order
// badge and repeat type on a repeat order. Also resolves the status badge colors.
