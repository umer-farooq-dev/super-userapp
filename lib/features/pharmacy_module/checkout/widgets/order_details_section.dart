part of '../screen/pharmacy_checkout_screen.dart';

class _OrderDetailsSection extends StatelessWidget {
  final CheckoutController checkoutController;
  final Widget orderSection;
  final double deliveryCharge;
  final double subTotal;
  final double discount;
  final double total;
  final bool isCashOnDeliveryActive;
  final bool isDigitalPaymentActive;
  final bool isWalletActive;
  final bool isOfflinePaymentActive;
  final JustTheController dmTipsTooltipController;

  const _OrderDetailsSection({
    required this.checkoutController, required this.orderSection, required this.deliveryCharge,
    required this.subTotal, required this.discount, required this.total, required this.isCashOnDeliveryActive,
    required this.isDigitalPaymentActive, required this.isWalletActive, required this.isOfflinePaymentActive,
    required this.dmTipsTooltipController,
  });

  @override
  Widget build(BuildContext context) {
    final bool takeAway = checkoutController.orderType == 'take_away';
    final bool isDesktop = ResponsiveHelper.isDesktop(context);

    return Container(
      decoration: isDesktop ? BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ) : null,
      child: Column(children: [
        const SizedBox(height: Dimensions.paddingSizeLarge),

        orderSection,

        PharmacyDeliveryManTipsSection(
          takeAway: takeAway, tooltipController3: dmTipsTooltipController,
          totalPrice: total, onTotalChange: (double price) => total + price,
        ),
        SizedBox(height: !takeAway && Get.find<SplashController>().configModel!.dmTipsStatus == 1 ? Dimensions.paddingSizeLarge : 0),

        PharmacyCustomCardCheckout(
          padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
          child: PharmacyPaymentSection(
            isCashOnDeliveryActive: isCashOnDeliveryActive, isDigitalPaymentActive: isDigitalPaymentActive,
            isWalletActive: isWalletActive, total: total, checkoutController: checkoutController, isOfflinePaymentActive: isOfflinePaymentActive,
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        if(!isDesktop && !AuthHelper.isGuestLoggedIn())
          PharmacyCouponSection(
            checkoutController: checkoutController, total: total, subTotal: subTotal,
            discount: discount, deliveryCharge: deliveryCharge,
          ),
      ]),
    );
  }
}

// SUMMARY
// Order details half of the pharmacy checkout: the flow's own order section on top, then the
// delivery-man tips, the payment method and, on mobile, the coupon.
