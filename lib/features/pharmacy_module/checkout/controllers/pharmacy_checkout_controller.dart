import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/api/response_parser.dart';
import 'package:sixam_mart/features/cart/domain/models/cart_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/prescription_request_body_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/saved_prescription_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/pharmacy_checkout.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/controllers/prescription_controller.dart';
import 'package:sixam_mart/helper/file_validation_helper.dart';
import 'package:sixam_mart/helper/repeat_order_dates_helper.dart';

enum PharmacyOrderAction { handled, choosePaymentMethod, chooseCoverage }

class PharmacyCheckoutController extends GetxController implements GetxService {
  final PharmacyCheckoutServiceInterface pharmacyCheckoutServiceInterface;
  PharmacyCheckoutController({required this.pharmacyCheckoutServiceInterface});

  static const int maxPrescriptionFileCount = 5;
  static const int maxPrescriptionSaveBatchCount = 5;

  List<XFile> _pickedPrescriptions = [];
  List<XFile> get pickedPrescriptions => _pickedPrescriptions;

  List<String?> _pickedPrescriptionSavedImageNames = [];
  List<String?> get pickedPrescriptionSavedImageNames =>
      _pickedPrescriptionSavedImageNames;

  List<bool> _pickedPrescriptionFromMediaLibrary = [];
  List<bool> get pickedPrescriptionFromMediaLibrary => _pickedPrescriptionFromMediaLibrary;

  List<SavedPrescriptionModel>? _savedPrescriptions;
  List<SavedPrescriptionModel>? get savedPrescriptions => _savedPrescriptions;

  bool _isSavedPrescriptionLoading = false;
  bool get isSavedPrescriptionLoading => _isSavedPrescriptionLoading;

  bool _isSavedPrescriptionDeleting = false;
  bool get isSavedPrescriptionDeleting => _isSavedPrescriptionDeleting;

  String? _savedPrescriptionErrorMessage;
  String? get savedPrescriptionErrorMessage => _savedPrescriptionErrorMessage;

  bool _isLoading = false;
  bool get isLoading => _isLoading;

  late PharmacyCheckoutSource _source;
  PharmacyCheckoutSource get source => _source;

  String? _lastRequestedSummarySignature;
  bool _cashBackShown = false;
  bool _singlePaymentChecked = false;

  CheckoutController get _checkoutController => Get.find<CheckoutController>();
  ConfigModel get _config => Get.find<SplashController>().configModel!;

  PrescriptionCheckoutSource? get prescriptionSource => _source is PrescriptionCheckoutSource ? _source as PrescriptionCheckoutSource : null;
  int? get storeId => pharmacyCheckoutServiceInterface.storeId(_source);
  List<CartModel> get prescriptionCartItems => (Get.find<SplashController>().configModel?.moduleConfig?.module?.orderAttachment ?? false)
      ? pharmacyCheckoutServiceInterface.prescriptionCartItems(_source) : const [];
  bool get needsPrescriptionUpload => prescriptionCartItems.isNotEmpty;
  bool get canOrderMonthly => pharmacyCheckoutServiceInterface.canOrderMonthly(_source);
  bool get showOrderType => AuthHelper.isLoggedIn() && canOrderMonthly && (_checkoutController.store?.repeatOrder ?? false);
  bool get isRepeatOrder => showOrderType && _checkoutController.monthlySubscribe;

  String? _repeatType;
  List<DateTime> _repeatDates = [];

  void setRepeatSchedule(String repeatType, List<DateTime> dates) {
    _repeatType = repeatType;
    _repeatDates = dates;
  }

  void prepareRepeatOrder() {
    final CheckoutController checkoutController = _checkoutController;
    // Multiple hides the delivery type, so an earlier Take Away choice must not stay active unseen.
    if(_config.homeDeliveryStatus == 1 && (checkoutController.store?.delivery ?? true)) {
      checkoutController.setOrderType('delivery', notify: false);
    }
    if(checkoutController.isPartialPay) {
      checkoutController.changePartialPayment();
    }
    checkoutController.setPaymentMethod(0);
  }

  Future<void> initCheckout(PharmacyCheckoutSource? source) async {
    // Opened without a source means opened from the pharmacy cart.
    _source = source ?? CartCheckoutSource(cartList: Get.find<CartController>().cartList);
    // No update here: the screen is still building, and it reads the emptied list when it does.
    _pickedPrescriptions = [];
    _pickedPrescriptionSavedImageNames = [];
    _pickedPrescriptionFromMediaLibrary = [];
    _lastRequestedSummarySignature = null;
    _cashBackShown = false;
    _singlePaymentChecked = false;

    final CheckoutController checkoutController = _checkoutController;
    checkoutController.resetOrderTax();
    checkoutController.initAdditionData();
    checkoutController.couponController.text = '';
    checkoutController.clearPrevData();
    checkoutController.getDmTipMostTapped();
    checkoutController.setPreferenceTimeForView('', isUpdate: false);
    checkoutController.setExchangeAmount(0);
    checkoutController.getOfflineMethodList();
    if(checkoutController.isCreateAccount) {
      checkoutController.toggleCreateAccount(willUpdate: false);
    }
    if(checkoutController.isPartialPay) {
      checkoutController.changePartialPayment(isUpdate: false);
    }

    final PrescriptionCheckoutSource? prescription = prescriptionSource;
    if(AuthHelper.isLoggedIn()) {
      await checkoutController.insertAddresses(prescription?.request.deliveryAddress ?? AddressHelper.getUserAddressFromSharedPref()!, notify: false);
      checkoutController.houseController.clear();
      checkoutController.floorController.clear();
      if(Get.find<ProfileController>().userInfoModel == null) {
        Get.find<ProfileController>().getUserInfo().then((_) {
          if(Get.find<ProfileController>().userInfoModel != null && GetPlatform.isWeb) {
            checkoutController.insertAddresses(AddressHelper.getUserAddressFromSharedPref()!, notify: false);
          }
          _loadProActiveOffer();
        });
      } else {
        _loadProActiveOffer();
      }
      if(Get.find<AddressController>().addressList == null) {
        Get.find<AddressController>().getAddressList();
      }
      Get.find<CouponController>().getCouponList(customerId: Get.find<ProfileController>().userInfoModel?.id, storeId: storeId);
    } else {
      checkoutController.setGuestAddress(AddressHelper.getUserAddressFromSharedPref(), isUpdate: false);
    }

    if(prescription != null) {
      _applyPrescriptionRequest(prescription.request);
    }
    // A prescription's order type was settled with the request, and loading the store would otherwise turn take away into delivery.
    checkoutController.initCheckoutData(storeId, orderType: prescription?.request.orderType);
    checkoutController.updateTips(PriceConverter.tipIndexFromSaved(checkoutController.getSharedPrefDmTipIndex()), notify: false);
    checkoutController.tipController.text = checkoutController.selectedTips != -1 ? AppConstants.tips[checkoutController.selectedTips] : '';
  }

  // The web checkout cannot price anything without a saved address, so it falls back to module selection.
  void leaveWhenWebAddressMissing() {
    if(AddressHelper.getUserAddressFromSharedPref() != null || !GetPlatform.isWeb) {
      return;
    }
    Get.find<SplashController>().setModule(null);
    ShallowRouterHelper.updateParameter('module', '');
    Get.offAllNamed(RouteHelper.getInitialRoute(moduleId: 'null'));
  }

  List<AddressModel> deliverableAddresses(Store? store) {
    final List<AddressModel> addresses = [?AddressHelper.getUserAddressFromSharedPref()];
    if(store != null) {
      addresses.addAll((Get.find<AddressController>().addressList ?? const <AddressModel>[])
          .where((AddressModel address) => address.zoneIds!.contains(store.zoneId)));
    }
    return addresses;
  }

  // Also records the total on CheckoutController, which the payment sheet and the bottom bar read.
  PharmacyCheckoutBill prepareBill() {
    final CheckoutController checkoutController = _checkoutController;
    final CouponController couponController = Get.find<CouponController>();
    final Store? store = checkoutController.store;
    final ZoneData? zone = _storeZone(store);
    final Pivot? moduleData = _moduleData(store);
    final CheckoutSummaryDelivery? summaryDelivery = checkoutController.checkoutSummary?.delivery;
    final String orderType = checkoutController.orderType ?? 'delivery';

    final double subTotal = pharmacyCheckoutServiceInterface.itemPrice(_source);
    // A running happy hour prices the store's discount server-side, so its figure wins over ours.
    final double discount = Get.find<HappyHourController>().discountAmountFor(
      storeId: store?.id, fallback: pharmacyCheckoutServiceInterface.itemDiscount(_source, store),
    );
    final double couponDiscount = PriceConverter.toFixed(couponController.discount!);
    // A bundle's own amount is outside a referral's reach, as it is for a coupon.
    final double referralDiscount = pharmacyCheckoutServiceInterface.referralDiscount(
      user: Get.find<ProfileController>().userInfoModel, base: subTotal - pharmacyCheckoutServiceInterface.bundleNetAmount(_source),
      discount: discount, couponDiscount: couponDiscount,
    );
    final double orderAmount = PriceConverter.toFixed(subTotal - discount - couponDiscount - referralDiscount);

    final ({double charge, double surgeAmount, double extraCharge}) localCharge = pharmacyCheckoutServiceInterface.originalDeliveryCharge(
      store: store, moduleData: moduleData, distance: checkoutController.distance, extraCharge: checkoutController.extraCharge,
      surgePrice: checkoutController.surgePrice?.price, surgePriceType: checkoutController.surgePrice?.priceType,
    );
    final bool isLocallyFree = pharmacyCheckoutServiceInterface.isFreeDelivery(
      orderType: orderType, store: store, adminFreeDelivery: _config.adminFreeDelivery, orderAmount: orderAmount,
      couponFreeDelivery: couponController.freeDelivery,
      guestWithoutAddress: AuthHelper.isGuestLoggedIn() && checkoutController.guestAddress == null && orderType != 'take_away',
    );
    final double originalDeliveryCharge = summaryDelivery?.originalDeliveryCharge ?? localCharge.charge;
    final double deliveryCharge = summaryDelivery?.deliveryChargeBeforeProDiscount ?? summaryDelivery?.deliveryCharge
        ?? (isLocallyFree ? 0 : PriceConverter.toFixed(localCharge.charge));

    final ProActiveBenefit? proBenefit = Get.find<ProController>().activeOfferModel?.benefit;
    final bool isPro = Get.find<ProfileController>().userInfoModel?.proStatus ?? false;
    final double proDiscount = checkoutController.checkoutSummary?.pro?.discount
        ?? (isPro ? pharmacyCheckoutServiceInterface.proDiscount(benefit: proBenefit, subTotal: subTotal, discount: discount, couponDiscount: couponDiscount) : 0);
    final double proDeliveryDiscount = summaryDelivery != null ? (summaryDelivery.proCustomerSavings ?? 0)
        : (isPro && orderType != 'take_away' && orderType != 'dine_in')
        ? pharmacyCheckoutServiceInterface.proDeliveryDiscount(benefit: proBenefit, base: subTotal - discount - couponDiscount, deliveryCharge: deliveryCharge) : 0;

    final double saverDeliveryAdjustment = (orderType == 'delivery' && checkoutController.isInstantDelivery && store?.selfDeliverySystem != 1)
        ? checkoutController.getEffectiveSaverDeliveryAdjustment(deliveryCharge: deliveryCharge, deliveryOption: checkoutController.selectedSaverDeliveryOption)
        : 0;

    final double tax = checkoutController.orderTax!;
    final double extraPackagingCharge = _extraPackagingCharge;
    final double total = pharmacyCheckoutServiceInterface.total(
      subTotal: subTotal, deliveryCharge: deliveryCharge, discount: discount, couponDiscount: couponDiscount,
      tax: tax, taxIncluded: checkoutController.taxIncluded == 1,
      tips: (orderType != 'take_away' && _config.dmTipsStatus == 1) ? checkoutController.tips : 0,
      additionalCharge: _config.additionalChargeStatus! ? _config.additionCharge! : 0,
    ) - referralDiscount - proDiscount - proDeliveryDiscount + saverDeliveryAdjustment + extraPackagingCharge;

    checkoutController.setTotalAmount(total - (checkoutController.isPartialPay ? Get.find<ProfileController>().userInfoModel!.walletBalance! : 0));

    return PharmacyCheckoutBill(
      subTotal: subTotal, discount: discount, bundleSaving: pharmacyCheckoutServiceInterface.bundleSaving(_source),
      couponDiscount: couponDiscount, referralDiscount: referralDiscount, orderAmount: orderAmount,
      originalDeliveryCharge: originalDeliveryCharge, deliveryCharge: deliveryCharge,
      deliveryChargeForView: _deliveryChargeForView(summaryDelivery, deliveryCharge),
      extraChargeForToolTip: localCharge.extraCharge, proDiscount: proDiscount, proDeliveryDiscount: proDeliveryDiscount,
      // Pro covering the whole fee makes the saver tiers pointless.
      proFreeDelivery: proDeliveryDiscount > 0 && (proBenefit?.offerType == ProOfferType.fullFree || (proBenefit?.chargeDiscountPercentage ?? 0) >= 100),
      saverDeliveryAdjustment: saverDeliveryAdjustment, extraPackagingCharge: extraPackagingCharge, total: total, tax: tax, maxCodOrderAmount: moduleData?.maximumCodOrderAmount,
      todayClosed: store != null && checkoutController.isStoreClosed(true, store.active ?? true, store.schedules),
      tomorrowClosed: store != null && checkoutController.isStoreClosed(false, store.active ?? true, store.schedules),
      isCashOnDeliveryActive: (zone?.cashOnDelivery ?? false) && _config.cashOnDelivery!,
      isDigitalPaymentActive: (zone?.digitalPayment ?? false) && _config.digitalPayment!,
      isOfflinePaymentActive: _config.offlinePaymentStatus! && (zone?.offlinePayment ?? false),
      isWalletActive: _config.customerWalletStatus == 1,
    );
  }

  // Called from build, so every request it makes waits for the frame to finish.
  void syncAfterBuild(PharmacyCheckoutBill bill) {
    final CheckoutController checkoutController = _checkoutController;
    if(checkoutController.store == null) {
      return;
    }
    final CheckoutSummaryBodyModel summaryBody = _checkoutSummaryBody(bill.subTotal);
    // The quote refuses a delivery order without a distance, so it waits until the distance call answers.
    final bool hasQuotableDistance = checkoutController.orderType == 'take_away' || (checkoutController.distance ?? -1) >= 0;
    final bool needsSummary = summaryBody.storeId != null && hasQuotableDistance && summaryBody.signature != _lastRequestedSummarySignature;
    if(needsSummary) {
      _lastRequestedSummarySignature = summaryBody.signature;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if(needsSummary) {
        checkoutController.getCheckoutSummary(summaryBody);
      }
      _applyPaymentDefaults(bill);
      _showCashBackOnce();
    });
  }

  Future<PharmacyOrderAction> placeOrder({required PharmacyCheckoutBill bill, required String guestName, required String guestNumber,
    required String guestEmail, required String guestPassword, required String guestConfirmPassword,
  }) async {
    final CheckoutController checkoutController = _checkoutController;
    final Store store = checkoutController.store!;
    final bool isGuest = AuthHelper.isGuestLoggedIn();
    final bool isScheduled = store.scheduleOrder ?? false;
    final bool isRepeat = isRepeatOrder;
    final DateTime placedAt = DateTime.now();
    final List<DateTime> repeatDates = _repeatType == RepeatBasis.custom.name ? RepeatOrderDatesHelper.moveTodaysPastTimesAhead(_repeatDates, placedAt) : _repeatDates;
    final bool hasSlots = checkoutController.timeSlots?.isNotEmpty ?? false;

    DateTime scheduleStart = DateTime.now();
    DateTime scheduleEnd = DateTime.now();
    if(hasSlots) {
      final DateTime date = checkoutController.selectedDateSlot == 0 ? DateTime.now() : DateTime.now().add(const Duration(days: 1));
      final DateTime startTime = checkoutController.timeSlots![checkoutController.selectedTimeSlot].startTime!;
      final DateTime endTime = checkoutController.timeSlots![checkoutController.selectedTimeSlot].endTime!;
      scheduleStart = DateTime(date.year, date.month, date.day, startTime.hour, startTime.minute + 1);
      scheduleEnd = DateTime(date.year, date.month, date.day, endTime.hour, endTime.minute + 1);
    }
    final DateTime? offerEndsAt = pharmacyCheckoutServiceInterface.offerEndsAt(_source);
    final bool offerEndsBeforeSlot = hasSlots && offerEndsAt != null && scheduleStart.isAfter(offerEndsAt);
    final bool isAvailable = !hasSlots || !pharmacyCheckoutServiceInterface.hasItemUnavailableBetween(
      _source, isScheduled ? scheduleStart : null, isScheduled ? scheduleEnd : null,
    );

    final bool isGuestNumberValid = isGuest && guestNumber.isNotEmpty
        && (await CustomValidator.isPhoneValid(checkoutController.countryDialCode! + guestNumber)).isValid;
    final bool isPhoneValid = AuthHelper.isLoggedIn()
        && (await CustomValidator.isPhoneValid(checkoutController.countryDialCode! + checkoutController.contactPersonNumberController.text)).isValid;
    final bool checkContact = AuthHelper.isLoggedIn() && !ResponsiveHelper.isDesktop(Get.context);
    final String tipText = checkoutController.tipController.text;

    final String? error = needsPrescriptionUpload && _pickedPrescriptions.isEmpty ? 'you_must_upload_prescription_for_this_order'
        : isRepeat && repeatDates.isEmpty ? 'please_select_repeat_order_schedule'
        : isRepeat && repeatDates.any((DateTime date) => date.isBefore(placedAt)) ? 'repeat_order_time_has_passed'
        : isRepeat && (!bill.isCashOnDeliveryActive || checkoutController.paymentMethodIndex != 0) ? 'repeat_order_needs_cash_on_delivery'
        : offerEndsBeforeSlot ? 'the_bogo_offer_in_your_cart_ends_before_this_time_slot'
        : isGuest && guestName.isEmpty ? 'please_enter_contact_person_name'
        : isGuest && guestNumber.isEmpty ? 'please_enter_contact_person_number'
        : isGuest && !isGuestNumberValid ? 'please_enter_valid_phone_number'
        : isGuest && guestEmail.isEmpty ? 'please_enter_contact_person_email'
        : isGuest && checkoutController.contactPersonAddressController.text.isEmpty && checkoutController.orderType != 'take_away' ? 'please_setup_your_delivery_address'
        : isGuest && checkoutController.isCreateAccount && guestPassword.isEmpty ? 'enter_password'
        : isGuest && checkoutController.isCreateAccount && guestConfirmPassword.isEmpty ? 'enter_confirm_password'
        : isGuest && checkoutController.isCreateAccount && guestPassword != guestConfirmPassword ? 'confirm_password_does_not_matched'
        : checkContact && checkoutController.contactPersonNameController.text.isEmpty ? 'please_enter_contact_person_name'
        : checkContact && checkoutController.contactPersonNumberController.text.isEmpty ? 'please_enter_contact_person_number'
        : checkContact && !isPhoneValid ? 'please_enter_valid_phone_number'
        : checkContact && checkoutController.contactPersonAddressController.text.isEmpty ? 'please_enter_contact_person_address'
        : null;
    if(error != null) {
      showCustomSnackBar(error.tr);
      return PharmacyOrderAction.handled;
    }
    if(checkoutController.isCoverageSelectionMissing) {
      showCustomSnackBar(checkoutController.isZipCodeWiseDelivery ? 'please_select_zip_code'.tr : 'please_select_area'.tr);
      return PharmacyOrderAction.chooseCoverage;
    }
    if(!bill.hasAnyPaymentMethod) {
      showCustomSnackBar('no_payment_method_is_enabled'.tr);
      return PharmacyOrderAction.handled;
    }
    if(checkoutController.paymentMethodIndex == -1) {
      return PharmacyOrderAction.choosePaymentMethod;
    }

    final String? orderError = bill.orderAmount < store.minimumOrder! ? '${'minimum_order_amount_is'.tr} ${store.minimumOrder}'
        : tipText.isNotEmpty && tipText != 'not_now' && double.parse(tipText.trim()) < 0 ? 'tips_can_not_be_negative'.tr
        : !isRepeat && ((checkoutController.selectedDateSlot == 0 && bill.todayClosed) || (checkoutController.selectedDateSlot == 1 && bill.tomorrowClosed)) ? 'store_is_closed'.tr
        : checkoutController.paymentMethodIndex == 0 && bill.isCashOnDeliveryActive && bill.maxCodOrderAmount != null && bill.maxCodOrderAmount != 0
            && bill.total > bill.maxCodOrderAmount! ? '${'you_cant_order_more_then'.tr} ${PriceConverter.convertPrice(bill.maxCodOrderAmount)} ${'in_cash_on_delivery'.tr}'
        : !isRepeat && !hasSlots ? (isScheduled ? 'select_a_time'.tr : 'store_is_closed'.tr)
        : !isRepeat && !isAvailable ? 'one_or_more_products_are_not_available_for_this_selected_time'.tr
        // Phone validation is awaited above, so a quote can have started after the tap.
        : checkoutController.summaryLoading ? 'delivery_fee_is_calculating_please_wait'.tr
        : checkoutController.orderType != 'take_away' && checkoutController.distance == -1 && bill.deliveryCharge == -1 ? 'delivery_fee_not_set_yet'.tr
        : !checkoutController.acceptTerms ? 'please_accept_privacy_policy_trams_conditions_refund_policy_first'.tr
        : null;
    if(orderError != null) {
      showCustomSnackBar(orderError);
      return PharmacyOrderAction.handled;
    }

    final PlaceOrderBodyModel body = _placeOrderBody(
      orderAmount: bill.total, discount: bill.discount, taxAmount: bill.tax,
      isRepeat: isRepeat, repeatDates: repeatDates, prescriptionOffer: prescriptionSource,
      scheduleAt: isRepeat || !isScheduled || (checkoutController.selectedDateSlot == 0 && checkoutController.selectedTimeSlot == 0)
          ? null : DateConverter.dateToDateAndTime(scheduleEnd),
      address: _finalAddress(guestName: guestName, guestNumber: guestNumber, guestEmail: guestEmail),
      password: guestPassword,
    );
    checkoutController.placeOrder(
      body, store.zoneId, bill.total, bill.maxCodOrderAmount, !pharmacyCheckoutServiceInterface.isBuyNow(_source),
      // A saved pick was downloaded when chosen, so every picked image goes up as a file.
      bill.isCashOnDeliveryActive, needsPrescriptionUpload ? _pickedPrescriptions : const [], isOfflinePay: checkoutController.paymentMethodIndex == 3,
    );
    return PharmacyOrderAction.handled;
  }

  // Delivery was settled when the request was made, so it is taken from there rather than asked again.
  void _applyPrescriptionRequest(PrescriptionRequestModel request) {
    final CheckoutController checkoutController = _checkoutController;
    checkoutController.setOrderType(request.orderType ?? 'delivery', notify: false);
    checkoutController.setSaverDeliveryType(request.deliveryType ?? 'standard');
    if(checkoutController.monthlySubscribe) {
      checkoutController.toggleMonthlySubscribe();
    }
  }

  void _loadProActiveOffer() {
    if(Get.find<ProfileController>().proStatus) {
      Get.find<ProController>().getProActiveOffer(moduleType: Get.find<SplashController>().module?.moduleType);
    }
  }

  ZoneData? _storeZone(Store? store) {
    if(store == null) {
      return null;
    }
    return AddressHelper.getUserAddressFromSharedPref()?.zoneData?.firstWhereOrNull((ZoneData zone) => zone.id == store.zoneId);
  }

  Pivot? _moduleData(Store? store) {
    if(store == null) {
      return null;
    }
    for(final ZoneData zone in AddressHelper.getUserAddressFromSharedPref()?.zoneData ?? const <ZoneData>[]) {
      for(final Modules module in zone.modules ?? const <Modules>[]) {
        if(module.id == Get.find<SplashController>().module?.id && module.pivot?.zoneId == store.zoneId) {
          return module.pivot;
        }
      }
    }
    return null;
  }

  String _deliveryChargeForView(CheckoutSummaryDelivery? summaryDelivery, double deliveryCharge) {
    final CheckoutController checkoutController = _checkoutController;
    if(checkoutController.orderType == 'take_away' || checkoutController.store == null) {
      return '';
    }
    if(checkoutController.summaryLoading) return 'calculating'.tr;
    if(checkoutController.isOutsideDeliveryZone) return 'out_of_delivery_coverage'.tr;
    final bool isFree = summaryDelivery?.isFreeDelivery ?? (checkoutController.orderType == 'delivery' ? checkoutController.store!.freeDelivery! : true);
    if(isFree) return 'free'.tr;
    return deliveryCharge != -1 ? PriceConverter.convertPrice(deliveryCharge) : 'calculating'.tr;
  }

  void _applyPaymentDefaults(PharmacyCheckoutBill bill) {
    final CheckoutController checkoutController = _checkoutController;
    if(checkoutController.isFirstTimeCodActive && bill.isCashOnDeliveryActive) {
      checkoutController.setPaymentMethod(0);
    }
    // A single digital gateway and nothing else to choose from is picked for the customer.
    final bool onlyDigital = !bill.isCashOnDeliveryActive && bill.isDigitalPaymentActive && _config.activePaymentMethodList!.length == 1
        && (!AuthHelper.isLoggedIn() || !bill.isWalletActive);
    if(!_singlePaymentChecked && onlyDigital) {
      _singlePaymentChecked = true;
      checkoutController.setPaymentMethod(2, isUpdate: false);
      checkoutController.changeDigitalPaymentName(_config.activePaymentMethodList![0].getWay!, willUpdate: false);
    }
  }

  Future<void> _showCashBackOnce() async {
    final CheckoutController checkoutController = _checkoutController;
    final bool ready = checkoutController.distance != null && checkoutController.distance != -1 && (checkoutController.viewTotalPrice ?? 0) > 0;
    if(_cashBackShown || !ready || !AuthHelper.isLoggedIn()) {
      return;
    }
    _cashBackShown = true;
    await Get.find<HomeController>().getCashBackData(checkoutController.viewTotalPrice!);
    final double cashBackAmount = Get.find<HomeController>().cashBackData?.cashbackAmount ?? 0;
    if(cashBackAmount <= 0) {
      return;
    }
    final String cashBackType = Get.find<HomeController>().cashBackData?.cashbackType ?? '';
    final String amount = cashBackType == 'amount' ? PriceConverter.convertPrice(cashBackAmount) : '${cashBackAmount.toStringAsFixed(0)}%';
    showCustomSnackBar('${'you_will_get'.tr} $amount ${'cash_back_after_completing_order'.tr}', isError: false);
  }

  AddressModel? _finalAddress({required String guestName, required String guestNumber, required String guestEmail}) {
    final CheckoutController checkoutController = _checkoutController;
    if(AuthHelper.isGuestLoggedIn()) {
      final bool takeAway = checkoutController.orderType == 'take_away';
      final AddressModel location = takeAway ? AddressHelper.getUserAddressFromSharedPref()! : checkoutController.guestAddress!;
      return AddressModel(
        contactPersonName: guestName, contactPersonNumber: checkoutController.countryDialCode! + guestNumber, email: guestEmail,
        address: takeAway ? location.address : checkoutController.contactPersonAddressController.text,
        latitude: location.latitude, longitude: location.longitude, zoneId: location.zoneId,
      );
    }
    final AddressModel? address = checkoutController.address;
    if(address == null) {
      return null;
    }
    if(address.contactPersonNumber == 'null') {
      address.contactPersonNumber = Get.find<ProfileController>().userInfoModel!.phone;
    }
    if(AuthHelper.isLoggedIn()) {
      address.contactPersonName = checkoutController.contactPersonNameController.text;
      address.contactPersonNumber = checkoutController.countryDialCode! + checkoutController.contactPersonNumberController.text;
      address.streetNumber = checkoutController.streetNumberController.text;
      address.house = checkoutController.houseController.text;
      address.floor = checkoutController.floorController.text;
    }
    return address;
  }

  // Packaging is ticked on the cart screen, which a prescription order never passes through.
  double get _extraPackagingCharge {
    final Store? store = _checkoutController.store;
    final bool isPicked = prescriptionSource == null && (store?.extraPackagingStatus ?? false) && Get.find<CartController>().needExtraPackage;
    return isPicked ? store?.extraPackagingAmount ?? 0 : 0;
  }

  // The cart lets the customer say what to do with an item that runs out; a prescription order never asked.
  String _unavailableItemNote() {
    final CartController cartController = Get.find<CartController>();
    if(prescriptionSource != null || cartController.notAvailableIndex == -1) {
      return '';
    }
    return cartController.notAvailableList[cartController.notAvailableIndex];
  }

  PlaceOrderBodyModel _placeOrderBody({required double orderAmount, required double discount, double? taxAmount, String? scheduleAt,
    AddressModel? address, String? password, bool isRepeat = false, List<DateTime> repeatDates = const [], PrescriptionCheckoutSource? prescriptionOffer,
  }) {
    final CheckoutController checkoutController = _checkoutController;
    final CouponController couponController = Get.find<CouponController>();
    final bool isGuest = AuthHelper.isGuestLoggedIn();
    return PlaceOrderBodyModel(
      cart: pharmacyCheckoutServiceInterface.orderRows(_source, isRepeat: isRepeat), couponDiscountAmount: couponController.discount, distance: checkoutController.distance,
      scheduleAt: scheduleAt, orderAmount: orderAmount, orderNote: checkoutController.noteController.text, orderType: checkoutController.orderType,
      paymentMethod: checkoutController.paymentMethodIndex == 0 ? 'cash_on_delivery'
          : checkoutController.paymentMethodIndex == 1 ? 'wallet'
          : checkoutController.paymentMethodIndex == 2 ? 'digital_payment' : 'offline_payment',
      couponCode: (couponController.discount! > 0 || (couponController.coupon != null && couponController.freeDelivery)) ? couponController.coupon!.code : null,
      storeId: storeId,
      address: address?.address, latitude: address?.latitude, longitude: address?.longitude,
      senderZoneId: null, addressType: address?.addressType,
      contactPersonName: address?.contactPersonName, contactPersonNumber: address?.contactPersonNumber,
      streetNumber: isGuest ? address?.streetNumber ?? '' : checkoutController.streetNumberController.text.trim(),
      house: isGuest ? address?.house ?? '' : checkoutController.houseController.text.trim(),
      floor: isGuest ? address?.floor ?? '' : checkoutController.floorController.text.trim(),
      discountAmount: discount, taxAmount: taxAmount, receiverDetails: null, parcelCategoryId: null,
      chargePayer: null, dmTips: (checkoutController.orderType == 'take_away' || checkoutController.tipController.text == 'not_now') ? '' : checkoutController.tipController.text.trim(),
      cutlery: 0, unavailableItemNote: _unavailableItemNote(),
      deliveryInstruction: checkoutController.selectedInstruction != -1 ? AppConstants.deliveryInstructionList[checkoutController.selectedInstruction] : '',
      partialPayment: checkoutController.isPartialPay ? 1 : 0, guestId: isGuest ? int.parse(AuthHelper.getGuestId()) : 0,
      isBuyNow: pharmacyCheckoutServiceInterface.isBuyNow(_source) ? 1 : 0, guestEmail: isGuest ? address?.email : null,
      extraPackagingAmount: _extraPackagingCharge,
      createNewUser: checkoutController.isCreateAccount ? 1 : 0, password: password,
      bringChangeAmount: checkoutController.paymentMethodIndex == 0 && checkoutController.exchangeAmount > 0 ? checkoutController.exchangeAmount : null,
      monthlySubscribe: isRepeatOrder ? false : checkoutController.monthlySubscribe,
      repeatType: isRepeat ? _repeatType : null,
      repeatDates: isRepeat ? RepeatOrderDatesHelper.toApiFormat(repeatDates) : null,
      prescriptionOfferId: prescriptionOffer?.response.id,
      prescriptionOfferItemIds: prescriptionOffer?.offerItemIds,
      saverDeliveryType: checkoutController.saverDeliveryType,
      // The same pick the quote was priced with; posting it to only one endpoint is how quote and charge come apart.
      areaId: checkoutController.selectedAreaId, zipCodeId: checkoutController.selectedZipCodeId,
      deliveryDuration: checkoutController.deliveryDuration?.round(),
    );
  }

  CheckoutSummaryBodyModel _checkoutSummaryBody(double orderAmount) {
    final CheckoutController checkoutController = _checkoutController;
    final CouponController couponController = Get.find<CouponController>();
    final bool takeAway = checkoutController.orderType == 'take_away';
    // The address picked on screen comes first; the saved one only covers the first build, before insertAddresses has run.
    final AddressModel? address = takeAway ? null
        : (AuthHelper.isGuestLoggedIn() ? checkoutController.guestAddress : checkoutController.address) ?? AddressHelper.getUserAddressFromSharedPref();
    final bool hasCoupon = (couponController.discount ?? 0) > 0 || (couponController.coupon != null && couponController.freeDelivery);
    final double? distance = checkoutController.distance;
    return CheckoutSummaryBodyModel(
      orderType: checkoutController.orderType ?? 'delivery', storeId: storeId, orderAmount: orderAmount,
      // -1 means the distance call is still in flight; leaving it out lets the quote price from the coordinates.
      distance: takeAway || distance == null || distance < 0 ? null : distance,
      latitude: address?.latitude, longitude: address?.longitude,
      couponCode: hasCoupon ? couponController.coupon?.code : null,
      areaId: checkoutController.selectedAreaId, zipCodeId: checkoutController.selectedZipCodeId,
      // Only the platform fleet's instant delivery is tiered; a tier anywhere else would churn the signature for nothing.
      deliveryType: (checkoutController.orderType == 'delivery' && checkoutController.isInstantDelivery
          && checkoutController.store?.selfDeliverySystem != 1) ? checkoutController.saverDeliveryType : null,
      guestId: AuthHelper.isGuestLoggedIn() ? AuthHelper.getGuestId() : null,
      prescriptionOfferId: prescriptionSource?.response.id, prescriptionOfferItemIds: prescriptionSource?.offerItemIds,
      extraPackagingAmount: _extraPackagingCharge,
    );
  }

  void pickPrescriptionImage({required bool isRemove, required bool isCamera}) async {
    if(isRemove) {
      _pickedPrescriptions = [];
      _pickedPrescriptionSavedImageNames = [];
      _pickedPrescriptionFromMediaLibrary = [];
    }else {
      final fileValidator = FileValidationHelper();
      XFile? xFile = await ImagePicker().pickImage(source: isCamera ? ImageSource.camera : ImageSource.gallery, imageQuality: 50);
      if(xFile != null) {

        final bool isValid = await fileValidator.isFileUnder2MB(xFile);

        if(isValid == false) {
          showCustomSnackBar('please_upload_lower_size_file'.tr);
          update();
          return;
        }
        if(_pickedPrescriptions.length >= maxPrescriptionFileCount) {
          showCustomSnackBar('you_have_reached_your_maximum_limit'.tr);
          update();
          return;
        }

        final String signature = await _getPrescriptionSignature(xFile);
        final Set<String> existingSignatures = await _getPrescriptionSignatureSet(_pickedPrescriptions, _pickedPrescriptionSavedImageNames);

        if(existingSignatures.contains(signature)) {
          showCustomSnackBar('This prescription image is already added.');
        } else {
          _pickedPrescriptions.add(xFile);
          _pickedPrescriptionSavedImageNames.add(null);
          _pickedPrescriptionFromMediaLibrary.add(false);
        }
      }
      update();
    }
  }

  Future<List<XFile>?> pickMultiplePrescriptionImages({int? maxSelectable}) async {
    final int effectiveLimit = (maxSelectable ?? maxPrescriptionSaveBatchCount) <= maxPrescriptionSaveBatchCount
        ? (maxSelectable ?? maxPrescriptionSaveBatchCount)
        : maxPrescriptionSaveBatchCount;

    if(effectiveLimit <= 0) {
      showCustomSnackBar('you_have_reached_your_maximum_limit'.tr);
      return [];
    }

    List<XFile> xFiles;
    if(effectiveLimit == 1) {
      final XFile? file = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 100);
      xFiles = file != null ? [file] : [];
    } else {
      xFiles = await ImagePicker().pickMultiImage(imageQuality: 100, limit: effectiveLimit);
    }

    if(xFiles.isEmpty) return xFiles;

    final fileValidator = FileValidationHelper();

    final List<XFile> validFiles = [];
    bool hasOversizeFile = false;
    for(final XFile file in xFiles) {
      final bool isValid = await fileValidator.isFileUnder2MB(file);
      if (isValid) {
        validFiles.add(file);
      } else {
        hasOversizeFile = true;
      }
    }



    if(hasOversizeFile) {
      showCustomSnackBar('max_file_size_2mb'.tr);
    }
    return validFiles;
  }

  Future<void> addPrescriptionImages(List<XFile> xFiles, {bool isAutoSaved = false, List<String?>? savedImageNames, List<bool>? mediaLibraryFlags}) async {
    if(xFiles.isEmpty) {
      return;
    }

    final List<String?> incomingSavedNames = savedImageNames != null && savedImageNames.length == xFiles.length
        ? List<String?>.from(savedImageNames) : List<String?>.filled(xFiles.length, null);
    final List<bool> incomingMediaLibraryFlags = mediaLibraryFlags != null && mediaLibraryFlags.length == xFiles.length
        ? List<bool>.from(mediaLibraryFlags) : List<bool>.filled(xFiles.length, false);

    final Set<String> existingSignatures = await _getPrescriptionSignatureSet(_pickedPrescriptions, _pickedPrescriptionSavedImageNames);

    final ({List<XFile> files, List<String?> savedNames, List<bool> mediaLibraryFlags, int skippedCount}) uniquePayload = await _getUniquePrescriptionPayload(
      xFiles, incomingSavedNames, incomingMediaLibraryFlags, existingSignatures: existingSignatures,
    );

    if(uniquePayload.files.isEmpty) {
      showCustomSnackBar('This prescription image is already added.');
      return;
    }

    // Apply global count limits
    final ({List<XFile> files, List<String?> savedNames, List<bool> mediaLibraryFlags, int trimmedCount}) limitedPayload = _limitPrescriptionPayload(
        uniquePayload.files, uniquePayload.savedNames, uniquePayload.mediaLibraryFlags, availableSlots: maxPrescriptionFileCount - _pickedPrescriptions.length);

    if(limitedPayload.files.isEmpty) {
      showCustomSnackBar('you_have_reached_your_maximum_limit'.tr);
      return;
    }

    if(uniquePayload.skippedCount > 0) {
      showCustomSnackBar('Duplicate prescription image skipped.', isError: false);
    }
    if(limitedPayload.trimmedCount > 0) {
      showCustomSnackBar('you_have_reached_your_maximum_limit'.tr);
    }

    // Identify which files need to be uploaded to the server
    final List<XFile> filesToSave = await _getFilesNeedingMediaSave(limitedPayload.files, limitedPayload.savedNames);

    List<String> newlySavedNames = [];
    if(isAutoSaved && filesToSave.isNotEmpty) {
      newlySavedNames = await _saveToMediaLibrary(filesToSave);
    }

    _pickedPrescriptions.addAll(limitedPayload.files);
    _pickedPrescriptionSavedImageNames.addAll(
      _mergeSavedImageNames(limitedPayload.savedNames, newlySavedNames),
    );
    _pickedPrescriptionFromMediaLibrary.addAll(limitedPayload.mediaLibraryFlags);
    update();
  }

  Future<void> updatePrescriptionImages(List<XFile> xFiles, {bool isAutoSaved = false, List<String?>? savedImageNames, List<bool>? mediaLibraryFlags}) async {
    final List<String?> incomingSavedNames = savedImageNames != null && savedImageNames.length == xFiles.length
        ? List<String?>.from(savedImageNames) : List<String?>.filled(xFiles.length, null);
    final List<bool> incomingMediaLibraryFlags = mediaLibraryFlags != null && mediaLibraryFlags.length == xFiles.length
        ? List<bool>.from(mediaLibraryFlags) : List<bool>.filled(xFiles.length, false);

    final ({List<XFile> files, List<String?> savedNames, List<bool> mediaLibraryFlags, int skippedCount}) uniquePayload = await _getUniquePrescriptionPayload(
      xFiles, incomingSavedNames, incomingMediaLibraryFlags,
    );

    if(uniquePayload.files.isEmpty) {
      showCustomSnackBar('At least one prescription image is required.');
      return;
    }

    final ({List<XFile> files, List<String?> savedNames, List<bool> mediaLibraryFlags, int trimmedCount}) limitedPayload = _limitPrescriptionPayload(
        uniquePayload.files, uniquePayload.savedNames, uniquePayload.mediaLibraryFlags);

    if(uniquePayload.skippedCount > 0) {
      showCustomSnackBar('Duplicate prescription image skipped.', isError: false);
    }
    if(limitedPayload.trimmedCount > 0) {
      showCustomSnackBar('you_have_reached_your_maximum_limit'.tr);
    }

    final List<XFile> filesToSave = await _getFilesNeedingMediaSave(limitedPayload.files, limitedPayload.savedNames);

    List<String> newlySavedNames = [];
    if(isAutoSaved && filesToSave.isNotEmpty) {
      newlySavedNames = await _saveToMediaLibrary(filesToSave);
    }

    _pickedPrescriptions.clear();
    _pickedPrescriptionSavedImageNames.clear();
    _pickedPrescriptionFromMediaLibrary.clear();
    _pickedPrescriptions.addAll(limitedPayload.files);
    _pickedPrescriptionSavedImageNames.addAll(
      _mergeSavedImageNames(limitedPayload.savedNames, newlySavedNames),
    );
    _pickedPrescriptionFromMediaLibrary.addAll(limitedPayload.mediaLibraryFlags);
    update();
  }

  ({List<XFile> files, List<String?> savedNames, List<bool> mediaLibraryFlags, int trimmedCount}) _limitPrescriptionPayload(
      List<XFile> files, List<String?> savedImageNames, List<bool> mediaLibraryFlags, {int availableSlots = maxPrescriptionFileCount}) {
    final int sanitizedAvailableSlots = availableSlots < 0 ? 0 : availableSlots;
    if(files.length <= sanitizedAvailableSlots) {
      return (files: files, savedNames: savedImageNames, mediaLibraryFlags: mediaLibraryFlags, trimmedCount: 0);
    }

    return (
    files: files.take(sanitizedAvailableSlots).toList(),
    savedNames: savedImageNames.take(sanitizedAvailableSlots).toList(),
    mediaLibraryFlags: mediaLibraryFlags.take(sanitizedAvailableSlots).toList(),
    trimmedCount: files.length - sanitizedAvailableSlots,
    );
  }

  Future<({List<XFile> files, List<String?> savedNames, List<bool> mediaLibraryFlags, int skippedCount})> _getUniquePrescriptionPayload(
      List<XFile> xFiles,
      List<String?> savedImageNames,
      List<bool> mediaLibraryFlags, {
        Set<String>? existingSignatures,
      }) async {
    final Set<String> signatures = existingSignatures != null ? <String>{...existingSignatures} : <String>{};
    final List<XFile> uniqueFiles = [];
    final List<String?> uniqueSavedNames = [];
    final List<bool> uniqueMediaLibraryFlags = [];
    int skippedCount = 0;

    for(int index = 0; index < xFiles.length; index++) {
      final XFile file = xFiles[index];
      final String? savedName = savedImageNames[index];
      final bool isFromMediaLibrary = mediaLibraryFlags[index];

      final String localSignature = await _getPrescriptionSignature(file);
      final String? savedSignature = (savedName?.trim().isNotEmpty ?? false) ? await _getPrescriptionSignature(file, savedImageName: savedName) : null;

      if (signatures.contains(localSignature) || (savedSignature != null && signatures.contains(savedSignature))) {
        skippedCount++;
      } else {
        signatures.add(localSignature);
        if(savedSignature != null) {
          signatures.add(savedSignature);
        }
        uniqueFiles.add(file);
        uniqueSavedNames.add(savedName);
        uniqueMediaLibraryFlags.add(isFromMediaLibrary);
      }
    }

    return (files: uniqueFiles, savedNames: uniqueSavedNames, mediaLibraryFlags: uniqueMediaLibraryFlags, skippedCount: skippedCount);
  }

  Future<Set<String>> _getPrescriptionSignatureSet(List<XFile> files, List<String?> savedImageNames) async {
    final Set<String> signatures = <String>{};
    for(int index = 0; index < files.length; index++) {
      signatures.add(await _getPrescriptionSignature(files[index]));

      if(index < savedImageNames.length && (savedImageNames[index]?.trim().isNotEmpty ?? false)) {
        signatures.add(await _getPrescriptionSignature(
          files[index],
          savedImageName: savedImageNames[index],
        ));
      }
    }
    return signatures;
  }

  Future<String> _getPrescriptionSignature(XFile file, {String? savedImageName}) async {
    final String normalizedSavedImageName = savedImageName?.trim() ?? '';
    if(normalizedSavedImageName.isNotEmpty) {
      return 'saved:${normalizedSavedImageName.toLowerCase()}';
    }

    final String fileName = file.name.isNotEmpty ? file.name : path.basename(file.path);
    final int fileLength = await file.length();
    final String extension = path.extension(fileName).toLowerCase();

    if (fileName.contains('image_picker') || fileName.contains('scaled_') || fileName.length > 40) {
      return 'local-size:$fileLength$extension';
    }

    return 'local:${fileName.toLowerCase()}:$fileLength';
  }

  Future<List<XFile>> _getFilesNeedingMediaSave(List<XFile> files, List<String?> savedImageNames) async {
    final List<XFile> filesToSave = [];
    for(int index = 0; index < files.length; index++) {
      final String savedImageName = index < savedImageNames.length ? savedImageNames[index]?.trim() ?? '' : '';
      if(savedImageName.isNotEmpty) {
        continue;
      }
      filesToSave.add(files[index]);
    }
    return filesToSave;
  }

  Future<List<String>> _saveToMediaLibrary(List<XFile> xFiles) async {
    if(xFiles.isEmpty) {
      return [];
    }

    final Map<String, int> previousSavedNameCounts = _getSavedFileNameCounts(_savedPrescriptions);
    Response response = await pharmacyCheckoutServiceInterface.storeSavedPrescriptionImages(xFiles);

    // The upload answers 201 Created, so any 2xx is a success.
    if(ApiClient.isSuccessCode(response.statusCode)){
      showCustomSnackBar(ResponseParser.successMessageOf(response), isError: false);
      await getSavedPrescriptionImages(reload: true);
      return _getNewlySavedFileNames(previousSavedNameCounts, _savedPrescriptions);
    }else{
      // The envelope's top-level message is a category ("Permission denied"); the
      // customer-facing reason lives in errors[0].message ("You can save maximum 20
      // prescription files").
      showCustomSnackBar(ApiClient.envelopeErrorMessageOf(response.body) ?? response.statusText);
      return [];
    }
  }

  List<String?> _mergeSavedImageNames(List<String?> savedNames, List<String> newlySavedNames) {
    if(newlySavedNames.isEmpty) {
      return List<String?>.from(savedNames);
    }

    final List<String?> mergedNames = List<String?>.from(savedNames);
    int newSavedIndex = 0;
    for(int index = 0; index < mergedNames.length && newSavedIndex < newlySavedNames.length; index++) {
      if(mergedNames[index]?.trim().isEmpty ?? true) {
        mergedNames[index] = newlySavedNames[newSavedIndex];
        newSavedIndex++;
      }
    }
    return mergedNames;
  }

  Map<String, int> _getSavedFileNameCounts(List<SavedPrescriptionModel>? savedPrescriptions) {
    final Map<String, int> counts = <String, int>{};
    if(savedPrescriptions == null) {
      return counts;
    }

    for(final SavedPrescriptionModel savedPrescription in savedPrescriptions) {
      final String fileName = savedPrescription.fileName?.trim() ?? '';
      if(fileName.isNotEmpty) {
        counts[fileName] = (counts[fileName] ?? 0) + 1;
      }
    }
    return counts;
  }

  List<String> _getNewlySavedFileNames(Map<String, int> previousCounts, List<SavedPrescriptionModel>? currentSavedPrescriptions) {
    final Map<String, int> remainingCounts = <String, int>{...previousCounts};
    final List<String> newFileNames = [];

    if(currentSavedPrescriptions == null) {
      return newFileNames;
    }

    for(final SavedPrescriptionModel savedPrescription in currentSavedPrescriptions) {
      final String fileName = savedPrescription.fileName?.trim() ?? '';
      if(fileName.isEmpty) {
        continue;
      }

      final int existingCount = remainingCounts[fileName] ?? 0;
      if(existingCount > 0) {
        remainingCounts[fileName] = existingCount - 1;
      } else {
        newFileNames.add(fileName);
      }
    }

    return newFileNames;
  }

  Future<void> getSavedPrescriptionImages({bool reload = false})async {
    if(_isSavedPrescriptionLoading) {
      return;
    }

    if(!reload && _savedPrescriptions != null) {
      return;
    }

    _isSavedPrescriptionLoading = true;
    _savedPrescriptionErrorMessage = null;
    if(reload){
      _savedPrescriptions = null;
    }
    update();

    final List<SavedPrescriptionModel>? savedFiles = await pharmacyCheckoutServiceInterface.getSavedPrescriptionImages();
    if(savedFiles != null) {
      _savedPrescriptions = savedFiles;
    }else {
      _savedPrescriptions ??= [];
      _savedPrescriptionErrorMessage = 'unable_to_load_data'.tr;
    }
    _isSavedPrescriptionLoading = false;
    update();
  }

  Future<bool> clearAllSavedPrescriptionImages() async {
    if (_isSavedPrescriptionDeleting || _savedPrescriptions == null || _savedPrescriptions!.isEmpty) {
      return false;
    }

    _isSavedPrescriptionDeleting = true;
    update();

    final Response response = await pharmacyCheckoutServiceInterface.deleteSavedPrescriptionImages();
    _isSavedPrescriptionDeleting = false;

    if (ApiClient.isSuccessCode(response.statusCode)) {
      _savedPrescriptions!.clear();
      update();
      return true;
    } else {
      // A failed body is not always the `{message: …}` map this assumed — some
      // endpoints answer with a bare list of errors, and naming a key on a List
      // throws. ResponseParser.valueOf() returns null rather than blowing up on the error path.
      showCustomSnackBar(ResponseParser.valueOf(response, 'message')?.toString() ?? response.statusText);
      update();
      return false;
    }
  }

  Future<List<XFile>> getSelectedSavedPrescriptionFiles(List<int> indexes) async {
    if (_savedPrescriptions == null || _savedPrescriptions!.isEmpty || indexes.isEmpty) {
      return [];
    }

    final List<XFile> files = [];
    for (final int index in indexes) {
      if (index < 0 || index >= _savedPrescriptions!.length) {continue;}

      final XFile? file = await _downloadSavedPrescriptionFile(_savedPrescriptions![index]);
      if (file != null) {files.add(file);}
    }

    return files;
  }

  List<String> getSelectedSavedPrescriptionNames(List<int> indexes) {
    if (_savedPrescriptions == null || _savedPrescriptions!.isEmpty || indexes.isEmpty) {
      return [];
    }

    return indexes.where((index) => index >= 0 && index < _savedPrescriptions!.length).map((index)
    => _savedPrescriptions![index].fileName ?? '').where((fileName) => fileName.isNotEmpty).toList();
  }

  Future<XFile?> _downloadSavedPrescriptionFile(SavedPrescriptionModel savedPrescription) async {
    final String imageUrl = savedPrescription.imageFullUrl ?? '';
    if (imageUrl.isEmpty) {
      return null;
    }

    final String fileName =
    savedPrescription.fileName?.trim().isNotEmpty == true ? savedPrescription.fileName!.trim()
        : 'saved_prescription_${DateTime.now().millisecondsSinceEpoch}${path.extension(imageUrl)}';
    final String requestUrl = kIsWeb && imageUrl.startsWith('http')
        ? '${AppConstants.baseUrl}/image-proxy?url=${Uri.encodeComponent(imageUrl)}'
        : imageUrl;

    try {
      final http.Response response = await http.get(Uri.parse(requestUrl));
      if (response.statusCode != 200) {
        return null;
      }

      if (kIsWeb) {
        final Uint8List bytes = response.bodyBytes;
        final String extension = path.extension(fileName).toLowerCase();

        String mimeType = 'image/jpeg';
        if (extension == '.png') {
          mimeType = 'image/png';
        } else if (extension == '.webp') {
          mimeType = 'image/webp';
        } else if (extension == '.gif') {
          mimeType = 'image/gif';
        }

        return XFile.fromData(
          bytes,
          name: fileName,
          mimeType: mimeType,
        );
      }

      final Directory directory = await getTemporaryDirectory();
      final String filePath = path.join( directory.path, '${DateTime.now().millisecondsSinceEpoch}_$fileName');
      final File file = File(filePath);
      await file.writeAsBytes(response.bodyBytes, flush: true);
      return XFile(file.path);
    } catch (_) {
      return null;
    }
  }

  void removePrescriptionImage(int index) {
    _pickedPrescriptions.removeAt(index);
    if (_pickedPrescriptionSavedImageNames.length > index) {
      _pickedPrescriptionSavedImageNames.removeAt(index);
    }
    if (_pickedPrescriptionFromMediaLibrary.length > index) {
      _pickedPrescriptionFromMediaLibrary.removeAt(index);
    }
    update();
  }

  ({List<XFile> newFiles, List<String> savedNames}) _splitPrescriptions(List<XFile> files) {
    final List<XFile> newFiles = [];
    final List<String> savedNames = [];
    for(int index = 0; index < files.length; index++) {
      final bool fromMediaLibrary = index < _pickedPrescriptionFromMediaLibrary.length && _pickedPrescriptionFromMediaLibrary[index];
      final String savedImageName = index < _pickedPrescriptionSavedImageNames.length ? _pickedPrescriptionSavedImageNames[index]?.trim() ?? '' : '';
      // A library pick is already on the server, so it goes by name instead of being uploaded again.
      if(fromMediaLibrary && savedImageName.isNotEmpty) {
        savedNames.add(savedImageName);
      } else {
        newFiles.add(files[index]);
      }
    }
    return (newFiles: newFiles, savedNames: savedNames);
  }

  void clearPrescriptionRequest() {
    pickPrescriptionImage(isRemove: true, isCamera: false);
    _checkoutController.initAdditionData();
  }

  Future<void> initPrescriptionRequest() async {
    final CheckoutController checkoutController = _checkoutController;
    // Starts on a type the settings allow, so a take-away-only setup is not left on delivery.
    checkoutController.setOrderType(_config.homeDeliveryStatus == 1 ? 'delivery' : 'take_away', notify: false);
    // The quote and the area pick belong to the last checkout, not to this request.
    checkoutController.resetCheckoutSummary();
    checkoutController.clearCoverageSelection();
    await checkoutController.insertAddresses(AddressHelper.getUserAddressFromSharedPref(), notify: true);
    await getPrescriptionCoverageList();
  }

  Future<void> getPrescriptionCoverageList() async {
    final AddressModel? address = _checkoutController.address;
    final int? moduleId = Get.find<SplashController>().module?.id;
    // An address can sit in several overlapping zones, and the server takes the one that runs this module.
    final ZoneData? moduleZone = address?.zoneData?.firstWhereOrNull(
      (ZoneData zone) => zone.modules?.any((Modules module) => module.id == moduleId) ?? false,
    );
    final int? zoneId = moduleZone?.id ?? address?.zoneId ?? ((address?.zoneIds?.isNotEmpty ?? false) ? address!.zoneIds!.first : null);
    if(zoneId == null) {
      return;
    }
    await _checkoutController.getCoverageList(zoneId: zoneId, moduleId: moduleId);
  }

  Future<bool> sendPrescriptionRequest() async {
    final CheckoutController checkoutController = _checkoutController;
    final AddressModel? address = checkoutController.address;
    final bool isDelivery = checkoutController.orderType == 'delivery';
    final ({List<XFile> newFiles, List<String> savedNames}) prescriptions = _splitPrescriptions(_pickedPrescriptions);
    final PrescriptionRequestBodyModel body = PrescriptionRequestBodyModel(
      orderType: checkoutController.orderType ?? 'delivery',
      savedImages: prescriptions.savedNames,
      contactPersonName: checkoutController.contactPersonNameController.text,
      contactPersonNumber: '${checkoutController.countryDialCode ?? ''}${checkoutController.contactPersonNumberController.text.trim()}',
      address: isDelivery ? (address?.address ?? checkoutController.contactPersonAddressController.text) : null,
      latitude: isDelivery ? address?.latitude : null,
      longitude: isDelivery ? address?.longitude : null,
      addressType: isDelivery ? address?.addressType : null,
      road: isDelivery ? checkoutController.streetNumberController.text : null,
      house: isDelivery ? checkoutController.houseController.text : null,
      floor: isDelivery ? checkoutController.floorController.text : null,
      areaId: isDelivery ? checkoutController.selectedAreaId : null,
      zipCodeId: isDelivery ? checkoutController.selectedZipCodeId : null,
      deliveryInstruction: isDelivery && checkoutController.selectedInstruction != -1
          ? AppConstants.deliveryInstructionList[checkoutController.selectedInstruction] : null,
    );

    _isLoading = true;
    update();
    final Response response = await pharmacyCheckoutServiceInterface.sendPrescriptionRequest(body, prescriptions.newFiles);
    _isLoading = false;

    final bool isSent = ApiClient.isSuccessCode(response.statusCode);
    if(isSent) {
      // The pharmacy home counts the customer's requests from this list.
      Get.find<PrescriptionController>().getPrescriptionRequests(1);
    }
    update();
    return isSent;
  }
}

// SUMMARY
// Holds the prescription images picked for a pharmacy order, the saved prescription library and sending
// a prescription request. Runs the pharmacy checkout for whichever source it was opened with — the cart or a prescription
// response: sets the checkout up, builds the bill, keeps the tax and delivery quote and the payment
// defaults in step, lists the addresses the store delivers to, and validates and places the order.
