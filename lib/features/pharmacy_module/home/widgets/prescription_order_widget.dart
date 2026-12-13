import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/components/upload_prescription_full_screen_bottom_sheet.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/screen/prescription_order_list_screen.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class PrescriptionOrderWidget extends StatelessWidget {
  final int reviewCount;
  const PrescriptionOrderWidget({super.key, required this.reviewCount});

  void _openPrescriptionUpload(BuildContext context) {
    if(AuthHelper.isLoggedIn()) {
      UploadPrescriptionBottomSheet.show(context);
    } else {
      Get.toNamed(RouteHelper.getSignInRoute(RouteHelper.main));
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color titleColor = Colors.blue.shade800;
    final Color accentColor = Colors.blue.shade600;

    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(Dimensions.radiusExtraLarge)),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.blueAccent.withAlpha(5), Colors.blueAccent.withAlpha(35)],
        ),
      ),
      child: Column(children: [
        InkWell(
          onTap: () => _openPrescriptionUpload(context),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(child: Text(
                    'prescription_order'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: titleColor),
                  )),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Container(
                    padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                    decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
                    child: Icon(Icons.arrow_forward_rounded, size: 18, color: accentColor),
                  ),
                ]),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                Text(
                  'easy_upload_verify_and_place_order'.tr, maxLines: 2, overflow: TextOverflow.ellipsis,
                  style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: accentColor),
                ),
              ]),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Image.asset(Images.prescriptionLogo, height: 60, width: 60),
          ]),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),

        if(reviewCount > 0 && AuthHelper.isLoggedIn()) ...[
          Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            ),
            child: Row(children: [
              Container(
                height: 36, width: 36,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: Colors.amber.withAlpha(60),
                  borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                ),
                child: Text('$reviewCount', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
              ),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Expanded(child: Text(
                'prescription_under_review'.tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
              )),
              InkWell(
                onTap: PrescriptionOrderListScreen.show,
                child: Row(children: [
                  Text('view'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: accentColor)),
                  Icon(Icons.chevron_right_rounded, size: 20, color: accentColor),
                  const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                ]),
              ),
            ]),
          ),
        ],
      ]),
    );
  }
}

// SUMMARY
// Prescription order card on the pharmacy home. Shows the title, the upload-and-verify hint and the logo, and opens
// the upload sheet, or sends a guest to sign in. A row shows how many prescriptions are
// under review when there are any, whose View opens the customer's prescription request list.
