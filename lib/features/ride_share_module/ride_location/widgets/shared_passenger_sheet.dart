import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class SharedPassengerSheet extends StatelessWidget {
  const SharedPassengerSheet._({required this.passengerName, required this.passengerImage, required this.title, required this.message});

  final String passengerName;
  final String passengerImage;
  final String title;
  final String message;

  static Future<void> showJoined(String passengerName, String passengerImage) {
    return _open(SharedPassengerSheet._(
      passengerName: passengerName,
      passengerImage: passengerImage,
      title: 'passenger_joined'.tr,
      message: 'has_joined_your_trip_your_ride_is_now_being_shared_with_another_passenger'.tr,
    ));
  }

  static Future<void> showCancelled(String passengerName, String passengerImage) {
    return _open(SharedPassengerSheet._(
      passengerName: passengerName,
      passengerImage: passengerImage,
      title: 'shared_passenger_cancelled'.tr,
      message: 'has_cancelled_the_trip_your_trip_will_continue_while_we_look_for_another_passenger'.tr,
    ));
  }

  static Future<void> showLeftBeforeSharing(String passengerName, String passengerImage) {
    return _open(SharedPassengerSheet._(
      passengerName: passengerName,
      passengerImage: passengerImage,
      title: 'shared_passenger_cancelled'.tr,
      message: 'has_left_before_the_trip_was_shared_your_regular_fare_applies_if_no_other_passenger_joins'.tr,
    ));
  }

  static Future<void> _open(SharedPassengerSheet sheet) {
    return Get.bottomSheet(
      sheet,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      barrierColor: Colors.black.withValues(alpha: 0.45),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(top: false, child: Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [

        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          child: Align(alignment: AlignmentDirectional.centerEnd, child: InkWell(
            onTap: () => Get.back(),
            customBorder: const CircleBorder(),
            child: Container(
              width: 28, height: 28,
              decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, shape: BoxShape.circle),
              child: Icon(Icons.close, size: 16, color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
          )),
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge),
          child: Column(children: [
            Container(
              width: 60, height: 60,
              decoration: const BoxDecoration(shape: BoxShape.circle),
              clipBehavior: Clip.antiAlias,
              child: CustomImage(image: passengerImage, height: 60, width: 60, cacheWidth: ImageCacheHelper.pixels(context, 60)),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraLarge),
              child: Column(children: [
                Text(title, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, height: 1.1, letterSpacing: -0.9)),
                const SizedBox(height: Dimensions.paddingSizeSmall),

                Text.rich(
                  TextSpan(
                    style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, height: 1.2, letterSpacing: -0.36, color: Theme.of(context).disabledColor),
                    children: [
                      TextSpan(text: passengerName, style: robotoSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color)),
                      TextSpan(text: ' $message'),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: Dimensions.paddingSizeExtremeLarge),

        Padding(
          padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, Dimensions.paddingSizeDefault, Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge),
          child: CustomButton(
            width: 163,
            height: 40,
            buttonText: 'got_it'.tr,
            radius: Dimensions.radiusMedium,
            fontSize: Dimensions.fontSizeDefault,
            onPressed: () => Get.back(),
          ),
        ),
      ]),
    ));
  }
}
