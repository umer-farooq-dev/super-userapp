part of '../screen/pharmacy_checkout_screen.dart';

class _BillingSummarySection extends StatelessWidget {
  final CheckoutController checkoutController;
  final double total;
  final Module module;
  final double subTotal;
  final double discount;
  final double bundleSaving;
  final CouponController couponController;
  final bool taxIncluded;
  final double tax;
  final double deliveryCharge;
  final Widget? checkoutButton;
  final double referralDiscount;
  final double proDiscount;
  final double proDeliveryDiscount;
  final double saverDeliveryAdjustment;
  final String deliveryChargeForView;
  final double extraChargeForToolTip;
  final double extraPackagingCharge;

  const _BillingSummarySection({required this.checkoutController, required this.total, required this.module, required this.subTotal,
    required this.discount, this.bundleSaving = 0, required this.couponController, required this.taxIncluded, required this.tax,
    required this.deliveryCharge,
    this.checkoutButton, required this.referralDiscount,
    required this.proDiscount, required this.proDeliveryDiscount, required this.saverDeliveryAdjustment,
    required this.deliveryChargeForView, required this.extraChargeForToolTip, required this.extraPackagingCharge});

  @override
  Widget build(BuildContext context) {
    bool takeAway = checkoutController.orderType == 'take_away';
    bool isDesktop = ResponsiveHelper.isDesktop(context);
    bool isGuestLoggedIn = AuthHelper.isGuestLoggedIn();
    return Container(
      decoration: ResponsiveHelper.isDesktop(context) ? BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)],
      ) : null,
      padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
      child: Column(children: [

        isDesktop ? pricingView(context: context, takeAway: takeAway) : const SizedBox(),

        SizedBox(height: isDesktop && !isGuestLoggedIn ? Dimensions.paddingSizeSmall : 0),

        /// Coupon
        isDesktop && !isGuestLoggedIn ? PharmacyCouponSection(
          checkoutController: checkoutController, total: total, subTotal: subTotal,
          discount: discount, deliveryCharge: deliveryCharge,
        ) : const SizedBox(),

        Padding(
          padding: EdgeInsets.fromLTRB(
            Dimensions.paddingSizeDefault, isDesktop && !isGuestLoggedIn ? Dimensions.paddingSizeDefault : 0,
            Dimensions.paddingSizeDefault, isDesktop ? Dimensions.paddingSizeDefault : 0,
          ),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            const SizedBox.shrink(),

            !isDesktop ? pricingView(context: context, takeAway: takeAway) : const SizedBox(),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            const SizedBox(),

            ResponsiveHelper.isDesktop(context) ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text( 'total_amount'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).primaryColor)),
                      (checkoutController.taxIncluded == 1 && ((checkoutController.orderTax ?? 0) > 0)) ? Text(' ${'vat_tax_inc'.tr}', style: robotoMedium.copyWith(
                        fontSize: Dimensions.fontSizeExtraSmall
                      )) : const SizedBox(),
                    ],
                  ),
                ],
              ),
              PriceConverter.convertAnimationPrice(
                checkoutController.viewTotalPrice,
                textStyle: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: checkoutController.isPartialPay ? Theme.of(context).textTheme.bodyMedium!.color : Theme.of(context).primaryColor),
              ),
            ]) : const SizedBox(),
          ]),
        ),

        ResponsiveHelper.isDesktop(context) ? Padding(
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeLarge),
          child: checkoutButton,
        ) : const SizedBox(),

      ]),
    );
  }

  Widget pricingView({required BuildContext context, required bool takeAway}) {
    final ProActiveBenefit? proBenefit = Get.find<ProController>().activeOfferModel?.benefit;
    final bool isPro = (Get.find<ProfileController>().userInfoModel?.proStatus ?? false);

    final bool isFreeDelivery = deliveryCharge == 0 || (couponController.coupon != null && couponController.coupon!.couponType == 'free_delivery');
    final String? discountSourceMessage = discount > 0
        ? Get.find<HappyHourController>().discountSourceMessageFor(checkoutController.store?.id) : null;

    final saverDeliveryOption = checkoutController.selectedSaverDeliveryOption;
    final String? saverDeliveryType = checkoutController.saverDeliveryType;
    final bool showSaverDeliveryOption = saverDeliveryAdjustment != 0
        && (saverDeliveryType == 'express' || saverDeliveryType == 'slightly_delay');
    final String? surgeMessage = DeliveryFeeTooltip.surgeMessage(checkoutController.surgePrice);
    final String? saverLimitMessage = DeliveryFeeTooltip.blockedSaverReductionMessage(
      blockedAmount: checkoutController.getBlockedSaverDeliveryReduction(
        deliveryCharge: deliveryCharge, deliveryOption: saverDeliveryOption,
      ),
      minimumDeliveryCharge: checkoutController.saverMinimumDeliveryCharge,
    );

    return Column(children: [

      Padding(
        padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : 0),
        child: const ProCouponBenefitBanner(),
      ),

      Align(
        alignment: AlignmentDirectional.centerStart,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : 0,
            vertical: Dimensions.paddingSizeSmall,
          ),
          child: Text('billing_summary'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
        ),
      ),

      Padding(
        padding: EdgeInsets.symmetric(horizontal: ResponsiveHelper.isDesktop(context) ? Dimensions.paddingSizeLarge : 0),
        child: Column(
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('item_price'.tr, style: robotoRegular),
              Text(PriceConverter.convertPrice(subTotal + bundleSaving), style: robotoMedium, textDirection: TextDirection.ltr),
            ]),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                Text('discount'.tr, style: robotoRegular),
                if(discountSourceMessage != null) ...[
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                  CustomToolTip(
                    message: discountSourceMessage,
                    size: Dimensions.fontSizeLarge,
                    preferredDirection: AxisDirection.up,
                  ),
                ],
              ]),
              Text('(-) ${PriceConverter.convertPrice(discount + bundleSaving)}', style: robotoRegular, textDirection: TextDirection.ltr),
            ]),
            const SizedBox(height: Dimensions.paddingSizeSmall),

            (isPro && proBenefit?.type == ProBenefitType.discount && proDiscount > 0) ? Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('discount_pro'.tr, style: robotoRegular),
                Text('(-) ${PriceConverter.convertPrice(proDiscount)}', style: robotoRegular, textDirection: TextDirection.ltr),
              ]),
              const SizedBox(height: Dimensions.paddingSizeSmall),
            ]) : const SizedBox(),

            (couponController.discount! > 0 || couponController.freeDelivery) ? Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text(couponController.coupon?.couponType == 'pro_customer' ? 'coupon_discount_pro'.tr : 'coupon_discount'.tr, style: robotoRegular),
                (couponController.coupon != null && couponController.coupon!.couponType == 'free_delivery') ? Text(
                  'free_delivery'.tr, style: robotoRegular.copyWith(color: Theme.of(context).primaryColor),
                ) : Text(
                  '(-) ${PriceConverter.convertPrice(couponController.discount)}',
                  style: robotoRegular, textDirection: TextDirection.ltr,
                ),
              ]),
              const SizedBox(height: Dimensions.paddingSizeSmall),
            ]) : const SizedBox(),

            referralDiscount > 0 ? Column(children: [
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('referral_discount'.tr, style: robotoRegular),

                Text(
                  '(-) ${PriceConverter.convertPrice(referralDiscount)}',
                  style: robotoRegular, textDirection: TextDirection.ltr,
                ),
              ]),
              const SizedBox(height: Dimensions.paddingSizeSmall),
            ]) : const SizedBox(),

            ((checkoutController.taxIncluded == null) || taxIncluded || (checkoutController.orderTax == 0)) ? const SizedBox() : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('vat_tax'.tr, style: robotoRegular),
              Text(('(+) ') + PriceConverter.convertPrice(tax), style: robotoRegular, textDirection: TextDirection.ltr),
            ]),
            SizedBox(height: ((checkoutController.taxIncluded == null) || taxIncluded || (checkoutController.orderTax == 0)) ? 0 : Dimensions.paddingSizeSmall),

            (!takeAway && Get.find<SplashController>().configModel!.dmTipsStatus == 1) ? Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('delivery_man_tips'.tr, style: robotoRegular),
                Text('(+) ${PriceConverter.convertPrice(checkoutController.tips)}', style: robotoRegular, textDirection: TextDirection.ltr),
              ],
            ) : const SizedBox.shrink(),
            SizedBox(height: !takeAway && Get.find<SplashController>().configModel!.dmTipsStatus == 1 ? Dimensions.paddingSizeSmall : 0.0),

            if(extraPackagingCharge > 0) ...[
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('extra_packaging'.tr, style: robotoRegular),
                Text('(+) ${PriceConverter.convertPrice(extraPackagingCharge)}', style: robotoRegular, textDirection: TextDirection.ltr),
              ]),
              const SizedBox(height: Dimensions.paddingSizeSmall),
            ],

            // Nothing is being delivered on a pickup, so the row has no fee to report —
            // and with the charge at zero it read "Delivery Fee: Free", which offers a
            // saving that was never on the table.
            (takeAway || (AuthHelper.isGuestLoggedIn() && checkoutController.guestAddress == null)) ? const SizedBox() : Row( children: [
              Text('delivery_fee'.tr, style: robotoRegular),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),

              isFreeDelivery ? const SizedBox() : (checkoutController.orderType == 'delivery') && (checkoutController.store?.selfDeliverySystem == 0)
                  && surgeMessage != null ? CustomToolTip(
                message: <String>[surgeMessage, ?saverLimitMessage].join('\n\n'),
              ) : deliveryChargeForView != PriceConverter.convertPrice(0) && (checkoutController.orderType == 'delivery') && checkoutController.extraCharge != null && (deliveryChargeForView != '0') && extraChargeForToolTip > 0 ? CustomToolTip(
                message: <String>[
                  '${'this_charge_include_extra_vehicle_charge'.tr} ${PriceConverter.convertPrice(extraChargeForToolTip)}',
                  ?saverLimitMessage,
                ].join('\n\n'),
                preferredDirection: AxisDirection.right,
                child: const Icon(Icons.info, color: Colors.blue, size: 14),
              ) : saverLimitMessage != null ? CustomToolTip(
                message: saverLimitMessage,
                child: const Icon(Icons.info, color: Colors.blue, size: 14),
              ) : const SizedBox(),


              const Spacer(),

              (checkoutController.distance == -1 || checkoutController.summaryLoading) ? const _CalculatingText() : isFreeDelivery ? Text(
                'free'.tr, style: robotoRegular.copyWith(color: Theme.of(context).primaryColor),
              ) : Text(
                '(+) ${PriceConverter.convertPrice(deliveryCharge)}', style: robotoRegular, textDirection: TextDirection.ltr,
              ),
            ]),

            (isPro && proBenefit?.type == ProBenefitType.deliveryFee && proDeliveryDiscount > 0 && !takeAway && checkoutController.orderType != 'dine_in') ? Column(children: [
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Row(mainAxisSize: MainAxisSize.min, children: [
                  Text('delivery_fee_discount_pro'.tr, style: robotoRegular),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),

                  CustomToolTip(
                    message: '${proBenefit?.offerType == ProOfferType.fullFree ? '100' : (proBenefit?.chargeDiscountPercentage ?? 0).toStringAsFixed(0)}% ${'delivery_fee_discount_applied'.tr}',
                    size: Dimensions.fontSizeLarge,
                    preferredDirection: AxisDirection.up,
                  ),
                ]),
                Text('(-) ${PriceConverter.convertPrice(proDeliveryDiscount)}', style: robotoRegular, textDirection: TextDirection.ltr),
              ]),
            ]) : const SizedBox(),

            showSaverDeliveryOption ? Column(children: [
              const SizedBox(height: Dimensions.paddingSizeSmall),
              Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                Text('${saverDeliveryType!.tr.replaceAll('_', ' ').capitalize} ${'delivery'.tr}', style: robotoRegular),
                Text(
                  '${saverDeliveryType == 'express' ? '(+) ' : '(-) '}${PriceConverter.convertPrice(saverDeliveryAdjustment.abs())}',
                  style: robotoRegular, textDirection: TextDirection.ltr,
                ),
              ]),
            ]) : const SizedBox(),

            SizedBox(height: Get.find<SplashController>().configModel!.additionalChargeStatus! && !(AuthHelper.isGuestLoggedIn() && checkoutController.guestAddress == null) ? Dimensions.paddingSizeSmall : 0),

            Get.find<SplashController>().configModel!.additionalChargeStatus! ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Expanded(child: Text(
                Get.find<SplashController>().configModel!.additionalChargeName != null && Get.find<SplashController>().configModel!.additionalChargeName!.isNotEmpty
                ? Get.find<SplashController>().configModel!.additionalChargeName!
                    : (module.isTaxi == true || module.isParcel == true) ? 'service_charge'.tr : 'additional_charge'.tr,
                style: robotoRegular, overflow: TextOverflow.ellipsis, maxLines: 1,
              )),
              const SizedBox(width: Dimensions.paddingSizeSmall),

              Text(
                '(+) ${PriceConverter.convertPrice(Get.find<SplashController>().configModel!.additionCharge)}',
                style: robotoRegular, textDirection: TextDirection.ltr,
              ),
            ]) : const SizedBox(),
            SizedBox(height: checkoutController.isPartialPay ? Dimensions.paddingSizeSmall : 0),

            checkoutController.isPartialPay ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('paid_by_wallet'.tr, style: robotoRegular),
              Text('(-) ${PriceConverter.convertPrice(Get.find<ProfileController>().userInfoModel!.walletBalance!)}', style: robotoRegular, textDirection: TextDirection.ltr),
            ]) : const SizedBox(),
            SizedBox(height: checkoutController.isPartialPay ? Dimensions.paddingSizeSmall : 0),

            checkoutController.isPartialPay ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(
                'due_payment'.tr,
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: !ResponsiveHelper.isDesktop(context) ? Theme.of(context).textTheme.bodyMedium!.color : Theme.of(context).primaryColor),
              ),
              PriceConverter.convertAnimationPrice(
                checkoutController.viewTotalPrice,
                textStyle: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: !ResponsiveHelper.isDesktop(context) ? Theme.of(context).textTheme.bodyMedium!.color : Theme.of(context).primaryColor),
              )
            ]) : const SizedBox(),

            const SizedBox(height: Dimensions.paddingSizeDefault),
            const _PolicyAgreementBox(),
          ],
        ),
      ),
    ]);
  }
}


class _CalculatingText extends StatefulWidget {
  const _CalculatingText();

  @override
  State<_CalculatingText> createState() => _CalculatingTextState();
}

class _CalculatingTextState extends State<_CalculatingText> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this, duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      child: Text('${'calculating'.tr}...', style: robotoMedium.copyWith(color: Colors.red)),
      builder: (BuildContext context, Widget? text) {
        final double sweep = _controller.value * 4 - 2;

        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (Rect bounds) => LinearGradient(
            colors: const [Colors.red, Colors.orangeAccent, Colors.red],
            begin: Alignment(sweep - 0.6, 0),
            end: Alignment(sweep + 0.6, 0),
          ).createShader(bounds),
          child: text,
        );
      },
    );
  }
}

class _PolicyAgreementBox extends StatefulWidget {
  const _PolicyAgreementBox();

  @override
  State<_PolicyAgreementBox> createState() => _PolicyAgreementBoxState();
}

class _PolicyAgreementBoxState extends State<_PolicyAgreementBox> {
  late final TapGestureRecognizer _privacyTap;
  late final TapGestureRecognizer _termsTap;
  late final TapGestureRecognizer _refundTap;

  @override
  void initState() {
    super.initState();
    _privacyTap = TapGestureRecognizer()..onTap = () => Get.toNamed(RouteHelper.getPrivacyPolicyRoute());
    _termsTap = TapGestureRecognizer()..onTap = () => Get.toNamed(RouteHelper.getTermsAndConditionRoute());
    _refundTap = TapGestureRecognizer()..onTap = () => Get.toNamed(RouteHelper.getRefundPolicyRoute());
  }

  @override
  void dispose() {
    _privacyTap.dispose();
    _termsTap.dispose();
    _refundTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color bodyColor = Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
    final TextStyle linkStyle = robotoBold.copyWith(
      fontSize: Dimensions.fontSizeSmall,
      color: bodyColor,
      decoration: TextDecoration.underline,
    );
    final TextStyle baseStyle = robotoRegular.copyWith(
      fontSize: Dimensions.fontSizeDefault,
      color: bodyColor,
      height: 1.5,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Get.find<ThemeController>().darkTheme ? Theme.of(context).cardColor : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Text.rich(
        TextSpan(style: baseStyle, children: [
          TextSpan(text: '${'by_continuing_you_will_agree_with'.tr} '),
          TextSpan(text: 'privacy_policy'.tr, style: linkStyle, recognizer: _privacyTap),
          const TextSpan(text: ', '),
          TextSpan(text: 'terms_and_conditions'.tr, style: linkStyle, recognizer: _termsTap),
          TextSpan(text: ' ${'and'.tr} '),
          TextSpan(text: 'refund_policy'.tr, style: linkStyle, recognizer: _refundTap),
        ]),
      ),
    );
  }
}

// SUMMARY
// Lower half of the pharmacy checkout: the billing summary with every discount, fee, tip and
// charge line and their tooltips, the delivery fee that animates while the server is still
// calculating it, the total row and the policy notice.
