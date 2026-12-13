import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pin_code_fields/pin_code_fields.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/success_bottom_sheet_widget.dart';
import 'package:sixam_mart/features/auth/controllers/store_registration_controller.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class VendorRegistrationOtpBottomSheet extends StatefulWidget {
  final String phone;
  final Map<String, String> registrationData;
  const VendorRegistrationOtpBottomSheet({super.key, required this.phone, required this.registrationData});

  @override
  State<VendorRegistrationOtpBottomSheet> createState() => _VendorRegistrationOtpBottomSheetState();
}

class _VendorRegistrationOtpBottomSheetState extends State<VendorRegistrationOtpBottomSheet> {
  static const int _codeLength = 6;
  static const int _codeValidSeconds = 120;

  final PinInputController _pinController = PinInputController();
  String _code = '';
  Timer? _timer;
  int _seconds = 0;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pinController.dispose();
    super.dispose();
  }

  void _startTimer() {
    _seconds = _codeValidSeconds;
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if(!mounted) {
        timer.cancel();
        return;
      }
      _seconds--;
      if(_seconds == 0) {
        timer.cancel();
      }
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final Color primary = theme.primaryColor;
    final Color bodyColor = theme.textTheme.bodyLarge?.color ?? Colors.black;

    return Container(
      width: double.infinity,
      // Get.bottomSheet already lifts the sheet above the keyboard.
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: SafeArea(child: Padding(
        padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, Dimensions.paddingSizeSmall, Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.center, children: [

          Stack(alignment: Alignment.center, children: [
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(color: theme.disabledColor.withAlpha(90), borderRadius: BorderRadius.circular(2)),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () => Get.back(),
                customBorder: const CircleBorder(),
                child: Container(
                  width: 32, height: 32,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: theme.disabledColor.withAlpha(40)),
                  child: Icon(Icons.close, size: 18, color: theme.iconTheme.color),
                ),
              ),
            ),
          ]),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          Container(
            width: 64, height: 64,
            decoration: BoxDecoration(shape: BoxShape.circle, color: primary.withValues(alpha: 0.1)),
            child: Icon(Icons.sms_outlined, size: 30, color: primary),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          Text(
            'check_phone_to_otp_verification'.tr, textAlign: TextAlign.center,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          Text.rich(
            textAlign: TextAlign.center,
            TextSpan(style: robotoRegular.copyWith(color: theme.hintColor, height: 1.5), children: [
              TextSpan(text: 'we_have_sent_a_verification_code_to'.tr),
              TextSpan(text: _maskedPhone(), style: robotoMedium.copyWith(color: bodyColor)),
            ]),
          ),
          const SizedBox(height: Dimensions.paddingSizeExtraLarge),

          LayoutBuilder(builder: (context, constraints) {
            const double spacing = 8;
            final double cellWidth = ((constraints.maxWidth - spacing * (_codeLength - 1)) / _codeLength).clamp(38.0, 52.0);
            return MaterialPinField(
              length: _codeLength,
              pinController: _pinController,
              autoFocus: true,
              keyboardType: TextInputType.number,
              mainAxisAlignment: MainAxisAlignment.center,
              theme: MaterialPinTheme(
                shape: MaterialPinShape.outlined,
                cellSize: Size(cellWidth, 56),
                spacing: spacing,
                borderWidth: 1,
                focusedBorderWidth: 1.5,
                errorBorderWidth: 1,
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                focusedBorderColor: primary,
                fillColor: theme.cardColor,
                focusedFillColor: primary.withValues(alpha: 0.04),
                filledFillColor: theme.cardColor,
                borderColor: theme.disabledColor.withValues(alpha: 0.5),
                filledBorderColor: primary,
              ),
              onChanged: (String value) => setState(() => _code = value),
            );
          }),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          SizedBox(
            height: 40,
            child: _seconds < 1
              ? Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text('did_not_receive_the_code'.tr, style: robotoRegular.copyWith(color: theme.hintColor)),
                  TextButton(onPressed: _resendOtp, child: Text('resent_it'.tr)),
                ])
              : Center(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
                  decoration: BoxDecoration(color: theme.disabledColor.withAlpha(30), borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge)),
                  child: Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.timer_outlined, size: 16, color: theme.hintColor),
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                    Text('${'and_your_otp_will_be_expired_within'.tr} '.trim(), style: robotoRegular.copyWith(color: theme.hintColor, fontSize: Dimensions.fontSizeSmall)),
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                    Text(_remainingTime(), style: robotoBold.copyWith(color: primary, fontSize: Dimensions.fontSizeSmall)),
                  ]),
                )),
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),

          GetBuilder<StoreRegistrationController>(builder: (storeRegController) {
            return CustomButton(
              buttonText: 'verify'.tr,
              isLoading: storeRegController.isLoading,
              onPressed: _code.length < _codeLength ? null : () => _verify(storeRegController),
            );
          }),
        ]),
      )),
    );
  }

  String _remainingTime() {
    final int minutes = _seconds ~/ 60;
    final int seconds = _seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String _maskedPhone() {
    final String phone = widget.phone;
    if(phone.length < 8) {
      return phone;
    }
    return '${phone.substring(0, 6)}${'*' * (phone.length - 8)}${phone.substring(phone.length - 2)}';
  }

  void _resendOtp() {
    Get.find<StoreRegistrationController>().sendVendorRegistrationOtp(widget.registrationData).then((bool isSent) {
      if(isSent && mounted) {
        _startTimer();
        showCustomSnackBar('resend_code_successful'.tr, isError: false);
      }
    });
  }

  void _verify(StoreRegistrationController storeRegController) {
    FocusManager.instance.primaryFocus?.unfocus();
    storeRegController.registerVendor(widget.registrationData, _code).then((ResponseModel response) {
      // The sheet may have been closed while the request was in flight.
      if(!mounted) {
        return;
      }
      if(!response.isSuccess) {
        _pinController.triggerError();
        return;
      }
      Get.back();
      Get.bottomSheet(
        SuccessBottomSheetWidget(
          title: 'registration_submitted_successfully'.tr,
          subtitle: 'your_vendor_registration_was_submitted_check_your_email'.trParams({'appName': AppConstants.appName}),
          onClose: () => Get.offAllNamed(RouteHelper.getMainRoute('menu')),
        ),
        isScrollControlled: true, isDismissible: false, enableDrag: false,
      );
    });
  }
}

// SUMMARY
// Vendor sign-up code sheet. Takes the 6-digit code sent to the masked phone, counts down its
// 2-minute validity, offers a resend once it runs out, creates the account with it, and swaps itself
// for the success sheet that leads to profile.
