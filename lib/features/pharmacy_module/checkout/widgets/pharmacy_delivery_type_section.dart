import '../pharmacy_checkout.dart';

class PharmacyDeliveryTypeSection extends StatefulWidget {
  final bool homeDeliveryEnabled;
  final bool takeAwayEnabled;
  final double total;
  final double charge;
  final Widget? instantDeliveryContent;
  final bool isHidden;

  const PharmacyDeliveryTypeSection({super.key,
    required this.homeDeliveryEnabled,
    required this.takeAwayEnabled,
    required this.total,
    required this.charge,
    this.instantDeliveryContent,
    this.isHidden = false,
  });

  @override
  State<PharmacyDeliveryTypeSection> createState() => _DeliveryTypeSectionState();
}

class _DeliveryTypeSectionState extends State<PharmacyDeliveryTypeSection> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(milliseconds: 200), () {
      if (!mounted) return;
      Get.find<CheckoutController>().setOrderType(
        widget.homeDeliveryEnabled ? 'delivery' : 'take_away',
        notify: true,
      );
    });
  }

  void _onSelect(String value) {
    final controller = Get.find<CheckoutController>();
    controller.setOrderType(value);
    controller.setInstruction(-1);

    if (controller.orderType == 'take_away') {
      if (controller.isPartialPay) {
        double tips = 0;
        try {
          tips = double.parse(controller.tipController.text);
        } catch (_) {}
        controller.checkBalanceStatus(widget.total, widget.charge + tips);
      }
    } else {
      if (controller.isPartialPay) {
        controller.changePartialPayment();
      } else {
        controller.setPaymentMethod(-1);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<(String, String)> options = [
      if (widget.homeDeliveryEnabled) ('delivery', 'home_delivery'.tr),
      if (widget.takeAwayEnabled) ('take_away', 'take_away'.tr),
    ];
    if (widget.isHidden || (options.isEmpty && widget.instantDeliveryContent == null)) {
      return const SizedBox.shrink();
    }

    return GetBuilder<CheckoutController>(builder: (controller) {
      if (widget.instantDeliveryContent != null) {
        return Padding(
          padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
          child: PharmacyCustomCardCheckout(
            padding: EdgeInsets.zero,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              if (options.isNotEmpty) ...[
                Padding(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('delivery_type'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                    const SizedBox(height: Dimensions.paddingSizeDefault),
                    PharmacyRadioSegment<String>(
                      options: options,
                      selected: controller.orderType,
                      onSelect: _onSelect,
                    ),
                  ]),
                ),
                Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
              ],
              Padding(
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: widget.instantDeliveryContent,
              ),
            ]),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
        child: PharmacyCustomCardCheckout(
          child: Row(children: [
            for (final (String type, String title) in options)
              Expanded(child: _DeliveryTypeSegment(
                title: title,
                selected: controller.orderType == type,
                onTap: () => _onSelect(type),
              )),
          ]),
        ),
      );
    });
  }
}

class _DeliveryTypeSegment extends StatelessWidget {
  final String title;
  final bool selected;
  final VoidCallback onTap;

  const _DeliveryTypeSegment({required this.title, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall + 2),
        decoration: BoxDecoration(
          color: selected ? Theme.of(context).primaryColor : Colors.transparent,
          borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        ),
        alignment: Alignment.center,
        child: Text(
          title,
          style: robotoMedium.copyWith(
            color: selected ? Colors.white : Theme.of(context).hintColor,
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// Home Delivery or Take Away choice for the pharmacy checkout. Shares one card with the delivery time content when
// there is any, as radio options under a title; otherwise it is a filled bar. Shows only the types the store offers,
// so a store with just one shows that one alone.
