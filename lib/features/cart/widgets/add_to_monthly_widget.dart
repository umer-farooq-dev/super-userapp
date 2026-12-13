import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/cart/widgets/cart_checkbox.dart';
import 'package:sixam_mart/features/checkout/controllers/checkout_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class MonthlyReorderSection extends StatelessWidget {
  const MonthlyReorderSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CheckoutController>(builder: (controller) {
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(color: const Color(0xFFFFF1C2), borderRadius: BorderRadius.circular(16)),
        child: Row(children: [
          Text(
            'add_to_monthly_order'.tr,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, height: 1.1, letterSpacing: -0.48, color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
          InkWell(
            onTap: () => _showMonthlyPolicySheet(context, controller),
            customBorder: const CircleBorder(),
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                height: 20, width: 20,
                decoration: const BoxDecoration(color: Color(0xFF3979E0), shape: BoxShape.circle),
                alignment: Alignment.center,
                child: const Icon(Icons.info_outline, color: Colors.white, size: 14),
              ),
            ),
          ),
          const Spacer(),
          CartCheckbox(value: controller.monthlySubscribe, onTap: controller.toggleMonthlySubscribe),
        ]),
      );
    });
  }
}

void _showMonthlyPolicySheet(BuildContext context, CheckoutController controller) {
  final List<String> policyKeys = controller.getMonthlyReorderPolicy();
  Get.bottomSheet(
    Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, Dimensions.paddingSizeSmall, Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge),
      child: SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(
            child: Container(
              height: 5,
              width: 42,
              decoration: BoxDecoration(
                color: Theme.of(context).disabledColor.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              ),
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: InkWell(
              onTap: () => Get.back(),
              child: Icon(Icons.close, color: Theme.of(context).disabledColor),
            ),
          ),
          Text(
            'monthly_reorder_policy'.tr,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (int i = 0; i < policyKeys.length; i++)
                Padding(
                  padding: EdgeInsets.only(bottom: i == policyKeys.length - 1 ? 0 : Dimensions.paddingSizeSmall),
                  child: _PolicyStep(stepNumber: i + 1, text: policyKeys[i].tr),
                ),
            ]),
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
          Center(
            child: TextButton(
              onPressed: () => Get.back(),
              child: Text(
                'got_it'.tr,
                style: robotoMedium.copyWith(
                  fontSize: Dimensions.fontSizeDefault,
                  color: Theme.of(context).primaryColor,
                  decoration: TextDecoration.underline,
                  decorationColor: Theme.of(context).primaryColor,
                ),
              ),
            ),
          ),
        ]),
      ),
    ),
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
  );
}

class _PolicyStep extends StatelessWidget {
  final int stepNumber;
  final String text;

  const _PolicyStep({required this.stepNumber, required this.text});

  @override
  Widget build(BuildContext context) {
    final Color textColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(
        '$stepNumber.',
        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: textColor, height: 1.45),
      ),
      const SizedBox(width: Dimensions.paddingSizeSmall),
      Expanded(
        child: Text(
          text,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: textColor, height: 1.45),
        ),
      ),
    ]);
  }
}
