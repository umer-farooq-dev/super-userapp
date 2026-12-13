import '../pharmacy_checkout.dart';


class PharmacyOrderTypeSection extends StatelessWidget {
  const PharmacyOrderTypeSection({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<CheckoutController>(builder: (checkoutController) {
      return PharmacyCustomCardCheckout(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Row(children: [
          Text('order_type'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
          const SizedBox(width: Dimensions.paddingSizeDefault),
          Expanded(child: PharmacyRadioSegment<bool>(
            options: [(false, 'only_once'.tr), (true, 'multiple'.tr)],
            selected: checkoutController.monthlySubscribe,
            onSelect: (bool monthly) {
              if(monthly != checkoutController.monthlySubscribe) {
                checkoutController.toggleMonthlySubscribe();
              }
            },
          )),
        ]),
      );
    });
  }
}

// SUMMARY
// "Order type" card for the pharmacy cart checkout: Only Once places a single order, Multiple
// makes it a monthly re-order, through the same flag the cart's monthly re-order uses.
