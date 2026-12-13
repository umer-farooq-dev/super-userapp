import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/features/store/controllers/store_controller.dart';
import 'package:sixam_mart/features/store/domain/models/store_model.dart';
import 'package:sixam_mart/features/store/domain/models/vendor_stores_model.dart';
import 'package:sixam_mart/helper/distance_converter.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class VendorStoresBottomSheet extends StatelessWidget {
  final int? currentStoreId;
  const VendorStoresBottomSheet({super.key, required this.currentStoreId});

  static Future<void> show(BuildContext context, {required int? currentStoreId}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => VendorStoresBottomSheet(currentStoreId: currentStoreId),
    );
  }

  void _openStore(Store store) {
    Get.back();
    if(store.id == currentStoreId) {
      return;
    }
    // Replaces the current store page because StoreController holds a single store at a time.
    Get.offNamed(RouteHelper.getStoreRoute(id: store.id, page: 'store_new', slug: store.slug ?? ''));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: SafeArea(
        top: false,
        child: GetBuilder<StoreController>(builder: (storeController) {
          final VendorStoresModel vendorStores = storeController.vendorStores ?? VendorStoresModel();

          return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.end, children: [
            Padding(
              padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault, right: Dimensions.paddingSizeDefault),
              child: CustomInkWell(
                onTap: () => Get.back(),
                radius: 50,
                child: Container(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                  decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.15), shape: BoxShape.circle),
                  child: Icon(Icons.close, size: 20, color: Theme.of(context).hintColor),
                ),
              ),
            ),

            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, 0, Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  if(vendorStores.vendor != null) _VendorHeader(vendor: vendorStores.vendor!),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                    decoration: BoxDecoration(
                      color: Theme.of(context).disabledColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
                    ),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text('more_store_from_this_vendor'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
                      const SizedBox(height: Dimensions.paddingSizeDefault),

                      ...(vendorStores.stores ?? []).map((Store store) => Padding(
                        padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeSmall),
                        child: _VendorStoreTile(
                          store: store, isSelected: store.id == currentStoreId, onTap: () => _openStore(store),
                        ),
                      )),
                    ]),
                  ),
                ]),
              ),
            ),
          ]);
        }),
      ),
    );
  }
}

class _VendorHeader extends StatelessWidget {
  final VendorProfile vendor;
  const _VendorHeader({required this.vendor});

  @override
  Widget build(BuildContext context) {
    final TextStyle detailStyle = robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor);
    final List<String> contacts = [vendor.phone, vendor.email].whereType<String>().where((String text) => text.isNotEmpty).toList();

    return Row(children: [
      ClipOval(
        child: CustomImage(image: vendor.imageFullUrl ?? '', height: 64, width: 64, fit: BoxFit.cover, placeholder: Images.guestIcon),
      ),
      const SizedBox(width: Dimensions.paddingSizeDefault),

      Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(vendor.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
          ),
          if(contacts.isNotEmpty) ...[
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(contacts.join('  |  '), maxLines: 1, overflow: TextOverflow.ellipsis, style: detailStyle),
          ],
          if((vendor.address ?? '').isNotEmpty) ...[
            const SizedBox(height: Dimensions.paddingSizeExtraSmall),
            Text(vendor.address!, maxLines: 2, overflow: TextOverflow.ellipsis, style: detailStyle),
          ],
        ]),
      ),
    ]);
  }
}

class _VendorStoreTile extends StatelessWidget {
  final Store store;
  final bool isSelected;
  final VoidCallback onTap;
  const _VendorStoreTile({required this.store, required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    final Color hint = Theme.of(context).hintColor;
    final String? distance = DistanceConverter.labelFromKilometres(store.distanceKm, decimals: 1);
    final String deliveryInfo = [
      if((store.deliveryTime ?? '').isNotEmpty) store.deliveryTime!,
      if(distance != null) '($distance)',
    ].join(' ');

    return Stack(clipBehavior: Clip.none, children: [
      CustomInkWell(
        onTap: onTap,
        radius: Dimensions.radiusLarge,
        child: Container(
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            border: Border.all(color: isSelected ? primary : Colors.transparent),
          ),
          child: Row(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              child: CustomImage(image: store.logoFullUrl ?? '', height: 50, width: 50, fit: BoxFit.cover),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Flexible(
                    child: Text(store.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault),
                    ),
                  ),
                  if(store.verifiedSeller == 1) ...[
                    const SizedBox(width: Dimensions.paddingSizeExtraSmall),
                    Image.asset(Images.verifiedBadge2, height: 16, width: 16),
                  ],
                ]),
                const SizedBox(height: Dimensions.paddingSizeExtraSmall),
                Row(children: [
                  const Icon(Icons.star_rounded, size: 16, color: Colors.amber),
                  const SizedBox(width: 2),
                  Text((store.avgRating ?? 0).toStringAsFixed(1), style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: hint)),
                  if(deliveryInfo.isNotEmpty) ...[
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
                      child: Text('|', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
                    ),
                    Icon(Icons.directions_bike_outlined, size: 14, color: hint),
                    const SizedBox(width: 2),
                    Flexible(
                      child: Text(deliveryInfo, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: hint),
                      ),
                    ),
                  ],
                ]),
              ]),
            ),
          ]),
        ),
      ),

      if(isSelected)
        Positioned(
          top: -8, right: -8,
          child: Container(
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(color: primary, shape: BoxShape.circle, border: Border.all(color: Theme.of(context).cardColor, width: 2)),
            child: const Icon(Icons.check, size: 14, color: Colors.white),
          ),
        ),
    ]);
  }
}

// SUMMARY
// Bottom sheet opened from a store page that shows the vendor's profile and their stores in the
// current module, marking the open store and opening any other store when tapped.
