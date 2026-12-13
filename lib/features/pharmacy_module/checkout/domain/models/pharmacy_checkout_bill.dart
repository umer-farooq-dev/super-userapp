class PharmacyCheckoutBill {
  final double subTotal;
  final double discount;
  final double bundleSaving;
  final double couponDiscount;
  final double referralDiscount;
  final double orderAmount;
  final double originalDeliveryCharge;
  final double deliveryCharge;
  final String deliveryChargeForView;
  final double extraChargeForToolTip;
  final double proDiscount;
  final double proDeliveryDiscount;
  final bool proFreeDelivery;
  final double saverDeliveryAdjustment;
  final double extraPackagingCharge;
  final double total;
  final double tax;
  final double? maxCodOrderAmount;
  final bool todayClosed;
  final bool tomorrowClosed;
  final bool isCashOnDeliveryActive;
  final bool isDigitalPaymentActive;
  final bool isOfflinePaymentActive;
  final bool isWalletActive;

  const PharmacyCheckoutBill({
    required this.subTotal, required this.discount, required this.bundleSaving, required this.couponDiscount,
    required this.referralDiscount, required this.orderAmount, required this.originalDeliveryCharge, required this.deliveryCharge,
    required this.deliveryChargeForView, required this.extraChargeForToolTip, required this.proDiscount,
    required this.proDeliveryDiscount, required this.proFreeDelivery, required this.saverDeliveryAdjustment, required this.extraPackagingCharge, required this.total,
    required this.tax, required this.maxCodOrderAmount, required this.todayClosed, required this.tomorrowClosed,
    required this.isCashOnDeliveryActive, required this.isDigitalPaymentActive, required this.isOfflinePaymentActive,
    required this.isWalletActive,
  });

  bool get hasAnyPaymentMethod => isCashOnDeliveryActive || isDigitalPaymentActive || isWalletActive || isOfflinePaymentActive;
}

// SUMMARY
// Everything the pharmacy checkout shows for the current basket in one snapshot: the item, discount,
// coupon, referral, Pro, delivery, saver and extra packaging figures, the total, whether the store is open today and
// tomorrow, and which payment methods this zone allows.
