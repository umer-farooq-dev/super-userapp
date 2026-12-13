import 'package:sixam_mart/features/pharmacy_module/checkout/pharmacy_checkout.dart';

part '../widgets/billing_summary_section.dart';
part '../widgets/order_details_section.dart';

class PharmacyCheckoutScreen extends StatefulWidget {
  final PharmacyCheckoutSource? source;
  const PharmacyCheckoutScreen({super.key, this.source});

  @override
  PharmacyCheckoutScreenState createState() => PharmacyCheckoutScreenState();
}

class PharmacyCheckoutScreenState extends State<PharmacyCheckoutScreen> {
  final ScrollController _scrollController = ScrollController();
  final JustTheController _timeSlotTooltipController = JustTheController();
  final JustTheController _dmTipsTooltipController = JustTheController();
  final TextEditingController _guestNameController = TextEditingController();
  final TextEditingController _guestNumberController = TextEditingController();
  final TextEditingController _guestEmailController = TextEditingController();
  final TextEditingController _guestPasswordController = TextEditingController();
  final TextEditingController _guestConfirmPasswordController = TextEditingController();
  final FocusNode _guestNumberNode = FocusNode();
  final FocusNode _guestEmailNode = FocusNode();
  final FocusNode _guestPasswordNode = FocusNode();
  final FocusNode _guestConfirmPasswordNode = FocusNode();

  PharmacyCheckoutController get _pharmacyCheckoutController => Get.find<PharmacyCheckoutController>();

  @override
  void initState() {
    super.initState();
    _pharmacyCheckoutController.initCheckout(widget.source);
    WidgetsBinding.instance.addPostFrameCallback((_) => _pharmacyCheckoutController.leaveWhenWebAddressMissing());
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _guestNameController.dispose();
    _guestNumberController.dispose();
    _guestEmailController.dispose();
    _guestPasswordController.dispose();
    _guestConfirmPasswordController.dispose();
    _guestNumberNode.dispose();
    _guestEmailNode.dispose();
    _guestPasswordNode.dispose();
    _guestConfirmPasswordNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool canCheckout = AuthHelper.isLoggedIn() || (AuthHelper.isGuestLoggedIn()
     && Get.find<SplashController>().configModel!.guestCheckoutStatus!);

    return Scaffold(
      appBar: CustomAppBar(title: 'checkout'.tr),
      endDrawer: const MenuDrawer(), endDrawerEnableOpenDragGesture: false,
      body: canCheckout ? GetBuilder<CheckoutController>(builder: (checkoutController) {
        return GetBuilder<CouponController>(builder: (couponController) {
          return GetBuilder<ProController>(builder: (_) {
            if(checkoutController.distance == null || checkoutController.store == null) {
              return const PharmacyCheckoutScreenShimmerView();
            }
            final PharmacyCheckoutBill bill = _pharmacyCheckoutController.prepareBill();
            _pharmacyCheckoutController.syncAfterBuild(bill);
            final Widget placeOrderButton = _placeOrderButton(checkoutController, bill);

            return Column(children: [
              if(ResponsiveHelper.isDesktop(context))
                Container(
                  height: 64,
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.10),
                  child: Center(child: Text('checkout'.tr, style: robotoMedium)),
                ),

              Expanded(child: SingleChildScrollView(
                controller: _scrollController,
                child: FooterView(child: SizedBox(
                  width: Dimensions.webMaxWidth,
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    _OrderDetailsSection(
                      checkoutController: checkoutController, deliveryCharge: bill.deliveryCharge, subTotal: bill.subTotal,
                      discount: bill.discount, total: bill.total, isCashOnDeliveryActive: bill.isCashOnDeliveryActive,
                      isDigitalPaymentActive: bill.isDigitalPaymentActive, isWalletActive: bill.isWalletActive,
                      isOfflinePaymentActive: bill.isOfflinePaymentActive, dmTipsTooltipController: _dmTipsTooltipController,
                      orderSection: _orderSection(checkoutController, bill),
                    ),

                    _BillingSummarySection(
                      checkoutController: checkoutController, total: bill.total, module: Get.find<SplashController>().configModel!.moduleConfig!.module!,
                      subTotal: bill.subTotal, discount: bill.discount, bundleSaving: bill.bundleSaving, couponController: couponController,
                      taxIncluded: checkoutController.taxIncluded == 1, tax: bill.tax, deliveryCharge: bill.deliveryCharge,
                      checkoutButton: placeOrderButton, referralDiscount: bill.referralDiscount, proDiscount: bill.proDiscount,
                      proDeliveryDiscount: bill.proDeliveryDiscount, saverDeliveryAdjustment: bill.saverDeliveryAdjustment,
                      deliveryChargeForView: bill.deliveryChargeForView, extraChargeForToolTip: bill.extraChargeForToolTip,
                      extraPackagingCharge: bill.extraPackagingCharge,
                    ),
                  ]),
                )),
              )),

              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor
                ),
                child: Column(children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeLarge, vertical: Dimensions.paddingSizeExtraSmall),
                    child: Row(children: [
                      Text(
                        checkoutController.isPartialPay ? 'due_payment'.tr : 'total_amount'.tr,
                        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).primaryColor),
                      ),
                      if(checkoutController.taxIncluded == 1 && (checkoutController.orderTax ?? 0) > 0)
                        Text(' ${'vat_tax_inc'.tr}', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeExtraSmall)),
                      const Expanded(child: SizedBox()),
                      PriceConverter.convertAnimationPrice(
                        checkoutController.viewTotalPrice,
                        textStyle: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).primaryColor),
                      ),
                    ]),
                  ),
                  placeOrderButton,
                ]),
              ),
            ]);
          });
        });
      }) : NotLoggedInScreen(callBack: (_) {
        _pharmacyCheckoutController.initCheckout(widget.source);
        setState(() {});
      }),
    );
  }

  Widget _orderSection(CheckoutController checkoutController, PharmacyCheckoutBill bill) {
    final PrescriptionCheckoutSource? prescription = _pharmacyCheckoutController.prescriptionSource;
    if(prescription != null) {
      return PharmacyPrescriptionInfoSection(request: prescription.request, response: prescription.response, checkoutController: checkoutController);
    }
    final Widget orderSetup = PharmacyOrderSetupSection(
      checkoutController: checkoutController, showOrderType: _pharmacyCheckoutController.showOrderType,
      charge: bill.originalDeliveryCharge, deliveryCharge: bill.deliveryCharge, total: bill.total,
      address: _pharmacyCheckoutController.deliverableAddresses(checkoutController.store),
      tomorrowClosed: bill.tomorrowClosed, todayClosed: bill.todayClosed, module: Get.find<SplashController>().configModel!.moduleConfig!.module,
      proFreeDelivery: bill.proFreeDelivery, tooltipController2: _timeSlotTooltipController,
      guestNameTextEditingController: _guestNameController, guestNumberTextEditingController: _guestNumberController,
      guestNumberNode: _guestNumberNode, guestEmailController: _guestEmailController, guestEmailNode: _guestEmailNode,
      guestPasswordController: _guestPasswordController, guestConfirmPasswordController: _guestConfirmPasswordController,
      guestPasswordNode: _guestPasswordNode, guestConfirmPasswordNode: _guestConfirmPasswordNode,
    );
    if(!_pharmacyCheckoutController.needsPrescriptionUpload) {
      return orderSetup;
    }
    return Column(children: [
      orderSetup,
      const PharmacyCustomCardCheckout(
        padding: EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: PharmacyCartPrescriptionSection(),
      ),
      const SizedBox(height: Dimensions.paddingSizeLarge),
    ]);
  }

  Widget _placeOrderButton(CheckoutController checkoutController, PharmacyCheckoutBill bill) {
    final bool isDeliveryFeeNotReady = checkoutController.orderType != 'take_away'
        && (checkoutController.distance == null || checkoutController.distance == -1);
    final bool canPlace = checkoutController.acceptTerms && !isDeliveryFeeNotReady && !checkoutController.summaryLoading;

    return Container(
      width: Dimensions.webMaxWidth,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall, horizontal: Dimensions.paddingSizeLarge),
      child: SafeArea(child: CustomButton(
        isLoading: checkoutController.isLoading,
        buttonText: 'place_order'.tr,
        onPressed: canPlace ? () => _onPlaceOrder(bill) : null,
      )),
    );
  }

  Future<void> _onPlaceOrder(PharmacyCheckoutBill bill) async {
    final PharmacyOrderAction action = await _pharmacyCheckoutController.placeOrder(
      bill: bill, guestName: _guestNameController.text, guestNumber: _guestNumberController.text,
      guestEmail: _guestEmailController.text, guestPassword: _guestPasswordController.text,
      guestConfirmPassword: _guestConfirmPasswordController.text,
    );
    switch(action) {
      case PharmacyOrderAction.chooseCoverage:
        showPharmacyDeliveryAddressCoverageSheet();
      case PharmacyOrderAction.choosePaymentMethod:
        _openPaymentMethodSheet(bill);
      case PharmacyOrderAction.handled:
        break;
    }
  }

  void _openPaymentMethodSheet(PharmacyCheckoutBill bill) {
    final Widget sheet = PharmacyPaymentMethodBottomSheet(
      isCashOnDeliveryActive: bill.isCashOnDeliveryActive, isDigitalPaymentActive: bill.isDigitalPaymentActive,
      totalPrice: bill.total, isOfflinePaymentActive: bill.isOfflinePaymentActive,
    );
    if(ResponsiveHelper.isDesktop(context)) {
      Get.dialog(Dialog(backgroundColor: Colors.transparent, child: sheet));
    } else {
      Get.bottomSheet(sheet, backgroundColor: Colors.transparent, isScrollControlled: true, useRootNavigator: true);
    }
  }
}

// SUMMARY
// Checkout screen for the pharmacy module, for both its flows. Lays out the flow's own order section
// (cart setup with a prescription upload when an item needs one, or prescription delivery info), the shared tips, payment, coupon and bill, and the total
// with Place Order; everything it shows and does comes from PharmacyCheckoutController.
