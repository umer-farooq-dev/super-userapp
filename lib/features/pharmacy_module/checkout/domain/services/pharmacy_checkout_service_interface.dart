import 'package:get/get_connect/http/src/response/response.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart/features/cart/domain/models/cart_model.dart';
import 'package:sixam_mart/common/models/config_model.dart';
import 'package:sixam_mart/features/checkout/domain/models/place_order_body_model.dart';
import 'package:sixam_mart/features/location/domain/models/zone_response_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/pharmacy_checkout_source.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/prescription_request_body_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/saved_prescription_model.dart';
import 'package:sixam_mart/features/pro/domain/models/pro_active_offer_model.dart';
import 'package:sixam_mart/features/profile/domain/models/userinfo_model.dart';
import 'package:sixam_mart/features/store/domain/models/store_model.dart';

abstract class PharmacyCheckoutServiceInterface {
  Future<Response> sendPrescriptionRequest(PrescriptionRequestBodyModel body, List<XFile> images);
  Future<List<SavedPrescriptionModel>?> getSavedPrescriptionImages();
  Future<Response> storeSavedPrescriptionImages(List<XFile> images);
  Future<Response> deleteSavedPrescriptionImages();
  int? storeId(PharmacyCheckoutSource source);
  double itemPrice(PharmacyCheckoutSource source);
  double itemDiscount(PharmacyCheckoutSource source, Store? store);
  double bundleSaving(PharmacyCheckoutSource source);
  double bundleNetAmount(PharmacyCheckoutSource source);
  List<OnlineCart> orderRows(PharmacyCheckoutSource source, {bool isRepeat = false});
  bool isBuyNow(PharmacyCheckoutSource source);
  bool canOrderMonthly(PharmacyCheckoutSource source);
  List<CartModel> prescriptionCartItems(PharmacyCheckoutSource source);
  DateTime? offerEndsAt(PharmacyCheckoutSource source);
  bool hasItemUnavailableBetween(PharmacyCheckoutSource source, DateTime? start, DateTime? end);
  ({double charge, double surgeAmount, double extraCharge}) originalDeliveryCharge({required Store? store, required Pivot? moduleData,
    required double? distance, required double? extraCharge, double? surgePrice, String? surgePriceType});
  bool isFreeDelivery({required String? orderType, required Store? store, required AdminFreeDelivery? adminFreeDelivery,
    required double orderAmount, required bool couponFreeDelivery, required bool guestWithoutAddress});
  double referralDiscount({required UserInfoModel? user, required double base, required double discount, required double couponDiscount});
  double proDiscount({required ProActiveBenefit? benefit, required double subTotal, required double discount, required double couponDiscount});
  double proDeliveryDiscount({required ProActiveBenefit? benefit, required double base, required double deliveryCharge});
  double total({required double subTotal, required double deliveryCharge, required double discount, required double couponDiscount,
    required double tax, required bool taxIncluded, required double tips, required double additionalCharge});
}

// SUMMARY
// Contract for the pharmacy checkout: sending a prescription request, managing the saved prescription
// library, and pricing an order from whichever source it was opened with, from items and delivery fee
// to referral and Pro discounts, the total, the order rows and the per-source rules.
