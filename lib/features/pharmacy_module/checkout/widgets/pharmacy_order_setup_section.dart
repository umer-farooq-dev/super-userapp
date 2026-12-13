import 'package:sixam_mart/features/pharmacy_module/checkout/widgets/pharmacy_delivery_section.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/widgets/pharmacy_delivery_type_section.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/widgets/pharmacy_guest_create_account.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/widgets/pharmacy_order_type_section.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/widgets/pharmacy_time_slot_section.dart';

import '../pharmacy_checkout.dart';

class PharmacyOrderSetupSection extends StatelessWidget {
  final CheckoutController checkoutController;
  final bool showOrderType;
  final double charge;
  final double deliveryCharge;
  final double total;
  final List<AddressModel> address;
  final bool tomorrowClosed;
  final bool todayClosed;
  final Module? module;
  final bool proFreeDelivery;
  final JustTheController tooltipController2;
  final TextEditingController guestNameTextEditingController;
  final TextEditingController guestNumberTextEditingController;
  final TextEditingController guestEmailController;
  final FocusNode guestNumberNode;
  final FocusNode guestEmailNode;
  final TextEditingController guestPasswordController;
  final TextEditingController guestConfirmPasswordController;
  final FocusNode guestPasswordNode;
  final FocusNode guestConfirmPasswordNode;

  const PharmacyOrderSetupSection({
    super.key, required this.checkoutController, required this.showOrderType, required this.charge, required this.deliveryCharge,
    required this.total, required this.address, required this.tomorrowClosed, required this.todayClosed,
    this.module, this.proFreeDelivery = false, required this.tooltipController2,
    required this.guestNameTextEditingController, required this.guestNumberTextEditingController, required this.guestEmailController,
    required this.guestNumberNode, required this.guestEmailNode, required this.guestPasswordController,
    required this.guestConfirmPasswordController, required this.guestPasswordNode, required this.guestConfirmPasswordNode,
  });

  @override
  Widget build(BuildContext context) {
    final bool takeAway = checkoutController.orderType == 'take_away';
    final bool isGuestLoggedIn = AuthHelper.isGuestLoggedIn();
    final bool canCreateAccount = isGuestLoggedIn && Get.find<SplashController>().configModel!.centralizeLoginSetup!.manualLoginStatus!;

    return Column(children: [
      if(showOrderType) ...[
        const PharmacyOrderTypeSection(),
        const SizedBox(height: Dimensions.paddingSizeLarge),
      ],

      GetBuilder<CheckoutController>(builder: (controller) {
        final bool isMultipleOrder = showOrderType && controller.monthlySubscribe;
        final bool showTimeSlot = !isMultipleOrder && PharmacyTimeSlotSection.shouldRender(checkoutController: controller);
        final bool showSaver = !isMultipleOrder && controller.isInstantDelivery && PharmacySaverDeliveryTimeWidget.canShow(controller: controller);
        final Widget? saverOptions = showSaver ? PharmacySaverDeliveryTimeWidget(
          checkoutController: controller, deliveryCharge: deliveryCharge, originalDeliveryCharge: charge, proFreeDelivery: proFreeDelivery,
        ) : null;

        return Column(children: [
          // Stays at one tree position in every case, since its state applies the default delivery type once.
          PharmacyDeliveryTypeSection(
            homeDeliveryEnabled: Get.find<SplashController>().configModel!.homeDeliveryStatus == 1 && (checkoutController.store!.delivery ?? true),
            takeAwayEnabled: Get.find<SplashController>().configModel!.takeawayStatus == 1 && (checkoutController.store!.takeAway ?? false),
            total: total,
            charge: charge,
            isHidden: isMultipleOrder,
            instantDeliveryContent: showTimeSlot ? PharmacyTimeSlotSection(
              checkoutController: controller, tooltipController2: tooltipController2,
              tomorrowClosed: tomorrowClosed, todayClosed: todayClosed, module: module, trailingContent: saverOptions,
            ) : saverOptions,
          ),

          if(isMultipleOrder)
            const Padding(
              padding: EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
              child: PharmacyRepeatOrderSection(),
            ),
        ]);
      }),

      PharmacyDeliverySection(checkoutController: checkoutController, address: address,
        guestNameTextEditingController: guestNameTextEditingController, guestNumberTextEditingController: guestNumberTextEditingController,
        guestNumberNode: guestNumberNode, guestEmailController: guestEmailController, guestEmailNode: guestEmailNode,
      ),
      SizedBox(height: !takeAway || isGuestLoggedIn ? Dimensions.paddingSizeLarge : 0),

      if(canCreateAccount) ...[
        PharmacyGuestCreateAccount(
          guestPasswordController: guestPasswordController, guestConfirmPasswordController: guestConfirmPasswordController,
          guestPasswordNode: guestPasswordNode, guestConfirmPasswordNode: guestConfirmPasswordNode,
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),
      ],
    ]);
  }
}

// SUMMARY
// The choices a pharmacy cart order is set up with: order type (once or monthly), delivery type,
// the repeat order card or schedule and saver tier, delivery address and contact, and account creation for guests.
