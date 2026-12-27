import 'package:sixam_mart/api/json_reader.dart';
import 'package:sixam_mart/common/models/measurement_unit_model.dart';
import 'package:sixam_mart/common/models/module_model.dart';
import 'package:sixam_mart/helper/type_converter_helper.dart';

class ConfigModel {
  String? businessName;
  String? logoFullUrl;
  String? address;
  String? phone;
  String? email;
  String? country;
  DefaultLocation? defaultLocation;
  String? currencySymbol;
  String? currencySymbolDirection;
  double? appMinimumVersionAndroid;
  String? appUrlAndroid;
  double? appMinimumVersionIos;
  String? appUrlIos;
  bool? customerVerification;
  bool? scheduleOrder;
  bool? orderDeliveryVerification;
  bool? cashOnDelivery;
  bool? digitalPayment;
  double? perKmShippingCharge;
  double? minimumShippingCharge;
  bool? demo;
  bool? maintenanceMode;
  String? orderConfirmationModel;
  bool? showDmEarning;
  bool? canceledByDeliveryman;
  String? timeformat;
  RentalTripTypes? rentalTripTypes;
  SuperAppFeatures? superAppFeatures;
  List<Language>? language;
  bool? toggleVegNonVeg;
  bool? toggleDmRegistration;
  bool? toggleRiderRegistration;
  bool? toggleStoreRegistration;
  int? scheduleOrderSlotDuration;
  int? digitAfterDecimalPoint;
  double? parcelPerKmShippingCharge;
  double? parcelMinimumShippingCharge;
  MeasurementUnitModel? distanceUnit;

  /// Flat `distance_unit_label` — `km` or `mi`. Reports the same setting as
  /// [distanceUnit], and is the key the platform sends today.
  String? distanceUnitLabel;

  /// The suffix to render beside a distance or a per-unit rate. The flat key
  /// decides so the suffix can never disagree with the unit word beside it.
  String get distanceUnitSuffix {
    final String? label = distanceUnitLabel ?? distanceUnit?.label;
    return (label != null && label.trim().isNotEmpty) ? label.trim() : 'km';
  }
  MeasurementUnitModel? weightUnit;
  MeasurementUnitModel? dimensionUnit;
  ModuleModel? module;
  ModuleConfig? moduleConfig;
  LandingPageSettings? landingPageSettings;
  List<SocialMedia>? socialMedia;
  String? footerText;
  DownloadUserAppLinks? downloadUserAppLinks;
  int? loyaltyPointExchangeRate;
  double? loyaltyPointItemPurchasePoint;
  int? loyaltyPointStatus;
  int? minimumPointToTransfer;
  int? customerWalletStatus;
  int? dmTipsStatus;
  int? refEarningStatus;
  double? refEarningExchangeRate;
  List<SocialLogin>? socialLogin;
  List<SocialLogin>? appleLogin;
  bool? refundActiveStatus;
  int? refundPolicyStatus;
  int? cancellationPolicyStatus;
  int? shippingPolicyStatus;
  bool? prescriptionStatus;
  bool? pharmacyRestockNotificationStatus;
  String? cookiesText;
  int? homeDeliveryStatus;
  int? takeawayStatus;
  bool? partialPaymentStatus;
  String? partialPaymentMethod;
  bool? additionalChargeStatus;
  String? additionalChargeName;
  double? additionCharge;
  List<PaymentBody>? activePaymentMethodList;
  DigitalPaymentInfo? digitalPaymentInfo;
  ValidationConfig? validationConfig;
  bool? addFundStatus;
  bool? offlinePaymentStatus;
  bool? guestCheckoutStatus;
  double? adminCommission;
  int? subscriptionFreeTrialDays;
  bool? subscriptionFreeTrialStatus;
  int? subscriptionBusinessModel;
  int? commissionBusinessModel;
  String? subscriptionFreeTrialType;
  bool? countryPickerStatus;
  bool? firebaseOtpVerification;
  CentralizeLoginSetup? centralizeLoginSetup;
  double? vehicleDistanceMinPrice;
  double? vehicleHourlyMinPrice;
  double? vehicleDayWiseMinPrice;
  AdminFreeDelivery? adminFreeDelivery;
  bool? isSmsActive;
  bool? isMailActive;
  int? parcelCancellationStatus;
  ParcelCancellationBasicSetup? parcelCancellationBasicSetup;
  ParcelReturnTimeFee? parcelReturnTimeFee;
  bool? websocketEnabled;
  String? websocketUrl;

  bool? safetyFeatureStatus;
  int? safetyFeatureMinimumTripDelayTime;
  String? safetyFeatureMinimumTripDelayTimeType;
  bool? afterTripCompleteSafetyFeatureActiveStatus;
  int? afterTripCompleteSafetyFeatureSetTime;
  String? afterTripCompleteSafetyFeatureSetTimeFormat;
  String? safetyFeatureEmergencyGovtNumber;
  bool? reviewStatus;
  int? popularTips;
  bool? riderTipsStatus;
  double? searchRadius;
  bool? otpConfirmationForTrip;
  double? minBookingAmount;
  double? maxBookingAmount;
  int? scheduleBooking;
  int? directProviderBooking;
  int? serviceAtProviderLocation;
  int? repeatBooking;
  int? instantBooking;
  AdvanceBooking? advanceBooking;
  bool? confirmationOtpStatus;
  int? bidingStatus;
  int? referralEarningStatus;
  double? completionRadius;
  bool? webSocketStatus;
  String? webSocketUri;
  int? webSocketPort;
  String? webSocketKey;
  String? webSocketScheme;
  ReferralData? dmReferralData;
  ReferralData? riderReferralData;
  int? customerRoutePreference;
  int? repeatOrderOption;
  bool? repeatOrderStatus;
  int? monthlyOrderRemainder;
  MaintenanceModeData? maintenanceModeData;
  bool? proMemberStatus;
  bool? aiChatStatus;
  int? systemTaxIncludeStatus;
  ServiceModuleConfig? serviceModule;
  bool? verifiedStoreStatus;
  bool? productBundleStatus;
  List<String>? productBundleModuleTypes;

  ConfigModel({
    this.businessName,
    this.logoFullUrl,
    this.address,
    this.phone,
    this.email,
    this.country,
    this.defaultLocation,
    this.currencySymbol,
    this.currencySymbolDirection,
    this.appMinimumVersionAndroid,
    this.appUrlAndroid,
    this.appMinimumVersionIos,
    this.appUrlIos,
    this.customerVerification,
    this.scheduleOrder,
    this.orderDeliveryVerification,
    this.cashOnDelivery,
    this.digitalPayment,
    this.perKmShippingCharge,
    this.minimumShippingCharge,
    this.demo,
    this.maintenanceMode,
    this.orderConfirmationModel,
    this.showDmEarning,
    this.canceledByDeliveryman,
    this.timeformat,
    this.language,
    this.toggleVegNonVeg,
    this.toggleDmRegistration,
    this.toggleRiderRegistration,
    this.toggleStoreRegistration,
    this.scheduleOrderSlotDuration,
    this.digitAfterDecimalPoint,
    this.module,
    this.moduleConfig,
    this.parcelPerKmShippingCharge,
    this.parcelMinimumShippingCharge,
    this.distanceUnit,
    this.distanceUnitLabel,
    this.weightUnit,
    this.dimensionUnit,
    this.landingPageSettings,
    this.socialMedia,
    this.footerText,
    this.downloadUserAppLinks,
    this.loyaltyPointExchangeRate,
    this.loyaltyPointItemPurchasePoint,
    this.loyaltyPointStatus,
    this.minimumPointToTransfer,
    this.customerWalletStatus,
    this.dmTipsStatus,
    this.refEarningStatus,
    this.refEarningExchangeRate,
    this.socialLogin,
    this.appleLogin,
    this.refundActiveStatus,
    this.refundPolicyStatus,
    this.cancellationPolicyStatus,
    this.shippingPolicyStatus,
    this.prescriptionStatus,
    this.pharmacyRestockNotificationStatus,
    this.cookiesText,
    this.homeDeliveryStatus,
    this.takeawayStatus,
    this.partialPaymentStatus,
    this.partialPaymentMethod,
    this.additionalChargeStatus,
    this.additionalChargeName,
    this.additionCharge,
    this.activePaymentMethodList,
    this.digitalPaymentInfo,
    this.validationConfig,
    this.addFundStatus,
    this.offlinePaymentStatus,
    this.guestCheckoutStatus,
    this.subscriptionFreeTrialDays,
    this.subscriptionFreeTrialStatus,
    this.subscriptionBusinessModel,
    this.commissionBusinessModel,
    this.subscriptionFreeTrialType,
    this.countryPickerStatus,
    this.firebaseOtpVerification,
    this.centralizeLoginSetup,
    this.vehicleDistanceMinPrice,
    this.vehicleHourlyMinPrice,
    this.vehicleDayWiseMinPrice,
    this.adminFreeDelivery,
    this.isSmsActive,
    this.isMailActive,
    this.parcelCancellationStatus,
    this.parcelCancellationBasicSetup,
    this.parcelReturnTimeFee,
    this.websocketEnabled,
    this.websocketUrl,
    this.afterTripCompleteSafetyFeatureActiveStatus,
    this.afterTripCompleteSafetyFeatureSetTime,
    this.afterTripCompleteSafetyFeatureSetTimeFormat,
    this.safetyFeatureEmergencyGovtNumber,
    this.safetyFeatureMinimumTripDelayTime,
    this.safetyFeatureMinimumTripDelayTimeType,
    this.safetyFeatureStatus,
    this.reviewStatus,
    this.popularTips,
    this.riderTipsStatus,
    this.searchRadius,
    this.otpConfirmationForTrip,
    this.minBookingAmount,
    this.maxBookingAmount,
    this.scheduleBooking,
    this.directProviderBooking,
    this.serviceAtProviderLocation,
    this.repeatBooking,
    this.instantBooking,
    this.advanceBooking,
    this.confirmationOtpStatus,
    this.bidingStatus,
    this.referralEarningStatus,
    this.completionRadius,
    this.webSocketUri,
    this.webSocketPort,
    this.webSocketKey,
    this.webSocketStatus,
    this.webSocketScheme,
    this.dmReferralData,
    this.riderReferralData,
    this.customerRoutePreference,
    this.repeatOrderOption,
    this.repeatOrderStatus,
    this.monthlyOrderRemainder,
    this.maintenanceModeData,
    this.proMemberStatus,
    this.aiChatStatus,
    this.systemTaxIncludeStatus,
    this.serviceModule,
    this.verifiedStoreStatus,
    this.productBundleStatus,
    this.productBundleModuleTypes,
  });

  ConfigModel.fromJson(Map<String, dynamic> json) {
    businessName = json['business_name'];
    logoFullUrl = json['logo_full_url'];
    address = json['address'];
    phone = json['phone'];
    email = json['email'];
    country = json['country'];
    defaultLocation = json['default_location'] != null ? DefaultLocation.fromJson(json['default_location']) : null;
    currencySymbol = json['currency_symbol'];
    currencySymbolDirection = json['currency_symbol_direction'];
    appMinimumVersionAndroid = json['app_minimum_version_android']?.toDouble() ?? 0.0;
    appUrlAndroid = json['app_url_android'];
    appMinimumVersionIos = json['app_minimum_version_ios']?.toDouble() ?? 0.0;
    appUrlIos = json['app_url_ios'];
    customerVerification = json['customer_verification'];
    scheduleOrder = json['schedule_order'];
    orderDeliveryVerification = json['order_delivery_verification'];
    cashOnDelivery = json['cash_on_delivery'];
    digitalPayment = json['digital_payment'];
    perKmShippingCharge = json['per_km_shipping_charge']?.toDouble();
    minimumShippingCharge = json['minimum_shipping_charge']?.toDouble();
    demo = json['demo'];
    maintenanceMode = json['maintenance_mode'];
    orderConfirmationModel = json['order_confirmation_model'];
    showDmEarning = json['show_dm_earning'];
    canceledByDeliveryman = json['canceled_by_deliveryman'];
    timeformat = json['timeformat'];
    rentalTripTypes = json['rental_trip_types'] != null ? RentalTripTypes.fromJson(json['rental_trip_types']) : null;
    if (json['language'] != null) {
      language = <Language>[];
      json['language'].forEach((v) {
        language!.add(Language.fromJson(v));
      });
    }
    toggleVegNonVeg = json['toggle_veg_non_veg'];
    toggleDmRegistration = json['toggle_dm_registration'];
    toggleRiderRegistration = json['toggle_rider_registration'];
    toggleStoreRegistration = json['toggle_store_registration'];
    scheduleOrderSlotDuration = json['schedule_order_slot_duration'] == 0 ? 30 : json['schedule_order_slot_duration'];
    digitAfterDecimalPoint = json['digit_after_decimal_point'];
    module = json['module'] != null ? ModuleModel.fromJson(json['module']) : null;
    moduleConfig = json['module_config'] != null ? ModuleConfig.fromJson(json['module_config']) : null;
    parcelPerKmShippingCharge = json['parcel_per_km_shipping_charge']?.toDouble();
    parcelMinimumShippingCharge = json['parcel_minimum_shipping_charge']?.toDouble();
    distanceUnitLabel = json['distance_unit_label'];
    final dynamic units = json['units'];
    if (units is Map) {
      distanceUnit = MeasurementUnitModel.maybeFrom(units['distance']);
      weightUnit = MeasurementUnitModel.maybeFrom(units['weight']);
      dimensionUnit = MeasurementUnitModel.maybeFrom(units['dimension']);
    }
    landingPageSettings = json['landing_page_settings'] != null ? LandingPageSettings.fromJson(json['landing_page_settings']) : null;
    if (json['social_media'] != null) {
      socialMedia = <SocialMedia>[];
      json['social_media'].forEach((v) {
        socialMedia!.add(SocialMedia.fromJson(v));
      });
    }
    footerText = json['footer_text'];
    downloadUserAppLinks = json['download_user_app_links'] != null ? DownloadUserAppLinks.fromJson(json['download_user_app_links']) : null;
    loyaltyPointExchangeRate = json['loyalty_point_exchange_rate'];
    loyaltyPointItemPurchasePoint = json['loyalty_point_item_purchase_point']?.toDouble();
    loyaltyPointStatus = json['loyalty_point_status'] ;
    minimumPointToTransfer = json['loyalty_point_minimum_point'];
    customerWalletStatus = json['customer_wallet_status'];
    dmTipsStatus = json['dm_tips_status'];
    refEarningStatus = json['ref_earning_status'];
    refundActiveStatus = TypeConverterHelper.getBool(json['refund_active_status']);
    refEarningExchangeRate = json['ref_earning_exchange_rate']?.toDouble();
    if (json['social_login'] != null) {
      socialLogin = <SocialLogin>[];
      json['social_login'].forEach((v) {
        socialLogin!.add(SocialLogin.fromJson(v));
      });
    }
    if (json['apple_login'] != null) {
      appleLogin = <SocialLogin>[];
      json['apple_login'].forEach((v) {
        appleLogin!.add(SocialLogin.fromJson(v));
      });
    }
    refundPolicyStatus = json['refund_policy'];
    cancellationPolicyStatus = json['cancelation_policy'];
    shippingPolicyStatus = json['shipping_policy'];
    prescriptionStatus = json['prescription_order_status'];
    pharmacyRestockNotificationStatus = json['pharmacy_restock_notification_status'] == 1;
    cookiesText = json['cookies_text'];
    homeDeliveryStatus = json['home_delivery_status'];
    takeawayStatus = json['takeaway_status'];
    partialPaymentStatus = json['partial_payment_status'] == 1;
    partialPaymentMethod = json['partial_payment_method'];
    additionalChargeStatus = json['additional_charge_status'] == 1;
    additionalChargeName = json['additional_charge_name'];
    additionCharge = json['additional_charge']?.toDouble() ?? 0;
    if (json['active_payment_method_list'] != null) {
      activePaymentMethodList = <PaymentBody>[];
      json['active_payment_method_list'].forEach((v) {
        activePaymentMethodList!.add(PaymentBody.fromJson(v));
      });
    }
    digitalPaymentInfo = json['digital_payment_info'] != null ? DigitalPaymentInfo.fromJson(json['digital_payment_info']) : null;
    validationConfig = json['validation_config'] != null ? ValidationConfig.fromJson(json['validation_config']) : null;
    addFundStatus = json['add_fund_status'] == 1;
    offlinePaymentStatus = json['offline_payment_status'] == 1;
    guestCheckoutStatus = json['guest_checkout_status'] == 1;
    adminCommission = json['admin_commission']?.toDouble();
    subscriptionFreeTrialDays = json['subscription_free_trial_days'];
    subscriptionFreeTrialStatus = json['subscription_free_trial_status'] == 1 ? true : false;
    subscriptionBusinessModel = json['subscription_business_model'];
    commissionBusinessModel = json['commission_business_model'];
    subscriptionFreeTrialType = json['subscription_free_trial_type'];
    countryPickerStatus = json['country_picker_status'] == 1;
    firebaseOtpVerification = json['firebase_otp_verification'] == 1;
    centralizeLoginSetup = json['centralize_login'] != null ? CentralizeLoginSetup.fromJson(json['centralize_login']) : null;
    vehicleDistanceMinPrice = json['vehicle_distance_min']?.toDouble();
    vehicleHourlyMinPrice = json['vehicle_hourly_min']?.toDouble();
    vehicleDayWiseMinPrice = json['vehicle_day_wise_min']?.toDouble();
    adminFreeDelivery = json['admin_free_delivery'] != null ? AdminFreeDelivery.fromJson(json['admin_free_delivery']) : null;
    isSmsActive = json['is_sms_active'];
    isMailActive = json['is_mail_active'];
    parcelCancellationStatus = json['parcel_cancellation_status'];
    parcelCancellationBasicSetup = json['parcel_cancellation_basic_setup'] != null ? ParcelCancellationBasicSetup.fromJson(json['parcel_cancellation_basic_setup']) : null;
    parcelReturnTimeFee = json['parcel_return_time_fee'] != null ? ParcelReturnTimeFee.fromJson(json['parcel_return_time_fee']) : null;
    websocketEnabled = TypeConverterHelper.getBool(json['websocket_status']);
    websocketUrl = json['websocket_url'];
    webSocketPort = int.tryParse('${json['websocket_port']}');
    webSocketKey = json['websocket_key'];
    webSocketScheme = json['websocket_scheme'];

    safetyFeatureStatus = json['safety_feature_status'] == 1;
    safetyFeatureMinimumTripDelayTime = json['ride_safety_delay_time'];
    safetyFeatureMinimumTripDelayTimeType = json['ride_safety_delay_time_format'];
    afterTripCompleteSafetyFeatureActiveStatus = json['safety_feature_after_ride_complete_status'] == 1;
    afterTripCompleteSafetyFeatureSetTime = int.tryParse(json['safety_feature_after_ride_complete_time'].toString());
    afterTripCompleteSafetyFeatureSetTimeFormat = json['safety_feature_after_ride_complete_time_format'];
    safetyFeatureEmergencyGovtNumber = json['emergency_govt_number'];

    reviewStatus = json['review_status'];
    popularTips = json['popular_tips'];
    riderTipsStatus = TypeConverterHelper.getBool(json['rider_tips_status']);
    if(json['ride_search_radius'] != null){
      try{
        searchRadius = JsonReader.toDouble(json['ride_search_radius']);
      }catch(e){
        searchRadius = double.parse(json['ride_search_radius'].toString());
      }
    }
    otpConfirmationForTrip = json['ride_otp_confirmation'] == 1;
    minBookingAmount = double.tryParse('${json['min_booking_amount']}');
    maxBookingAmount = double.tryParse('${json['max_booking_amount']}');
    scheduleBooking = int.tryParse('${json['schedule_booking']}');
    directProviderBooking = int.tryParse('${json['direct_provider_booking']}');
    serviceAtProviderLocation = int.tryParse(json['service_at_provider_place'].toString());
    repeatBooking = int.tryParse(json['repeat_booking'].toString());
    instantBooking = int.tryParse(json['instant_booking'].toString());
    advanceBooking= json['advanced_booking'] != null ? AdvanceBooking.fromJson(json['advanced_booking']) : null;
    if (json['confirm_otp_for_complete_service'] != null) {
      confirmationOtpStatus= json['confirm_otp_for_complete_service'] == 1 ? true : false;
    }
    bidingStatus = int.tryParse('${json['bidding_status']}');
    referralEarningStatus = int.tryParse(json['rider_referral_earning_status'].toString());
    if(json['rider_completion_radius'] != null){
      try{
        completionRadius = JsonReader.toDouble(json['rider_completion_radius']);
      }catch(e){
        completionRadius = double.parse(json['rider_completion_radius'].toString());
      }
    }
    dmReferralData = json['dm_referral_data'] != null ? ReferralData.fromJson(json['dm_referral_data']) : null;
    riderReferralData = json['rider_referral_data'] != null ? ReferralData.fromJson(json['rider_referral_data']) : null;
    customerRoutePreference = json['customer_route_preference'];
    repeatOrderOption = json['repeat_order_option'];
    repeatOrderStatus = json['repeat_order_status'];
    monthlyOrderRemainder = json['monthly_order_reminder'];
    maintenanceModeData = json['maintenance_mode_data'] != null ? MaintenanceModeData.fromJson(json['maintenance_mode_data']) : null;
    proMemberStatus = TypeConverterHelper.getBool(json['pro_member_status']);
    aiChatStatus = TypeConverterHelper.getBool(json['ai_chat_status']);
    systemTaxIncludeStatus = json['system_tax_include_status'];
    serviceModule = json['service_module'] != null ? ServiceModuleConfig.fromJson(json['service_module']) : null;
    superAppFeatures = json['superapp_features'] != null ? SuperAppFeatures.fromJson(json['superapp_features']) : null;
    verifiedStoreStatus = TypeConverterHelper.getBool(json['verified_store_status']);
    productBundleStatus = TypeConverterHelper.getBool(json['product_bundle_status']);
    if (json['product_bundle_module_types'] != null) {
      productBundleModuleTypes = <String>[];
      json['product_bundle_module_types'].forEach((v) {
        productBundleModuleTypes!.add(v.toString());
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (superAppFeatures != null) {
      data['superapp_features'] = superAppFeatures!.toJson();
    }
    data['business_name'] = businessName;
    data['logo_full_url'] = logoFullUrl;
    data['address'] = address;
    data['phone'] = phone;
    data['email'] = email;
    data['country'] = country;
    if (defaultLocation != null) {
      data['default_location'] = defaultLocation!.toJson();
    }
    data['currency_symbol'] = currencySymbol;
    data['currency_symbol_direction'] = currencySymbolDirection;
    data['app_minimum_version_android'] = appMinimumVersionAndroid;
    data['app_url_android'] = appUrlAndroid;
    data['app_minimum_version_ios'] = appMinimumVersionIos;
    data['app_url_ios'] = appUrlIos;
    data['customer_verification'] = customerVerification;
    data['schedule_order'] = scheduleOrder;
    data['order_delivery_verification'] = orderDeliveryVerification;
    data['cash_on_delivery'] = cashOnDelivery;
    data['digital_payment'] = digitalPayment;
    data['per_km_shipping_charge'] = perKmShippingCharge;
    data['minimum_shipping_charge'] = minimumShippingCharge;
    data['demo'] = demo;
    data['maintenance_mode'] = maintenanceMode;
    data['order_confirmation_model'] = orderConfirmationModel;
    data['show_dm_earning'] = showDmEarning;
    data['canceled_by_deliveryman'] = canceledByDeliveryman;
    data['timeformat'] = timeformat;
    if (language != null) {
      data['language'] = language!.map((v) => v.toJson()).toList();
    }
    data['toggle_veg_non_veg'] = toggleVegNonVeg;
    data['toggle_dm_registration'] = toggleDmRegistration;
    data['toggle_store_registration'] = toggleStoreRegistration;
    data['schedule_order_slot_duration'] = scheduleOrderSlotDuration;
    data['digit_after_decimal_point'] = digitAfterDecimalPoint;
    if (module != null) {
      data['module'] = module!.toJson();
    }
    if (moduleConfig != null) {
      data['module_config'] = moduleConfig!.toJson();
    }
    data['parcel_per_km_shipping_charge'] = parcelPerKmShippingCharge;
    data['parcel_minimum_shipping_charge'] = parcelMinimumShippingCharge;
    if (landingPageSettings != null) {
      data['landing_page_settings'] = landingPageSettings!.toJson();
    }
    if (socialMedia != null) {
      data['social_media'] = socialMedia!.map((v) => v.toJson()).toList();
    }
    data['footer_text'] = footerText;
    if (downloadUserAppLinks != null) {
      data['landing_page_links'] = downloadUserAppLinks!.toJson();
    }
    data['loyalty_point_exchange_rate'] = loyaltyPointExchangeRate;
    data['loyalty_point_item_purchase_point'] = loyaltyPointItemPurchasePoint;
    data['loyalty_point_status'] = loyaltyPointStatus;
    data['loyalty_point_minimum_point'] = minimumPointToTransfer;
    data['customer_wallet_status'] = customerWalletStatus;
    data['dm_tips_status'] = dmTipsStatus;
    data['ref_earning_status'] = refEarningStatus;
    data['ref_earning_exchange_rate'] = refEarningExchangeRate;
    data['refund_active_status'] = refundActiveStatus;
    if (socialLogin != null) {
      data['social_login'] = socialLogin!.map((v) => v.toJson()).toList();
    }
    if (appleLogin != null) {
      data['apple_login'] = appleLogin!.map((v) => v.toJson()).toList();
    }
    data['cookies_text'] = cookiesText;
    data['home_delivery_status'] = homeDeliveryStatus;
    data['takeaway_status'] = takeawayStatus;
    data['partial_payment_status'] = partialPaymentStatus;
    data['partial_payment_method'] = partialPaymentMethod;
    data['additional_charge_status'] = additionalChargeStatus;
    data['additional_charge_name'] = additionalChargeName;
    data['additional_charge'] = additionCharge;
    if (activePaymentMethodList != null) {
      data['active_payment_method_list'] = activePaymentMethodList!.map((v) => v.toJson()).toList();
    }
    if (digitalPaymentInfo != null) {
      data['digital_payment_info'] = digitalPaymentInfo!.toJson();
    }
    if (validationConfig != null) {
      data['validation_config'] = validationConfig!.toJson();
    }
    data['add_fund_status'] = addFundStatus;
    data['offline_payment_status'] = offlinePaymentStatus;
    data['guest_checkout_status'] = guestCheckoutStatus;
    data['admin_commission'] = adminCommission;
    data['subscription_free_trial_days'] = subscriptionFreeTrialDays;
    data['subscription_free_trial_status'] = subscriptionFreeTrialStatus;
    data['subscription_business_model'] = subscriptionBusinessModel;
    data['commission_business_model'] = commissionBusinessModel;
    data['subscription_free_trial_type'] = subscriptionFreeTrialType;
    data['country_picker_status'] = countryPickerStatus;
    data['firebase_otp_verification'] = firebaseOtpVerification;
    if (centralizeLoginSetup != null) {
      data['centralize_login'] = centralizeLoginSetup!.toJson();
    }
    data['vehicle_distance_min'] = vehicleDistanceMinPrice;
    data['vehicle_hourly_min'] = vehicleHourlyMinPrice;
    data['vehicle_day_wise_min'] = vehicleDayWiseMinPrice;
    if (adminFreeDelivery != null) {
      data['admin_free_delivery'] = adminFreeDelivery!.toJson();
    }
    data['is_sms_active'] = isSmsActive;
    data['is_mail_active'] = isMailActive;
    data['parcel_cancellation_status'] = parcelCancellationStatus;
    if (parcelCancellationBasicSetup != null) {
      data['parcel_cancellation_basic_setup'] = parcelCancellationBasicSetup!.toJson();
    }
    if (parcelReturnTimeFee != null) {
      data['parcel_return_time_fee'] = parcelReturnTimeFee!.toJson();
    }
    data['customer_route_preference'] = customerRoutePreference;
    data['repeat_order_option'] = repeatOrderOption;
    data['repeat_order_status'] = repeatOrderStatus;
    data['monthly_order_reminder'] = monthlyOrderRemainder;
    if (maintenanceModeData != null) {
      data['maintenance_mode_data'] = maintenanceModeData!.toJson();
    }
    data['pro_member_status'] = proMemberStatus;
    data['rider_tips_status'] = riderTipsStatus;
    data['system_tax_include_status'] = systemTaxIncludeStatus;
    if (serviceModule != null) {
      data['service_module'] = serviceModule!.toJson();
    }
    data['verified_store_status'] = verifiedStoreStatus;
    data['product_bundle_status'] = productBundleStatus;
    if (productBundleModuleTypes != null) {
      data['product_bundle_module_types'] = productBundleModuleTypes;
    }
    return data;
  }
}

class ServiceModuleConfig {
  bool? scheduleTimeRestrictionStatus;
  int? scheduleTimeRestrictionValue;
  String? scheduleTimeRestrictionUnit;
  bool? biddingSystem;
  int? postValidationDays;
  bool? otpForCompleteService;
  bool? rebookingOption;
  bool? providerVerifiedBadge;

  ServiceModuleConfig({
    this.scheduleTimeRestrictionStatus, this.scheduleTimeRestrictionValue, this.scheduleTimeRestrictionUnit, this.biddingSystem, this.postValidationDays,
    this.otpForCompleteService, this.rebookingOption, this.providerVerifiedBadge,
  });

  ServiceModuleConfig.fromJson(Map<String, dynamic> json) {
    scheduleTimeRestrictionStatus = TypeConverterHelper.getBool(json['schedule_time_restriction_status']);
    scheduleTimeRestrictionValue = int.tryParse('${json['schedule_time_restriction_value']}');
    scheduleTimeRestrictionUnit = json['schedule_time_restriction_unit'];
    biddingSystem = TypeConverterHelper.getBool(json['bidding_system']);
    postValidationDays = int.tryParse('${json['post_validation_days']}');
    otpForCompleteService = TypeConverterHelper.getBool(json['otp_for_complete_service']);
    rebookingOption = TypeConverterHelper.getBool(json['rebooking_option']);
    providerVerifiedBadge = TypeConverterHelper.getBool(json['provider_verified_badge']);
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['schedule_time_restriction_status'] = scheduleTimeRestrictionStatus;
    data['schedule_time_restriction_value'] = scheduleTimeRestrictionValue;
    data['schedule_time_restriction_unit'] = scheduleTimeRestrictionUnit;
    data['bidding_system'] = biddingSystem;
    data['post_validation_days'] = postValidationDays;
    data['otp_for_complete_service'] = otpForCompleteService;
    data['rebooking_option'] = rebookingOption;
    data['provider_verified_badge'] = providerVerifiedBadge;
    return data;
  }
}

class DefaultLocation {
  String? lat;
  String? lng;

  DefaultLocation({this.lat, this.lng});

  DefaultLocation.fromJson(Map<String, dynamic> json) {
    lat = json['lat'];
    lng = json['lng'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['lat'] = lat;
    data['lng'] = lng;
    return data;
  }
}

class Language {
  String? key;
  String? value;

  Language({this.key, this.value});

  Language.fromJson(Map<String, dynamic> json) {
    key = json['key'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['key'] = key;
    data['value'] = value;
    return data;
  }
}

class ModuleConfig {
  List<String>? moduleType;
  Module? module;

  ModuleConfig({this.moduleType, this.module});

  ModuleConfig.fromJson(Map<String, dynamic> json) {
    moduleType = json['module_type'].cast<String>();
    module = json[moduleType![0]] != null ? Module.fromJson(json[moduleType![0]]) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['module_type'] = moduleType;
    if (module != null) {
      data[moduleType![0]] = module!.toJson();
    }
    return data;
  }
}

class Module {
  bool? orderPlaceToScheduleInterval;
  bool? addOn;
  bool? stock;
  bool? vegNonVeg;
  bool? unit;
  bool? orderAttachment;
  bool? showRestaurantText;
  bool? isParcel;
  bool? isTaxi;
  bool? isRide;
  bool? newVariation;
  String? description;

  Module({
    this.orderPlaceToScheduleInterval,
    this.addOn,
    this.stock,
    this.vegNonVeg,
    this.unit,
    this.orderAttachment,
    this.showRestaurantText,
    this.isParcel,
    this.isTaxi,
    this.isRide,
    this.newVariation,
    this.description,
  });

  Module.fromJson(Map<String, dynamic> json) {
    orderPlaceToScheduleInterval = json['order_place_to_schedule_interval'];
    addOn = json['add_on'];
    stock = json['stock'];
    vegNonVeg = json['veg_non_veg'];
    unit = json['unit'];
    orderAttachment = json['order_attachment'];
    showRestaurantText = json['show_restaurant_text'];
    isParcel = json['is_parcel'];
    isTaxi = json['is_taxi']?? false;
    isRide = json['is_ride']?? false;
    newVariation = json['new_variation'];
    description = json['description'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['order_place_to_schedule_interval'] = orderPlaceToScheduleInterval;
    data['add_on'] = addOn;
    data['stock'] = stock;
    data['veg_non_veg'] = vegNonVeg;
    data['unit'] = unit;
    data['order_attachment'] = orderAttachment;
    data['show_restaurant_text'] = showRestaurantText;
    data['is_parcel'] = isParcel;
    data['is_taxi'] = isTaxi;
    data['new_variation'] = newVariation;
    data['description'] = description;
    return data;
  }
}

class LandingPageSettings {
  String? mobileAppSectionImage;
  String? topContentImage;

  LandingPageSettings({this.mobileAppSectionImage, this.topContentImage});

  LandingPageSettings.fromJson(Map<String, dynamic> json) {
    mobileAppSectionImage = json['mobile_app_section_image'];
    topContentImage = json['top_content_image'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['mobile_app_section_image'] = mobileAppSectionImage;
    data['top_content_image'] = topContentImage;
    return data;
  }
}

class SocialMedia {
  int? id;
  String? name;
  String? link;
  int? status;

  SocialMedia({
    this.id,
    this.name,
    this.link,
    this.status,
  });

  SocialMedia.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    link = json['link'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['link'] = link;
    data['status'] = status;
    return data;
  }
}

class DownloadUserAppLinks {
  String? playStoreUrlStatus;
  String? playStoreUrl;
  String? appleStoreUrlStatus;
  String? appleStoreUrl;

  DownloadUserAppLinks({
    this.playStoreUrlStatus,
    this.playStoreUrl,
    this.appleStoreUrlStatus,
    this.appleStoreUrl,
  });

  DownloadUserAppLinks.fromJson(Map<String, dynamic> json) {
    playStoreUrlStatus = json['playstore_url_status'].toString();
    playStoreUrl = json['playstore_url'];
    appleStoreUrlStatus = json['apple_store_url_status'].toString();
    appleStoreUrl = json['apple_store_url'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['playstore_url_status'] = playStoreUrlStatus;
    data['playstore_url'] = playStoreUrl;
    data['apple_store_url_status'] = appleStoreUrlStatus;
    data['apple_store_url'] = appleStoreUrl;
    return data;
  }
}

class SocialLogin {
  String? loginMedium;
  bool? status;
  String? clientId;
  String? redirectUrl;

  SocialLogin({this.loginMedium, this.status, this.clientId, this.redirectUrl});

  SocialLogin.fromJson(Map<String, dynamic> json) {
    loginMedium = json['login_medium'];
    status = json['status'];
    clientId = json['client_id'];
    redirectUrl = json['redirect_url_flutter'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['login_medium'] = loginMedium;
    data['status'] = status;
    data['client_id'] = clientId;
    data['redirect_url_flutter'] = redirectUrl;
    return data;
  }
}

class PaymentBody {
  String? getWay;
  String? getWayTitle;
  String? getWayImageFullUrl;

  PaymentBody({this.getWay, this.getWayTitle, this.getWayImageFullUrl});

  PaymentBody.fromJson(Map<String, dynamic> json) {
    getWay = json['gateway'];
    getWayTitle = json['gateway_title'];
    getWayImageFullUrl = json['gateway_image_full_url'] ?? '';
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['gateway'] = getWay;
    data['gateway_title'] = getWayTitle;
    data['gateway_image_full_url'] = getWayImageFullUrl;
    return data;
  }
}

class DigitalPaymentInfo {
  bool? digitalPayment;
  bool? pluginPaymentGateways;
  bool? defaultPaymentGateways;

  DigitalPaymentInfo({this.digitalPayment, this.pluginPaymentGateways, this.defaultPaymentGateways});

  DigitalPaymentInfo.fromJson(Map<String, dynamic> json) {
    digitalPayment =  json['digital_payment'];
    pluginPaymentGateways = json['plugin_payment_gateways'];
    defaultPaymentGateways = json['default_payment_gateways'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['digital_payment'] = digitalPayment;
    data['plugin_payment_gateways'] = pluginPaymentGateways;
    data['default_payment_gateways'] = defaultPaymentGateways;
    return data;
  }
}

class ValidationConfig {
 String? imageFormat;
 String? imageExtension;
 String? imageFormatForValidation;
 String? videoFormat;
 String? videoExtension;
 int? productVideoMaxFileSize;
 String? documentFormat;
 String? documentExtension;
 String? audioFormat;
 String? audioExtension;
 String? fileFormat;
 String? fileFormatForImagePicker;
 String? fileExtension;
 int? maxFileSize;

  ValidationConfig({this.imageFormat, this.imageExtension, this.imageFormatForValidation, this.videoFormat,
    this.videoExtension, this.productVideoMaxFileSize, this.documentFormat, this.documentExtension, this.audioFormat,
    this.audioExtension, this.fileFormat, this.fileFormatForImagePicker, this.fileExtension, this.maxFileSize});

  ValidationConfig.fromJson(Map<String, dynamic> json) {
    imageFormat = json['image_format'];
    imageExtension = json['image_extension'];
    imageFormatForValidation = json['image_format_for_validation'];
    videoFormat = json['video_format'];
    videoExtension = json['video_extension'];
    productVideoMaxFileSize = json['product_video_max_file_size'];
    documentFormat = json['document_format'];
    documentExtension = json['document_extension'];
    audioFormat = json['audio_format'];
    audioExtension = json['audio_extension'];
    fileFormat = json['file_format'];
    fileFormatForImagePicker = json['file_format_for_image_picker'];
    fileExtension = json['file_extension'];
    maxFileSize = json['max_file_size'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['image_format'] = imageFormat;
    data['image_extension'] = imageExtension;
    data['image_format_for_validation'] = imageFormatForValidation;
    data['video_format'] = videoFormat;
    data['video_extension'] = videoExtension;
    data['product_video_max_file_size'] = productVideoMaxFileSize;
    data['document_format'] = documentFormat;
    data['document_extension'] = documentExtension;
    data['audio_format'] = audioFormat;
    data['audio_extension'] = audioExtension;
    data['file_format'] = fileFormat;
    data['file_format_for_image_picker'] = fileFormatForImagePicker;
    data['file_extension'] = fileExtension;
    data['max_file_size'] = maxFileSize;
    return data;
  }
}

class CentralizeLoginSetup {
  bool? manualLoginStatus;
  bool? otpLoginStatus;
  bool? socialLoginStatus;
  bool? googleLoginStatus;
  bool? facebookLoginStatus;
  bool? appleLoginStatus;
  bool? emailVerificationStatus;
  bool? phoneVerificationStatus;

  CentralizeLoginSetup({
    this.manualLoginStatus,
    this.otpLoginStatus,
    this.socialLoginStatus,
    this.googleLoginStatus,
    this.facebookLoginStatus,
    this.appleLoginStatus,
    this.emailVerificationStatus,
    this.phoneVerificationStatus,
  });

  CentralizeLoginSetup.fromJson(Map<String, dynamic> json) {
    manualLoginStatus = json['manual_login_status'] == 1;
    otpLoginStatus = json['otp_login_status'] == 1;
    socialLoginStatus = json['social_login_status'] == 1;
    googleLoginStatus = json['google_login_status'] == 1;
    facebookLoginStatus = json['facebook_login_status'] == 1;
    appleLoginStatus = json['apple_login_status'] == 1;
    emailVerificationStatus = json['email_verification_status'] == 1;
    phoneVerificationStatus = json['phone_verification_status'] == 1;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['manual_login_status'] = manualLoginStatus;
    data['otp_login_status'] = otpLoginStatus;
    data['social_login_status'] = socialLoginStatus;
    data['google_login_status'] = googleLoginStatus;
    data['facebook_login_status'] = facebookLoginStatus;
    data['apple_login_status'] = appleLoginStatus;
    data['email_verification_status'] = emailVerificationStatus;
    data['phone_verification_status'] = phoneVerificationStatus;
    return data;
  }
}

class AdminFreeDelivery {
  bool? status;
  String? type;
  double? freeDeliveryOver;

  AdminFreeDelivery({this.status, this.type, this.freeDeliveryOver});

  AdminFreeDelivery.fromJson(Map<String, dynamic> json) {
    status = json['status'];
    type = json['type'];
    freeDeliveryOver = json['free_delivery_over']?.toDouble();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['type'] = type;
    data['free_delivery_over'] = freeDeliveryOver;
    return data;
  }
}

class ParcelCancellationBasicSetup {
  String? returnFeeStatus;
  String? returnFee;

  ParcelCancellationBasicSetup({this.returnFeeStatus, this.returnFee});

  ParcelCancellationBasicSetup.fromJson(Map<String, dynamic> json) {
    returnFeeStatus = json['return_fee_status'];
    returnFee = json['return_fee'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['return_fee_status'] = returnFeeStatus;
    data['return_fee'] = returnFee;
    return data;
  }
}

class ParcelReturnTimeFee {
  String? status;
  String? parcelReturnTime;
  String? returnTimeType;
  String? returnFeeForDm;

  ParcelReturnTimeFee({this.status, this.parcelReturnTime, this.returnTimeType, this.returnFeeForDm});

  ParcelReturnTimeFee.fromJson(Map<String, dynamic> json) {
    status = json['status']?.toString();
    parcelReturnTime = json['parcel_return_time'];
    returnTimeType = json['return_time_type'];
    returnFeeForDm = json['return_fee_for_dm'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['status'] = status;
    data['parcel_return_time'] = parcelReturnTime;
    data['return_time_type'] = returnTimeType;
    data['return_fee_for_dm'] = returnFeeForDm;
    return data;
  }
}

class AdvanceBooking {
  int? advancedBookingRestrictionValue;
  int? advancedBookingRestrictionValueStatus;
  String? advancedBookingRestrictionType;

  AdvanceBooking({
    this.advancedBookingRestrictionValue,
    this.advancedBookingRestrictionType,
    this.advancedBookingRestrictionValueStatus,
  });

  AdvanceBooking.fromJson(Map<String, dynamic> json) {
    advancedBookingRestrictionValue = json['advanced_booking_restriction_value'];
    advancedBookingRestrictionValueStatus =
        int.tryParse('${json['advanced_booking_restriction_value_status']}');
    advancedBookingRestrictionType = json['advanced_booking_restriction_type'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['advanced_booking_restriction_value'] =
        advancedBookingRestrictionValue;
    data['advanced_booking_restriction_value_status'] =
        advancedBookingRestrictionValueStatus;
    data['advanced_booking_restriction_type'] =
        advancedBookingRestrictionType;
    return data;
  }
}

class ReferralData {
  bool? referralStatus;
  double? referralAmount;


  ReferralData({this.referralStatus, this.referralAmount});

  ReferralData.fromJson(Map<String, dynamic> json) {
    referralStatus = json['referal_status'];
    referralAmount = json['referal_amount']?.toDouble();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['referal_status'] = referralStatus;
    data['referal_amount'] = referralAmount;
    return data;
  }
}

class MaintenanceModeData {
  List<String>? maintenanceSystemSetup;
  MaintenanceDurationSetup? maintenanceDurationSetup;
  MaintenanceMessageSetup? maintenanceMessageSetup;

  MaintenanceModeData({this.maintenanceSystemSetup, this.maintenanceDurationSetup, this.maintenanceMessageSetup});

  MaintenanceModeData.fromJson(Map<String, dynamic> json) {
    if (json['maintenance_system_setup'] != null) {
      maintenanceSystemSetup = <String>[];
      json['maintenance_system_setup'].forEach((v) {
        maintenanceSystemSetup!.add(v.toString());
      });
    }
    maintenanceDurationSetup = json['maintenance_duration_setup'] != null ? MaintenanceDurationSetup.fromJson(json['maintenance_duration_setup']) : null;
    maintenanceMessageSetup = json['maintenance_message_setup'] != null ? MaintenanceMessageSetup.fromJson(json['maintenance_message_setup']) : null;
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (maintenanceSystemSetup != null) {
      data['maintenance_system_setup'] = maintenanceSystemSetup;
    }
    if (maintenanceDurationSetup != null) {
      data['maintenance_duration_setup'] = maintenanceDurationSetup!.toJson();
    }
    if (maintenanceMessageSetup != null) {
      data['maintenance_message_setup'] = maintenanceMessageSetup!.toJson();
    }
    return data;
  }
}

class MaintenanceDurationSetup {
  String? maintenanceDuration;
  String? startDate;
  String? endDate;

  MaintenanceDurationSetup({this.maintenanceDuration, this.startDate, this.endDate});

  MaintenanceDurationSetup.fromJson(Map<String, dynamic> json) {
    maintenanceDuration = json['maintenance_duration'];
    startDate = json['start_date'];
    endDate = json['end_date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['maintenance_duration'] = maintenanceDuration;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    return data;
  }
}

class MaintenanceMessageSetup {
  int? businessNumber;
  int? businessEmail;
  String? maintenanceMessage;
  String? messageBody;

  MaintenanceMessageSetup({this.businessNumber, this.businessEmail, this.maintenanceMessage, this.messageBody});

  MaintenanceMessageSetup.fromJson(Map<String, dynamic> json) {
    businessNumber = json['business_number'];
    businessEmail = json['business_email'];
    maintenanceMessage = json['maintenance_message'];
    messageBody = json['message_body'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['business_number'] = businessNumber;
    data['business_email'] = businessEmail;
    data['maintenance_message'] = maintenanceMessage;
    data['message_body'] = messageBody;
    return data;
  }
}
class RentalTripTypes {
  RentalFlow? driverDriven;
  RentalFlow? selfDriven;

  RentalTripTypes.fromJson(Map<String, dynamic> json) {
    driverDriven = json['driver_driven'] != null ? RentalFlow.fromJson(json['driver_driven']) : null;
    selfDriven = json['self_driven'] != null ? RentalFlow.fromJson(json['self_driven']) : null;
  }
}

class RentalFlow {
  bool bookable = false;
  List<String> types = [];
  int? depositProcessingDays;

  RentalFlow.fromJson(Map<String, dynamic> json) {
    bookable = json['bookable'] ?? false;
    types = ((json['types'] as List?) ?? []).map((type) => type.toString()).toList();
    depositProcessingDays = json['deposit_processing_days'];
  }
}

class SuperAppFeatures {
  bool voiceFirstUx = true;
  bool c2cClassifieds = true;
  bool liveSelling = true;
  bool escrowEnabled = true;
  int escrowHoldHours = 48;
  bool lowDataVideo = true;
  int voiceAddressMaxSec = 15;
  bool quickOfferEnabled = true;
  bool intercityHubEnabled = true;
  String defaultVoiceLang = 'fr';
  bool introVideoEnabled = true;
  String? introVideoUrl;
  Map<String, String> introAudioUrls = const <String, String>{};

  SuperAppFeatures({
    this.voiceFirstUx = true,
    this.c2cClassifieds = true,
    this.liveSelling = true,
    this.escrowEnabled = true,
    this.escrowHoldHours = 48,
    this.lowDataVideo = true,
    this.voiceAddressMaxSec = 15,
    this.quickOfferEnabled = true,
    this.intercityHubEnabled = true,
    this.defaultVoiceLang = 'fr',
    this.introVideoEnabled = true,
    this.introVideoUrl,
    this.introAudioUrls = const <String, String>{},
  });

  SuperAppFeatures.fromJson(Map<String, dynamic> json) {
    voiceFirstUx = json['voice_first_ux'] == null ? true : TypeConverterHelper.getBool(json['voice_first_ux']);
    c2cClassifieds = json['c2c_classifieds'] == null ? true : TypeConverterHelper.getBool(json['c2c_classifieds']);
    liveSelling = json['live_selling'] == null ? true : TypeConverterHelper.getBool(json['live_selling']);
    escrowEnabled = json['escrow_enabled'] == null ? true : TypeConverterHelper.getBool(json['escrow_enabled']);
    escrowHoldHours = int.tryParse(json['escrow_hold_hours']?.toString() ?? '') ?? 48;
    lowDataVideo = json['low_data_video'] == null ? true : TypeConverterHelper.getBool(json['low_data_video']);
    voiceAddressMaxSec = int.tryParse(json['voice_address_max_sec']?.toString() ?? '') ?? 15;
    quickOfferEnabled = json['quick_offer_enabled'] == null ? true : TypeConverterHelper.getBool(json['quick_offer_enabled']);
    intercityHubEnabled = json['intercity_hub_enabled'] == null ? true : TypeConverterHelper.getBool(json['intercity_hub_enabled']);
    defaultVoiceLang = json['default_voice_lang']?.toString() ?? 'fr';
    introVideoEnabled = json['intro_video_enabled'] == null ? true : TypeConverterHelper.getBool(json['intro_video_enabled']);
    final String? rawVideoUrl = json['intro_video_url']?.toString().trim();
    introVideoUrl = (rawVideoUrl != null && rawVideoUrl.isNotEmpty) ? rawVideoUrl : null;
    final dynamic rawAudioMap = json['intro_audio_urls'];
    if (rawAudioMap is Map) {
      final Map<String, String> parsed = <String, String>{};
      rawAudioMap.forEach((dynamic k, dynamic v) {
        final String key = k?.toString().trim() ?? '';
        final String val = v?.toString().trim() ?? '';
        if (key.isNotEmpty && val.isNotEmpty) {
          parsed[key] = val;
        }
      });
      introAudioUrls = parsed;
    } else {
      introAudioUrls = const <String, String>{};
    }
  }

  Map<String, dynamic> toJson() => {
    'voice_first_ux': voiceFirstUx,
    'c2c_classifieds': c2cClassifieds,
    'live_selling': liveSelling,
    'escrow_enabled': escrowEnabled,
    'escrow_hold_hours': escrowHoldHours,
    'low_data_video': lowDataVideo,
    'voice_address_max_sec': voiceAddressMaxSec,
    'quick_offer_enabled': quickOfferEnabled,
    'intercity_hub_enabled': intercityHubEnabled,
    'default_voice_lang': defaultVoiceLang,
    'intro_video_enabled': introVideoEnabled,
    'intro_video_url': introVideoUrl,
    'intro_audio_urls': introAudioUrls,
  };
}
