import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sixam_mart/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/search/widgets/voice_search_bottom_sheet.dart';
import 'package:sixam_mart/util/dimensions.dart';

class VoicePermissionHandler {

  static Future<bool> requestMicrophonePermission() async {
    final status = await Permission.microphone.status;

    if (status.isGranted) {
      return true;
    }

    if (status.isDenied) {
      final result = await Permission.microphone.request();
      return result.isGranted;
    }

    if (status.isPermanentlyDenied) {
      _showPermissionDeniedDialog();
      return false;
    }

    if (status.isRestricted) {
      showCustomSnackBar('microphone_restricted'.tr);
      return false;
    }

    return false;
  }

  static void _showPermissionDeniedDialog() {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        ),
        child: SizedBox(
          width: 500,
          child: Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeExtraLarge),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Get.theme.colorScheme.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.mic_off_rounded,
                    size: 48,
                    color: Get.theme.colorScheme.error,
                  ),
                ),
                const SizedBox(height: Dimensions.paddingSizeLarge),

                Text(
                  'microphone_permission_required'.tr,
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeExtremeLarge,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),

                Text(
                  GetPlatform.isWeb ? 'microphone_permission_message_web'.tr : 'microphone_permission_message'.tr,
                  style: TextStyle(
                    fontSize: Dimensions.fontSizeDefault,
                    color: Get.theme.hintColor,
                    height: 1.5,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: Dimensions.paddingSizeExtraLarge),

                GetPlatform.isWeb ? SizedBox(
                  width: 100,
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(
                        color: Get.theme.disabledColor.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Text('cancel'.tr),
                  ),
                ) : Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Get.back(),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          side: BorderSide(
                            color: Get.theme.disabledColor.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text('cancel'.tr),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () {
                          Get.back();
                          openAppSettings();
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          backgroundColor: Get.theme.colorScheme.primary,
                          foregroundColor: Colors.white,
                          elevation: 0,
                        ),
                        child: Text(
                          'open_settings'.tr,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
      barrierDismissible: false,
    );
  }

  static Future<void> openVoiceSearch({required BuildContext context, required TextEditingController searchTextEditingController, required bool isDesktop}) async {
    final hasPermission = await requestMicrophonePermission();

    if (!hasPermission) {
      return;
    }

    if (isDesktop) {
      Get.dialog(
        Dialog(
          child: VoiceSearchBottomSheet(
            searchTextEditingController: searchTextEditingController,
          ),
        ),
      );
    } else {
      showCustomBottomSheet(
        child: VoiceSearchBottomSheet(
          searchTextEditingController: searchTextEditingController,
        ),
      );
    }
  }
}