import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/add_favourite_view.dart';
import 'package:sixam_mart/common/widgets/cart_count_view.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class MedicineResultCard extends StatelessWidget {
  final Item item;
  final int index;
  final VoidCallback onTap;
  final ValueChanged<ItemStoreModel>? onStoreTap;
  final bool highlightPrice;
  const MedicineResultCard({super.key, required this.item, required this.index, required this.onTap, this.onStoreTap, this.highlightPrice = false});

  static const double _imageSize = 110;
  static const double _scrollingChipWidth = 190;

  Widget _chip(ItemStoreModel? store) {
    final Widget chip = _PharmacyPriceChip(
      storeName: store?.storeName,
      originalPrice: store?.price ?? item.price,
      finalPrice: store != null ? store.discountedPrice : PriceConverter.convertWithDiscount(item.price, item.discount, item.discountType),
      isOnCard: highlightPrice,
      addButton: CartCountView(item: item, index: index, child: const Padding(
        padding: EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
        child: Icon(Icons.add, size: 24),
      )),
    );
    if(store == null) {
      return chip;
    }
    return InkWell(onTap: () => onStoreTap!(store), borderRadius: BorderRadius.circular(Dimensions.radiusDefault), child: chip);
  }

  @override
  Widget build(BuildContext context) {
    final Color linkColor = Colors.blue.shade600;
    final Color mutedColor = Theme.of(context).disabledColor;
    final List<ItemStoreModel> inStockStores = item.stores?.where((ItemStoreModel store) => store.inStock).toList() ?? const [];
    final List<ItemStoreModel> stores = inStockStores.isNotEmpty ? inStockStores : [?item.cheapestStore];
    final double? startingPrice = Get.find<ItemController>().getStartingPrice(item);
    final String details = [?item.unitType, ?item.strength, ?item.medicineForm].where((String value) => value.isNotEmpty).join(' • ');

    return InkWell(onTap: onTap, child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SizedBox(
        height: _imageSize, width: _imageSize,
        child: Stack(children: [
          Positioned.fill(child: ClipRRect(
            borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
            child: CustomImage(image: item.imageFullUrl ?? '', fit: BoxFit.cover),
          )),
          AddFavouriteView(item: item, top: Dimensions.paddingSizeExtraSmall, right: Dimensions.paddingSizeExtraSmall, size: 18),
        ]),
      ),
      const SizedBox(width: Dimensions.paddingSizeDefault),

      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.name ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
        if(details.isNotEmpty)
          Text(details, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(color: mutedColor, fontSize: Dimensions.fontSizeSmall)),
        if((item.storeCount ?? 0) > 0)
          Row(children: [
            Flexible(child: Text(
              'from_count_pharmacies'.trParams({'count': '${item.storeCount}'}), maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoRegular.copyWith(color: linkColor, fontSize: Dimensions.fontSizeSmall),
            )),
            Icon(Icons.chevron_right_rounded, size: 20, color: linkColor),
          ]),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),

        // Without a store tap only the starting price shows; the item's own sheet lists the pharmacies.
        if(onStoreTap == null)
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: Dimensions.paddingSizeExtraSmall, children: [
            Text(
              PriceConverter.convertPrice(startingPrice, discount: item.discount, discountType: item.discountType), textDirection: TextDirection.ltr,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
            ),
            if((item.discount ?? 0) > 0)
              Text(
                PriceConverter.convertPrice(startingPrice), textDirection: TextDirection.ltr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor, decoration: TextDecoration.lineThrough),
              ),
          ])
        else if(stores.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              for(final ItemStoreModel store in stores)
                Padding(
                  padding: const EdgeInsets.only(right: Dimensions.paddingSizeSmall),
                  child: SizedBox(width: _scrollingChipWidth, child: _chip(store)),
                ),
            ]),
          )
        else
          _chip(stores.firstOrNull),
      ])),
    ]));
  }
}

class _PharmacyPriceChip extends StatelessWidget {
  final String? storeName;
  final double? originalPrice;
  final double? finalPrice;
  final bool isOnCard;
  final Widget addButton;
  const _PharmacyPriceChip({required this.storeName, required this.originalPrice, required this.finalPrice, required this.isOnCard, required this.addButton});

  @override
  Widget build(BuildContext context) {
    final Color mutedColor = Theme.of(context).disabledColor;
    final bool hasDiscount = (originalPrice ?? 0) > (finalPrice ?? 0);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
      decoration: BoxDecoration(color: isOnCard ? Theme.of(context).cardColor : mutedColor.withValues(alpha: 0.08), borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
      child: Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if(storeName?.isNotEmpty ?? false)
            Text(storeName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
          Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: Dimensions.paddingSizeExtraSmall, children: [
            Text(
              PriceConverter.convertPrice(finalPrice), textDirection: TextDirection.ltr,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: isOnCard && hasDiscount ? Theme.of(context).colorScheme.error : null),
            ),
            if(hasDiscount)
              Text(
                PriceConverter.convertPrice(originalPrice), textDirection: TextDirection.ltr,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor, decoration: TextDecoration.lineThrough),
              ),
          ]),
        ])),
        addButton,
      ]),
    );
  }
}

// SUMMARY
// Medicine row used in pharmacy search results and the alternatives sheet. Shows the photo, favourite, name, unit, strength and form, pharmacy count,
// and a pharmacy name and price chip with an add button, in a sideways list when the item carries more than one pharmacy.
// Tapping the card hands back the medicine; tapping a pharmacy chip hands back that pharmacy, and without a pharmacy tap just the starting price as plain text.
