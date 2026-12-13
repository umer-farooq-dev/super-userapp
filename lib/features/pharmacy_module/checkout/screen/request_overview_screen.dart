import 'package:sixam_mart/features/pharmacy_module/checkout/pharmacy_checkout.dart';

class RequestOverviewScreen extends StatelessWidget {
  const RequestOverviewScreen({super.key});

  static void show() {
    Get.find<PharmacyCheckoutController>().initPrescriptionRequest();
    // GetX loses track of the route after a plain modal sheet closes on this screen, and would then skip this push as a duplicate.
    Get.to(() => const RequestOverviewScreen(), preventDuplicates: false);
  }

  Future<void> _editDeliveryAddress(CheckoutController checkoutController) async {
    // This sheet edits the address and the area or ZIP pick together.
    if(checkoutController.isCoverageBasedDelivery) {
      showDeliveryAddressCoverageSheet();
      return;
    }
    await openCheckoutLocationPicker(checkoutController, initialSearchText: checkoutController.address?.address ?? '');
    // A new address can sit in another zone, which has its own area list.
    await Get.find<PharmacyCheckoutController>().getPrescriptionCoverageList();
  }

  Future<void> _submitRequest(BuildContext context, CheckoutController checkoutController) async {
    if(checkoutController.isCoverageSelectionMissing) {
      showCustomSnackBar(checkoutController.isZipCodeWiseDelivery ? 'please_select_zip_code'.tr : 'please_select_area'.tr);
      showDeliveryAddressCoverageSheet();
      return;
    }
    final bool isSent = await Get.find<PharmacyCheckoutController>().sendPrescriptionRequest();
    if(!isSent) {
      return;
    }
    showCustomSnackBar('prescription_request_submitted_successfully'.tr, isError: false);
    if(context.mounted) {
      // Closes this screen and the upload sheet underneath it, back to where the request started.
      Navigator.of(context)..pop()..pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: CustomAppBar(title: 'request_overview'.tr),
      body: GetBuilder<CheckoutController>(builder: (checkoutController) {
        final bool isDelivery = checkoutController.orderType == 'delivery';
        final bool homeDeliveryEnabled = Get.find<SplashController>().configModel?.homeDeliveryStatus == 1;
        final bool takeAwayEnabled = Get.find<SplashController>().configModel?.takeawayStatus == 1;
        final List<(String, String)> typeOptions = [
          if(homeDeliveryEnabled) ('delivery', 'home_delivery'.tr),
          if(takeAwayEnabled) ('take_away', 'take_away'.tr),
        ];
        return Column(children: [
          Expanded(child: SingleChildScrollView(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(children: [
              _OverviewCard(children: [
                if(typeOptions.isNotEmpty) ...[
                  Text('delivery_type'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                  const SizedBox(height: Dimensions.paddingSizeDefault),
                  PharmacyRadioSegment<String>(
                    options: typeOptions,
                    selected: checkoutController.orderType,
                    onSelect: (String type) => checkoutController.setOrderType(type),
                  ),
                ],

                if(isDelivery) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
                    child: Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
                  ),
                  RichText(text: TextSpan(children: [
                    TextSpan(text: 'instant_delivery'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: Theme.of(context).textTheme.bodyLarge?.color)),
                    TextSpan(text: ' (${'standard'.tr})', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).textTheme.bodyLarge?.color)),
                  ])),
                  const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                  Text(
                    'instant_delivery_description'.tr,
                    style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
                  ),
                ],
              ]),
              const SizedBox(height: Dimensions.paddingSizeDefault),

              _OverviewCard(children: [
                Text(isDelivery ? 'delivery_address'.tr : 'contact_information'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                const SizedBox(height: Dimensions.paddingSizeLarge),

                if(isDelivery) ...[
                  _InfoRow(
                    icon: Icons.location_on_outlined,
                    title: 'current_location'.tr,
                    subtitle: checkoutController.address?.address ?? checkoutController.contactPersonAddressController.text,
                    footer: checkoutController.needCoverageAreaSelection
                        ? PharmacyCoverageLine(selectedCoverage: checkoutController.selectedCoverageOption) : null,
                    onEdit: () => _editDeliveryAddress(checkoutController),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),
                ],

                _InfoRow(
                  icon: Icons.person_outline,
                  title: checkoutController.contactPersonNameController.text,
                  subtitle: '${checkoutController.countryDialCode ?? ''} ${checkoutController.contactPersonNumberController.text}',
                  onEdit: () => AddressInfoBottomSheet.open(context, checkoutController: checkoutController, isGuest: false),
                ),
              ]),
              const SizedBox(height: Dimensions.paddingSizeDefault),

              _OverviewCard(children: [
                UploadedPrescriptionSection(onView: () => PharmacyFullScreenBottomSheet.show(
                  context, UploadedPrescriptionBottomSheet.files(files: Get.find<PharmacyCheckoutController>().pickedPrescriptions),
                )),
              ]),
            ]),
          )),

          Container(
            color: Theme.of(context).cardColor,
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: SafeArea(
              top: false,
              child: GetBuilder<PharmacyCheckoutController>(builder: (pharmacyCheckoutController) => CustomButton(
                buttonText: 'submit_request'.tr, isLoading: pharmacyCheckoutController.isLoading,
                onPressed: () => _submitRequest(context, checkoutController),
              )),
            ),
          ),
        ]);
      }),
    );
  }
}

class _OverviewCard extends StatelessWidget {
  final List<Widget> children;
  const _OverviewCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? footer;
  final VoidCallback onEdit;
  const _InfoRow({required this.icon, required this.title, required this.subtitle, this.footer, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        height: 32, width: 32,
        decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
        child: Icon(icon, size: 16, color: Theme.of(context).disabledColor),
      ),
      const SizedBox(width: Dimensions.paddingSizeDefault),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
        const SizedBox(height: 2),
        Text(subtitle, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: Theme.of(context).disabledColor)),
        if(footer != null) ...[
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          footer!,
        ],
      ])),
      const SizedBox(width: Dimensions.paddingSizeSmall),
      InkWell(
        onTap: onEdit,
        customBorder: const CircleBorder(),
        child: Padding(
          padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
          child: Icon(Icons.edit_outlined, size: 22, color: Colors.blue.shade600),
        ),
      ),
    ]);
  }
}

// SUMMARY
// Request overview for a prescription order. Lets the customer choose home delivery or
// take away, whichever the business settings allow, check and edit the delivery address, area or ZIP and contact, and view the
// uploaded prescriptions, then sends the request to the zone's pharmacies.
