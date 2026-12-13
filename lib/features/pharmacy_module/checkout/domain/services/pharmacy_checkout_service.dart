import 'package:get/get_connect/http/src/response/response.dart';
import 'package:image_picker/image_picker.dart';
import 'package:sixam_mart/api/api_client.dart';
import 'package:sixam_mart/common/models/config_model.dart';
import 'package:sixam_mart/features/cart/domain/models/cart_model.dart';
import 'package:sixam_mart/features/checkout/domain/models/place_order_body_model.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/location/domain/models/zone_response_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/pharmacy_checkout_source.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/prescription_request_body_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/saved_prescription_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/repositories/pharmacy_checkout_repository_interface.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/services/pharmacy_checkout_service_interface.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/models/prescription_request_model.dart';
import 'package:sixam_mart/features/pro/domain/models/pro_active_offer_model.dart';
import 'package:sixam_mart/features/profile/domain/models/userinfo_model.dart';
import 'package:sixam_mart/features/store/domain/models/store_model.dart';
import 'package:sixam_mart/helper/bundle_amount_helper.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';

class PharmacyCheckoutService implements PharmacyCheckoutServiceInterface {
  final PharmacyCheckoutRepositoryInterface pharmacyCheckoutRepositoryInterface;
  PharmacyCheckoutService({required this.pharmacyCheckoutRepositoryInterface});

  @override
  Future<Response> sendPrescriptionRequest(PrescriptionRequestBodyModel body, List<XFile> images) async {
    final List<MultipartBody> imageParts = images.map((XFile image) => MultipartBody('images[]', image)).toList();
    return await pharmacyCheckoutRepositoryInterface.sendPrescriptionRequest(body.toJson(), imageParts);
  }

  @override
  Future<List<SavedPrescriptionModel>?> getSavedPrescriptionImages() async {
    return await pharmacyCheckoutRepositoryInterface.getSavedPrescriptionImages();
  }

  @override
  Future<Response> storeSavedPrescriptionImages(List<XFile> images) async {
    final List<MultipartBody> imageParts = images.map((XFile image) => MultipartBody('saved_images[]', image)).toList();
    return await pharmacyCheckoutRepositoryInterface.storeSavedPrescriptionImages(imageParts);
  }

  @override
  Future<Response> deleteSavedPrescriptionImages() async {
    return await pharmacyCheckoutRepositoryInterface.deleteSavedPrescriptionImages();
  }

  @override
  int? storeId(PharmacyCheckoutSource source) {
    return switch(source) {
      CartCheckoutSource(:final cartList) => _cartStoreId(cartList),
      PrescriptionCheckoutSource(:final response) => response.storeId,
    };
  }

  @override
  List<CartModel> prescriptionCartItems(PharmacyCheckoutSource source) {
    return switch(source) {
      CartCheckoutSource(:final cartList) => cartList.where((CartModel cart) => cart.isPrescriptionRequired).toList(),
      // A prescription order's files were sent with its request.
      PrescriptionCheckoutSource() => const [],
    };
  }

  @override
  double itemPrice(PharmacyCheckoutSource source) {
    double price = 0;
    switch(source) {
      case CartCheckoutSource(:final cartList):
        for(final CartModel cart in cartList) {
          price += _cartRowPrice(cart);
        }
      case PrescriptionCheckoutSource(:final items):
        for(final PrescriptionItemModel item in items) {
          price += (item.originalPrice ?? item.price ?? 0) * (item.quantity ?? 0);
        }
    }
    return PriceConverter.toFixed(price);
  }

  @override
  double itemDiscount(PharmacyCheckoutSource source, Store? store) {
    switch(source) {
      case CartCheckoutSource(:final cartList):
        final double itemDiscount = _cartDiscount(cartList, store, useStoreDiscount: false);
        final double storeDiscount = _cartDiscount(cartList, store, useStoreDiscount: true);
        return storeDiscount > itemDiscount ? storeDiscount : itemDiscount;
      case PrescriptionCheckoutSource(:final items):
        double discount = 0;
        for(final PrescriptionItemModel item in items) {
          final double originalPrice = item.originalPrice ?? item.price ?? 0;
          discount += (originalPrice - (item.price ?? originalPrice)) * (item.quantity ?? 0);
        }
        return PriceConverter.toFixed(discount);
    }
  }

  @override
  double bundleSaving(PharmacyCheckoutSource source) {
    return source is CartCheckoutSource ? BundleAmountHelper.bundleSaving(source.cartList) : 0;
  }

  @override
  double bundleNetAmount(PharmacyCheckoutSource source) {
    return source is CartCheckoutSource ? BundleAmountHelper.netAmount(source.cartList) : 0;
  }

  @override
  List<OnlineCart> orderRows(PharmacyCheckoutSource source, {bool isRepeat = false}) {
    return switch(source) {
      CartCheckoutSource(:final cartList) => [
        // A repeat order sends its own rows, so a saved bundle group has nothing to refer to.
        for(final CartModel cart in isRepeat ? cartList.where((CartModel cart) => !cart.isAtomicBundle) : cartList)
          if(cart.isBogoBundle) OnlineCart.bogo(cart.bogoDetails!.bogoGroupId, cart.bogoDetails!.quantity)
          else if(cart.isBundle) OnlineCart.bundle(cart.bundleDetails!.bundleGroupId, cart.bundleDetails!.quantity)
          else _cartRow(cart, isRepeat: isRepeat),
      ],
      PrescriptionCheckoutSource(:final items) => items.map((PrescriptionItemModel item) => OnlineCart(
        null, item.itemId, null, '${item.price ?? 0}', item.variant ?? '', null, null, item.quantity, const [], null, const [], 'Item',
        itemType: 'AppModelsItem',
      )).toList(),
    };
  }

  // The cart's rows already sit on the server; a prescription's items have no cart behind them.
  @override
  bool isBuyNow(PharmacyCheckoutSource source) => source is PrescriptionCheckoutSource;

  @override
  bool canOrderMonthly(PharmacyCheckoutSource source) {
    if(source is! CartCheckoutSource) {
      return false;
    }
    return !source.cartList.any((CartModel cart) => cart.isBogoBundle || (cart.isCampaign ?? false) || (cart.item?.flashSale ?? 0) > 0);
  }

  @override
  DateTime? offerEndsAt(PharmacyCheckoutSource source) {
    if(source is! CartCheckoutSource) {
      return null;
    }
    DateTime? endsAt;
    for(final CartModel cart in source.cartList) {
      final DateTime? offerEnd = DateTime.tryParse(cart.bogoDetails?.offerEndDate ?? '');
      if(offerEnd != null && (endsAt == null || offerEnd.isBefore(endsAt))) {
        endsAt = offerEnd;
      }
    }
    return endsAt;
  }

  @override
  bool hasItemUnavailableBetween(PharmacyCheckoutSource source, DateTime? start, DateTime? end) {
    if(source is! CartCheckoutSource) {
      return false;
    }
    return source.cartList.any((CartModel cart) => !cart.isAtomicBundle
        && !DateConverter.isAvailable(cart.item!.availableTimeStarts, cart.item!.availableTimeEnds, time: start)
        && !DateConverter.isAvailable(cart.item!.availableTimeStarts, cart.item!.availableTimeEnds, time: end));
  }

  @override
  ({double charge, double surgeAmount, double extraCharge}) originalDeliveryCharge({required Store? store, required Pivot? moduleData,
    required double? distance, required double? extraCharge, double? surgePrice, String? surgePriceType}) {
    if(store == null || distance == null) {
      return (charge: -1, surgeAmount: 0, extraCharge: 0);
    }

    double perKmCharge = 0;
    double minimumCharge = 0;
    double? maximumCharge = 0;
    if(distance != -1 && store.selfDeliverySystem == 1) {
      perKmCharge = store.perKmShippingCharge ?? 0;
      minimumCharge = store.minimumShippingCharge ?? 0;
      maximumCharge = store.maximumShippingCharge;
    } else if(distance != -1 && moduleData?.deliveryChargeType == 'distance') {
      perKmCharge = moduleData!.perKmShippingCharge ?? 0;
      minimumCharge = moduleData.minimumShippingCharge ?? 0;
      maximumCharge = moduleData.maximumShippingCharge;
    } else if(moduleData?.deliveryChargeType == 'fixed') {
      perKmCharge = moduleData!.fixedShippingCharge ?? 0;
      minimumCharge = moduleData.fixedShippingCharge ?? 0;
      maximumCharge = moduleData.fixedShippingCharge ?? 0;
    }

    double charge = distance * perKmCharge;
    if(charge < minimumCharge) {
      charge = minimumCharge;
    } else if(maximumCharge != null && charge > maximumCharge) {
      charge = maximumCharge;
    }

    // The platform's own riders carry the vehicle and surge charges; a store delivering itself does not.
    if(store.selfDeliverySystem != 0) {
      return (charge: charge, surgeAmount: 0, extraCharge: 0);
    }
    final double vehicleCharge = extraCharge ?? 0;
    charge += vehicleCharge;
    double surgeAmount = 0;
    if(surgePrice != null && surgePrice > 0) {
      surgeAmount = surgePriceType == 'percent' ? charge * (surgePrice / 100) : surgePrice;
      charge += surgeAmount;
    }
    return (charge: charge, surgeAmount: surgeAmount, extraCharge: vehicleCharge);
  }

  @override
  bool isFreeDelivery({required String? orderType, required Store? store, required AdminFreeDelivery? adminFreeDelivery,
    required double orderAmount, required bool couponFreeDelivery, required bool guestWithoutAddress}) {
    final bool adminFreeForAll = adminFreeDelivery?.status == true && adminFreeDelivery?.type == 'free_delivery_to_all_store';
    final bool adminFreeOverAmount = adminFreeDelivery?.status == true && adminFreeDelivery?.type == 'free_delivery_by_order_amount'
        && adminFreeDelivery?.freeDeliveryOver != null && orderAmount >= adminFreeDelivery!.freeDeliveryOver!;
    return orderType == 'take_away' || (store?.freeDelivery ?? false) || adminFreeForAll || adminFreeOverAmount
        || couponFreeDelivery || guestWithoutAddress;
  }

  @override
  double referralDiscount({required UserInfoModel? user, required double base, required double discount, required double couponDiscount}) {
    if(user == null || !(user.isValidForDiscount ?? false)) {
      return 0;
    }
    final double referral = user.discountAmountType == 'percentage'
        ? (user.discountAmount! / 100) * (base - discount - couponDiscount)
        : user.discountAmount!;
    return PriceConverter.toFixed(referral);
  }

  @override
  double proDiscount({required ProActiveBenefit? benefit, required double subTotal, required double discount, required double couponDiscount}) {
    if(benefit == null || benefit.type != ProBenefitType.discount) return 0;
    if(benefit.minOrderStatus == true && subTotal < (benefit.minOrderAmount ?? 0)) return 0;
    final double base = subTotal - discount - couponDiscount;
    if(base < 0) return 0;
    double proDiscount = base * ((benefit.percentage ?? 0) / 100);
    if(benefit.maxAmount != null && benefit.maxAmount! > 0 && proDiscount > benefit.maxAmount!) {
      proDiscount = benefit.maxAmount!;
    }
    return PriceConverter.toFixed(proDiscount > base ? base : proDiscount);
  }

  @override
  double proDeliveryDiscount({required ProActiveBenefit? benefit, required double base, required double deliveryCharge}) {
    if(benefit == null || benefit.type != ProBenefitType.deliveryFee || deliveryCharge <= 0) return 0;
    if(benefit.minOrderStatus == true && base < (benefit.minOrderAmount ?? 0)) return 0;
    if(benefit.offerType == ProOfferType.fullFree) return PriceConverter.toFixed(deliveryCharge);
    return PriceConverter.toFixed(deliveryCharge * ((benefit.chargeDiscountPercentage ?? 0) / 100));
  }

  @override
  double total({required double subTotal, required double deliveryCharge, required double discount, required double couponDiscount,
    required double tax, required bool taxIncluded, required double tips, required double additionalCharge}) {
    return PriceConverter.toFixed(subTotal + deliveryCharge - discount - couponDiscount + (taxIncluded ? 0 : tax) + tips + additionalCharge);
  }

  int? _cartStoreId(List<CartModel> cartList) {
    for(final CartModel cart in cartList) {
      if(cart.storeId != null) {
        return cart.storeId;
      }
    }
    return null;
  }

  double _cartRowPrice(CartModel cart) {
    if(cart.isBogoBundle) {
      return cart.bogoDetails!.totalPrice;
    }
    if(cart.isBundle) {
      return cart.bundleDetails!.totalFinalPrice;
    }
    return (_selectedVariation(cart)?.price ?? cart.item!.price!) * cart.quantity!;
  }

  double _cartDiscount(List<CartModel> cartList, Store? store, {required bool useStoreDiscount}) {
    final bool storeDiscountActive = useStoreDiscount && store?.discount != null
        && DateConverter.isAvailable(store!.discount!.startTime, store.discount!.endTime);
    double discount = 0;
    double price = 0;
    for(final CartModel cart in cartList) {
      price += _cartRowPrice(cart);
      if(cart.isBogoBundle && cart.bogoDetails!.isHappyHour) {
        discount += cart.bogoDetails!.totalDiscountAmount;
      }
      if(cart.isAtomicBundle) {
        continue;
      }
      final double? rate = storeDiscountActive ? store.discount!.discount : cart.item!.discount;
      final String? rateType = storeDiscountActive ? 'percent' : cart.item!.discountType;
      final double unitPrice = _selectedVariation(cart)?.price ?? cart.item!.price!;
      discount += (unitPrice - PriceConverter.convertWithDiscount(unitPrice, rate, rateType)!) * cart.quantity!;
    }
    if(storeDiscountActive) {
      // A missing cap means uncapped, a missing minimum means it always applies.
      final double? maxDiscount = store.discount!.maxDiscount;
      final double? minPurchase = store.discount!.minPurchase;
      if(maxDiscount != null && maxDiscount != 0 && maxDiscount < discount) {
        discount = maxDiscount;
      }
      if(minPurchase != null && minPurchase != 0 && minPurchase > price) {
        discount = 0;
      }
    }
    return PriceConverter.toFixed(discount);
  }

  Variation? _selectedVariation(CartModel cart) {
    final String? selectedType = (cart.variation?.isNotEmpty ?? false) ? cart.variation!.last.type : null;
    for(final Variation variation in cart.item?.variations ?? const <Variation>[]) {
      if(variation.type == selectedType) {
        return variation;
      }
    }
    return null;
  }

  OnlineCart _cartRow(CartModel cart, {required bool isRepeat}) {
    final List<int?> addOnIds = [];
    final List<int?> addOnQuantities = [];
    for(final AddOn addOn in cart.addOnIds ?? const <AddOn>[]) {
      addOnIds.add(addOn.id);
      addOnQuantities.add(addOn.quantity);
    }
    return OnlineCart(
      // A repeat order must send its own rows, and the server refuses saved cart rows.
      isRepeat ? null : cart.id, cart.item!.id, (cart.isCampaign ?? false) ? cart.item!.id : null,
      // The server validates a medicine's variant from this field, not from the variation list.
      cart.discountedPrice.toString(), cart.variation?.firstOrNull?.type ?? '', cart.variation, null, cart.quantity, addOnIds, cart.addOns, addOnQuantities, 'Item',
      itemType: isRepeat ? 'AppModelsItem' : null,
    );
  }
}

// SUMMARY
// Sends prescription requests and manages the saved prescription library, packing images as upload parts.
// Prices a pharmacy checkout from either source. For the cart it adds up item, variation and
// bundle prices and takes the better of the item and store discounts; for a prescription response
// it prices the chosen items. It works out the delivery fee with its vehicle and surge parts and
// when delivery is free, the referral and Pro discounts and the total, and builds the order rows and
// the per-source rules (buy now, monthly ordering, offer end, item availability).
