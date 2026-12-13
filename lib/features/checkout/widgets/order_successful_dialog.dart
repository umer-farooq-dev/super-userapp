import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/features/checkout/widgets/payment_failed_dialog.dart';
import 'package:sixam_mart/features/location/domain/models/zone_response_model.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/features/order/domain/models/order_model.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class OrderSuccessfulDialog extends StatefulWidget {
  final String? orderID;
  const OrderSuccessfulDialog({super.key, required this.orderID});

  @override
  State<OrderSuccessfulDialog> createState() => _OrderSuccessfulDialogState();
}

class _OrderSuccessfulDialogState extends State<OrderSuccessfulDialog> {
  bool? _isCashOnDeliveryActive = false;

  @override
  void initState() {
    super.initState();
    Get.find<OrderController>().trackOrder(widget.orderID.toString(), null, false);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async{
        await Get.offAllNamed(RouteHelper.getInitialRoute());
      },
      child: GetBuilder<OrderController>(builder: (orderController){
        double total = 0;
        bool success = true;
        bool parcel = false;
        double? maximumCodOrderAmount;
        if(orderController.trackModel != null) {
          total = ((orderController.trackModel!.orderAmount! / 100) * Get.find<SplashController>().configModel!.loyaltyPointItemPurchasePoint!);
          success = orderController.trackModel!.paymentStatus == 'paid' || orderController.trackModel!.paymentMethod == 'cash_on_delivery'
              || orderController.trackModel!.paymentMethod == 'partial_payment';
          parcel = orderController.trackModel!.paymentMethod == 'parcel';
          for(ZoneData zData in AddressHelper.getUserAddressFromSharedPref()!.zoneData!) {
            for(Modules m in zData.modules!) {
              if(m.id == Get.find<SplashController>().module!.id) {
                maximumCodOrderAmount = m.pivot!.maximumCodOrderAmount;
                break;
              }
            }
            if(zData.id ==  AddressHelper.getUserAddressFromSharedPref()!.zoneId){
              _isCashOnDeliveryActive = zData.cashOnDelivery;
            }
          }

          if (!success && !Get.isDialogOpen! && orderController.trackModel!.orderStatus != 'canceled') {
            Future.delayed(const Duration(seconds: 1), () {
              Get.dialog(PaymentFailedDialog(
                orderID: widget.orderID, isCashOnDelivery: _isCashOnDeliveryActive, orderAmount: total,
                maxCodOrderAmount: maximumCodOrderAmount, orderType: parcel ? 'parcel' : 'delivery',
                guestId: '',
              ), barrierDismissible: false);
            });
          }
        }

        return orderController.trackModel != null ? Center(
          child: Container(
            width: 500,
            padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, 0, Dimensions.paddingSizeLarge, Dimensions.paddingSizeExtremeLarge),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault)
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              ResponsiveHelper.isDesktop(context) ? Align(
                alignment: Alignment.topRight,
                child: IconButton(
                  onPressed: () => Get.back(),
                  icon: const Icon(Icons.clear),
                ),
              ) : const SizedBox(height: Dimensions.paddingSizeExtremeLarge),

              Image.asset(success ? Images.checked : Images.warning, width: 60, height: 60),
              const SizedBox(height: 16),

              Text(
                '${'order_id'.tr} #${widget.orderID}',
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, height: 1.1, letterSpacing: -0.42, color: Theme.of(context).primaryColor),
              ),
              const SizedBox(height: 16),

              Text(
                success ? parcel ? 'you_placed_the_parcel_request_successfully'.tr
                    : 'you_placed_the_order_successfully'.tr : 'your_order_is_failed_to_place'.tr,
                textAlign: TextAlign.center,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, height: 1.1, letterSpacing: -0.9),
              ),
              const SizedBox(height: 12),

              Text(
                success ? parcel ? 'your_parcel_request_is_placed_successfully'.tr
                    : 'your_order_is_placed_successfully'.tr : 'your_order_is_failed_to_place_because'.tr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, height: 1.2, letterSpacing: -0.36, color: Theme.of(context).disabledColor),
                textAlign: TextAlign.center,
              ),

              _ProSavingsView(success: success),

              if(success) ...[
                const SizedBox(height: 48),
                CustomButton(
                  buttonText: (Get.find<SplashController>().module?.moduleType == AppConstants.pharmacy ? 'explore_more_medicine' : 'explore_more').tr, width: 200, height: 40, radius: Dimensions.radiusMedium, fontSize: Dimensions.fontSizeDefault, isBold: true,
                  onPressed: () => Get.offAllNamed(RouteHelper.getInitialRoute()),
                ),
              ],
          ])),
        ) : const Center(child: CircularProgressIndicator());
      }),
    );
  }
}

// Shows the amount the user saved as a pro member on this order.
// Visible only when the pro feature is enabled, the user is a pro member,
// the order succeeded and the order carries a positive pro saving.
class _ProSavingsView extends StatelessWidget {
  final bool success;
  const _ProSavingsView({required this.success});

  @override
  Widget build(BuildContext context) {
    final OrderModel? order = Get.find<OrderController>().trackModel;
    final double proSavings = (order?.proDiscount ?? 0) + (order?.deliveryFeeReductionAmount ?? 0);
    final bool isProUser = Get.find<ProfileController>().proStatus;

    if (!success || !isProUser || proSavings <= 0) {
      return const SizedBox.shrink();
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeSmall),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, mainAxisSize: MainAxisSize.min, children: [
        Image.asset(Images.proPlanCrown, height: 18, width: 18, color: const Color(0xFFFFC107)),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        Flexible(
          child: Text(
            '${'you_saved'.tr} ${PriceConverter.convertPrice(proSavings)} ${'with_pro'.tr}',
            textAlign: TextAlign.center,
            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: Colors.deepPurpleAccent),
          ),
        ),
      ]),
    );
  }
}