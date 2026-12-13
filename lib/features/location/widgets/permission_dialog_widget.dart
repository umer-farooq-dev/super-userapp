import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';

class PermissionDialogWidget extends StatelessWidget {
  const PermissionDialogWidget({super.key, this.isLocationServiceOff = false});

  final bool isLocationServiceOff;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
      insetPadding: const EdgeInsets.all(Dimensions.paddingSizeExtremeLarge),
      clipBehavior: Clip.antiAliasWithSaveLayer,
      child: Padding(
        padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
        child: SizedBox(
          width: 500,
          child: Column(mainAxisSize: MainAxisSize.min, children: [

            Icon(Icons.add_location_alt_rounded, color: Theme.of(context).primaryColor, size: 100),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            ResponsiveHelper.isMobile(context) ? Text(
              isLocationServiceOff
                  ? 'your_device_location_is_off_please_turn_it_on_to_use_your_current_location'.tr
                  : 'you_denied_location_permission'.tr,
              textAlign: TextAlign.center,
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
            ) : Text(
              'please_enable_location_permission_from_browser_settings'.tr, textAlign: TextAlign.center,
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            Row(children: [
              Expanded(
                child: TextButton(
                  style: TextButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusSmall), side: BorderSide(width: 2, color: Theme.of(context).primaryColor)),
                    minimumSize: const Size(1, 50),
                  ),
                  child: Text('close'.tr),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              ResponsiveHelper.isMobile(context) ? Expanded(child: CustomButton(buttonText: 'settings'.tr, onPressed: () async {
                await (isLocationServiceOff ? Geolocator.openLocationSettings() : Geolocator.openAppSettings());
                Get.back();
              })) : const SizedBox(),
            ]),

          ]),
        ),
      ),
    );
  }
}

// SUMMARY
// Dialog shown when the app cannot read the device location. Explains either that location
// permission was denied forever or that the device location switch is off, and offers a
// Settings button that opens the matching system screen.
