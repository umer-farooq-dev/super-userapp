import 'dart:io';

import 'package:country_code_picker/country_code_picker.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/confirmation_dialog.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_asset_image_widget.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/custom_text_field.dart';
import 'package:sixam_mart/common/widgets/menu_drawer.dart';
import 'package:sixam_mart/common/widgets/text_field_title.dart';
import 'package:sixam_mart/features/auth/controllers/store_registration_controller.dart';
import 'package:sixam_mart/features/auth/widgets/pass_view_widget.dart';
import 'package:sixam_mart/features/auth/widgets/select_location_view_widget.dart';
import 'package:sixam_mart/features/auth/widgets/vendor_registration_otp_bottom_sheet.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/helper/validate_check.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class VendorRegistrationScreen extends StatefulWidget {
  const VendorRegistrationScreen({super.key});

  @override
  State<VendorRegistrationScreen> createState() => _VendorRegistrationScreenState();
}

class _VendorRegistrationScreenState extends State<VendorRegistrationScreen> {

  final TextEditingController _businessNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final FocusNode _businessNameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _addressFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passwordFocus = FocusNode();
  final FocusNode _confirmPasswordFocus = FocusNode();

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TapGestureRecognizer _privacyPolicyRecognizer = TapGestureRecognizer()..onTap = () => Get.toNamed(RouteHelper.privacyPolicy);
  final TapGestureRecognizer _termsRecognizer = TapGestureRecognizer()..onTap = () => Get.toNamed(RouteHelper.termsAndCondition);
  final TapGestureRecognizer _refundPolicyRecognizer = TapGestureRecognizer()..onTap = () => Get.toNamed(RouteHelper.refundPolicy);
  String? _countryDialCode;

  @override
  void initState() {
    super.initState();
    _countryDialCode = CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).dialCode;
    final StoreRegistrationController storeRegController = Get.find<StoreRegistrationController>();
    storeRegController.getZoneList(resetAddress: true);
    storeRegController.clearPickupZone();
    storeRegController.setZoneIndex(-1, canUpdate: false);
    storeRegController.validPassCheck('', isUpdate: false);
    if(storeRegController.showPassView) {
      storeRegController.showHidePass(isUpdate: false);
    }
  }

  @override
  void dispose() {
    _businessNameController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _businessNameFocus.dispose();
    _phoneFocus.dispose();
    _addressFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    _privacyPolicyRecognizer.dispose();
    _termsRecognizer.dispose();
    _refundPolicyRecognizer.dispose();
    // The controller outlives this screen, so drop the picked photo with it.
    Get.find<StoreRegistrationController>().pickImage(false, true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if(!didPop) {
          await _showBackPressedDialogue('your_registration_not_setup_yet'.tr);
        }
      },
      child: Scaffold(
        appBar: CustomAppBar(title: 'vendor_registration'.tr, onBackPressed: () => _showBackPressedDialogue('your_registration_not_setup_yet'.tr)),
        endDrawer: const MenuDrawer(), endDrawerEnableOpenDragGesture: false,
        body: SafeArea(child: GetBuilder<StoreRegistrationController>(builder: (storeRegController) {

          if(storeRegController.storeAddress != null) {
            _addressController.text = storeRegController.storeAddress.toString();
          }

          return Column(children: [

            Expanded(child: SingleChildScrollView(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              child: Center(child: SizedBox(width: Dimensions.webMaxWidth, child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(children: [

                  const CustomAssetImageWidget(Images.vendorRegisterIcon, height: 70),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  Text(
                    '${'register_your_business_with'.tr} ${AppConstants.appName}',
                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge), textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),

                  Text(
                    'register_easily_showcase_your_items_service_and_you_can_start_reaching_new_customers'.tr,
                    style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor), textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  _SectionCard(title: 'general_info'.tr, children: [

                    _TitledField(title: 'owner_full_name'.tr, field: CustomTextField(
                      titleText: 'ex_jhon_doe'.tr,
                      showLabelText: false,
                      controller: _businessNameController,
                      focusNode: _businessNameFocus,
                      nextFocus: _emailFocus,
                      inputType: TextInputType.name,
                      capitalization: TextCapitalization.words,
                      validator: (value) => ValidateCheck.validateEmptyText(value, 'vendor_name_field_is_required'.tr),
                    )),

                    _TitledField(title: 'email'.tr, field: CustomTextField(
                      titleText: 'example_demo_com'.tr,
                      showLabelText: false,
                      controller: _emailController,
                      focusNode: _emailFocus,
                      nextFocus: _phoneFocus,
                      inputType: TextInputType.emailAddress,
                      validator: (value) => ValidateCheck.validateEmail(value),
                    )),

                    _TitledField(title: 'phone_number'.tr, field: CustomTextField(
                      titleText: 'type_your_number'.tr,
                      showLabelText: false,
                      controller: _phoneController,
                      focusNode: _phoneFocus,
                      nextFocus: _passwordFocus,
                      inputType: TextInputType.phone,
                      isPhone: true,
                      onCountryChanged: (CountryCode countryCode) {
                        _countryDialCode = countryCode.dialCode;
                      },
                      countryDialCode: _countryDialCode != null ? CountryCode.fromCountryCode(Get.find<SplashController>().configModel!.country!).code
                          : Get.find<LocalizationController>().locale.countryCode,
                      validator: (value) => ValidateCheck.validateEmptyText(value, null),
                    )),

                    _TitledField(title: 'password'.tr, field: Column(children: [
                      CustomTextField(
                        titleText: '8+characters'.tr,
                        showLabelText: false,
                        controller: _passwordController,
                        focusNode: _passwordFocus,
                        nextFocus: _confirmPasswordFocus,
                        inputType: TextInputType.visiblePassword,
                        isPassword: true,
                        onChanged: (value) {
                          if(value != null && value.isNotEmpty) {
                            if(!storeRegController.showPassView) {
                              storeRegController.showHidePass();
                            }
                            storeRegController.validPassCheck(value);
                          }else if(storeRegController.showPassView) {
                            storeRegController.showHidePass();
                          }
                        },
                        validator: (value) => ValidateCheck.validatePassword(value, 'password_field_is_required'.tr),
                      ),
                      storeRegController.showPassView ? const PassViewWidget() : const SizedBox(),
                    ])),

                    _TitledField(title: 'confirm_password'.tr, field: CustomTextField(
                      titleText: 're_enter_password'.tr,
                      showLabelText: false,
                      controller: _confirmPasswordController,
                      focusNode: _confirmPasswordFocus,
                      inputType: TextInputType.visiblePassword,
                      inputAction: TextInputAction.done,
                      isPassword: true,
                      validator: (value) => ValidateCheck.validateConfirmPassword(value, _passwordController.text),
                    )),

                    Container(
                      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
                      decoration: BoxDecoration(
                        color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
                      ),
                      child: Row(children: [
                        const Icon(Icons.info_outline, size: 20),
                        const SizedBox(width: Dimensions.paddingSizeSmall),
                        Expanded(child: Text(
                          'we_will_send_an_otp_to_your_phone_for_verification_and_future_communication'.tr,
                          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
                        )),
                      ]),
                    ),
                  ]),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  _SectionCard(title: 'location_info'.tr, children: [

                    storeRegController.zoneList != null ? SelectLocationViewWidget(
                      fromView: true, forVendorRegistration: true, addressController: _addressController, addressFocus: _addressFocus,
                    ) : const Center(child: CircularProgressIndicator()),
                    const SizedBox(height: Dimensions.paddingSizeLarge),

                    _buildVendorProfilePicture(storeRegController),
                  ]),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  _buildPolicyNotice(),
                ]),
              ))),
            )),

            Container(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
              color: Theme.of(context).cardColor,
              child: Center(child: SizedBox(width: Dimensions.webMaxWidth, child: CustomButton(
                buttonText: 'verify_and_registration'.tr,
                isLoading: storeRegController.isLoading,
                onPressed: () => _saveInformation(storeRegController),
              ))),
            ),

          ]);
        })),
      ),
    );
  }

  Widget _buildPolicyNotice() {
    final bool showRefundPolicy = Get.find<SplashController>().configModel!.refundPolicyStatus == 1;
    final TextStyle textStyle = robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color);
    final TextStyle linkStyle = robotoMedium.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color, decoration: TextDecoration.underline);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ),
      child: RichText(text: TextSpan(style: textStyle, children: [
        TextSpan(text: '${'by_continuing_you_will_agree_with'.tr} '),
        TextSpan(text: 'privacy_policy'.tr, style: linkStyle, recognizer: _privacyPolicyRecognizer),
        TextSpan(text: showRefundPolicy ? ', ' : ' ${'and'.tr} '),
        TextSpan(text: 'terms_conditions'.tr, style: linkStyle, recognizer: _termsRecognizer),
        if(showRefundPolicy) ...[
          TextSpan(text: ' ${'and'.tr} '),
          TextSpan(text: 'refund_policy'.tr, style: linkStyle, recognizer: _refundPolicyRecognizer),
        ],
      ])),
    );
  }

  void _saveInformation(StoreRegistrationController storeRegController) {
    FocusManager.instance.primaryFocus?.unfocus();
    if(!_formKey.currentState!.validate()) {
      return;
    }
    if(storeRegController.pickedLogo == null) {
      showCustomSnackBar('select_vendor_profile_picture'.tr);
    }else if(storeRegController.selectedZoneIndex == -1) {
      showCustomSnackBar('please_select_zone'.tr);
    }else if(storeRegController.restaurantLocation == null) {
      showCustomSnackBar('set_vendor_location'.tr);
    }else {
      final String phone = '$_countryDialCode${_phoneController.text.trim()}';
      final Map<String, String> data = {
        'name': _businessNameController.text.trim(),
        'phone': phone,
        'zone_id': storeRegController.zoneList![storeRegController.selectedZoneIndex!].id.toString(),
        'address': _addressController.text.trim(),
        'latitude': storeRegController.restaurantLocation!.latitude.toString(),
        'longitude': storeRegController.restaurantLocation!.longitude.toString(),
        'email': _emailController.text.trim(),
        'password': _passwordController.text.trim(),
      };

      storeRegController.sendVendorRegistrationOtp(data).then((bool isSent) {
        if(!isSent || !mounted) {
          return;
        }
        Get.bottomSheet(VendorRegistrationOtpBottomSheet(phone: phone, registrationData: data), isScrollControlled: true);
      });
    }
  }

  Widget _buildVendorProfilePicture(StoreRegistrationController storeRegController) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

      Row(children: [
        Text('vendor_profile_picture'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
        Text(' (1:1)', style: robotoRegular.copyWith(color: Theme.of(context).hintColor, fontSize: Dimensions.fontSizeSmall)),
        Text(' *', style: robotoRegular.copyWith(color: Theme.of(context).colorScheme.error, fontSize: Dimensions.fontSizeDefault)),
      ]),
      const SizedBox(height: Dimensions.paddingSizeDefault),

      Align(alignment: Alignment.center, child: Stack(children: [
        Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
            child: storeRegController.pickedLogo != null ? GetPlatform.isWeb ? Image.network(
              storeRegController.pickedLogo!.path, width: 120, height: 120, fit: BoxFit.cover,
            ) : Image.file(
              File(storeRegController.pickedLogo!.path), width: 120, height: 120, fit: BoxFit.cover,
            ) : SizedBox(
              width: 120, height: 120,
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [

                Icon(CupertinoIcons.photo_camera_solid, size: 30, color: Theme.of(context).disabledColor.withValues(alpha: 0.6)),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                  child: Text(
                    'upload_vendor_profile_picture'.tr,
                    style: robotoRegular.copyWith(color: Theme.of(context).textTheme.bodyLarge?.color?.withValues(alpha: 0.7), fontSize: Dimensions.fontSizeSmall), textAlign: TextAlign.center,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall),
                  child: Text(
                    'thumbnail_image_format'.trParams({'size': '2'}),
                    style: robotoRegular.copyWith(color: Theme.of(context).disabledColor.withValues(alpha: 0.6), fontSize: Dimensions.fontSizeSmall),
                    textAlign: TextAlign.center,
                  ),
                ),

              ]),
            ),
          ),
        ),
        Positioned(
          bottom: 0, right: 0, top: 0, left: 0,
          child: InkWell(
            onTap: () => storeRegController.pickImage(true, false),
            child: DottedBorder(
              options: RoundedRectDottedBorderOptions(
                color: Theme.of(context).primaryColor,
                strokeWidth: 1,
                strokeCap: StrokeCap.butt,
                dashPattern: const [5, 5],
                padding: const EdgeInsets.all(0),
                radius: const Radius.circular(Dimensions.radiusDefault),
              ),
              child: Center(
                child: Visibility(
                  visible: storeRegController.pickedLogo != null,
                  child: Container(
                    padding: const EdgeInsets.all(25),
                    decoration: BoxDecoration(
                      border: Border.all(width: 2, color: Colors.white),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(CupertinoIcons.photo_camera_solid, color: Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ),
      ])),
    ]);
  }

  Future<void> _showBackPressedDialogue(String title) async {
    Get.dialog(ConfirmationDialog(icon: Images.support,
      title: title,
      description: 'are_you_sure_to_go_back'.tr, isLogOut: true,
      onYesPressed: () {
        Get.back();
        Get.back();
      },
    ), useSafeArea: false);
  }

}

class _SectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const _SectionCard({required this.title, required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
        const SizedBox(height: Dimensions.paddingSizeDefault),
        ...children,
      ]),
    );
  }
}

class _TitledField extends StatelessWidget {
  final String title;
  final Widget field;
  const _TitledField({required this.title, required this.field});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        TextFieldTitle(title: title, requiredMark: true),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        field,
      ]),
    );
  }
}

// SUMMARY
// Vendor sign-up screen in one scrolling page: general info (owner name, email, phone, password) and
// location info (zone, address, map pin, profile photo). Asks the server to text a code, then hands
// the form to the code sheet to finish.
