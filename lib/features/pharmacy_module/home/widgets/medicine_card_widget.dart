import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/add_favourite_view.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/discount_tag.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class MedicineCardWidget extends StatelessWidget {
  final Item item;
  final double width;

  const MedicineCardWidget({super.key, required this.item, required this.width});

  /// Tallest the text under the photo gets (2-line name, 1-line details, price and old price stacked); rows that host the card size to `width + scaled textHeight`.
  static const double textHeight = 128;

  @override
  Widget build(BuildContext context) {
    final double? startingPrice = Get.find<ItemController>().getStartingPrice(item);
    final bool hasDiscount = (item.discount ?? 0) > 0;
    final Color mutedColor = Theme.of(context).disabledColor;
    const Color linkColor = Color(0xFF3979E0);
    final List<String> details = [?item.strength, ?item.medicineForm].where((String value) => value.isNotEmpty).toList();
    final TextStyle mutedStyle = robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor, height: 1.2, letterSpacing: -0.36);

    return SizedBox(
      width: width,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _MedicineImage(item: item, size: width),

        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 0),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(
              item.name?.capitalize ?? '', maxLines: 2, overflow: TextOverflow.ellipsis,
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, height: 1.1, letterSpacing: -0.42),
            ),
            if(details.isNotEmpty) ...[
              const SizedBox(height: 2),
              Row(children: [
                for(int i = 0; i < details.length; i++) ...[
                  if(i > 0) Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Container(height: 4, width: 4, decoration: const BoxDecoration(color: Color(0xFFCDCDCD), shape: BoxShape.circle)),
                  ),
                  Flexible(child: Text(details[i], style: mutedStyle, maxLines: 1, overflow: TextOverflow.ellipsis)),
                ],
              ]),
            ],
            const SizedBox(height: 4),

            if(item.unitType?.isNotEmpty ?? false)
              Text(
                '${'per'.tr} ${item.unitType}'.capitalizeFirst!, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall, color: mutedColor, height: 1.3),
              ),
            const SizedBox(height: 2),
            _PriceRow(
              price: PriceConverter.convertPrice(startingPrice, discount: item.discount, discountType: item.discountType),
              oldPrice: hasDiscount ? PriceConverter.convertPrice(startingPrice) : null,
              priceStyle: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, height: 1.1, letterSpacing: -0.48),
              oldPriceStyle: mutedStyle.copyWith(decoration: TextDecoration.lineThrough),
            ),

            if(item.storeCount != null && item.storeCount! > 0) ...[
              const SizedBox(height: 4),
              Row(children: [
                Flexible(child: Text(
                  '${'from'.tr} ${item.storeCount} ${'pharmacies'.tr}', maxLines: 1, overflow: TextOverflow.ellipsis,
                  style: mutedStyle.copyWith(color: linkColor),
                )),
                const SizedBox(width: 2),
                const Icon(Icons.chevron_right_rounded, size: 14, color: linkColor),
              ]),
            ],
          ]),
        ),
      ]),
    );
  }
}

/// Price and struck old price share a line when they fit; otherwise the old price drops to a second line. A line
/// that is still too wide scales down, so nothing is cut with an ellipsis and the discount is always shown.
class _PriceRow extends StatelessWidget {
  final String price;
  final String? oldPrice;
  final TextStyle priceStyle;
  final TextStyle oldPriceStyle;

  const _PriceRow({required this.price, required this.oldPrice, required this.priceStyle, required this.oldPriceStyle});

  static const double _gap = 4;

  @override
  Widget build(BuildContext context) {
    final TextScaler scaler = MediaQuery.textScalerOf(context);

    double measure(String text, TextStyle style) {
      final TextPainter painter = TextPainter(
        text: TextSpan(text: text, style: style), maxLines: 1, textDirection: TextDirection.ltr, textScaler: scaler,
      )..layout();
      final double width = painter.width;
      painter.dispose();
      return width;
    }

    return LayoutBuilder(builder: (BuildContext context, BoxConstraints constraints) {
      Widget line(String text, TextStyle style) => FittedBox(
        fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart,
        child: Text(text, maxLines: 1, textDirection: TextDirection.ltr, style: style),
      );

      if(oldPrice == null) {
        return line(price, priceStyle);
      }

      final bool sideBySide = measure(price, priceStyle) + _gap + measure(oldPrice!, oldPriceStyle) <= constraints.maxWidth;
      if(sideBySide) {
        return Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(price, maxLines: 1, textDirection: TextDirection.ltr, style: priceStyle),
          const SizedBox(width: _gap),
          Text(oldPrice!, maxLines: 1, textDirection: TextDirection.ltr, style: oldPriceStyle),
        ]);
      }

      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        line(price, priceStyle),
        line(oldPrice!, oldPriceStyle),
      ]);
    });
  }
}

class _MedicineImage extends StatelessWidget {
  final Item item;
  final double size;

  const _MedicineImage({required this.item, required this.size});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: size, width: size,
      child: Stack(children: [
        Positioned.fill(child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: CustomImage(
            image: item.imageFullUrl ?? '', fit: BoxFit.cover,
            cacheWidth: ImageCacheHelper.pixels(context, size),
          ),
        )),

        DiscountTag(discount: item.discount, discountType: item.discountType, freeDelivery: false),

        AddFavouriteView(item: item, top: 8, right: 8, size: 14),

        Positioned(
          right: 8, bottom: 8,
          child: Container(
            height: 36, width: 36,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
              boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: 0.1), blurRadius: 4, spreadRadius: -1, offset: const Offset(0, 4)),
                BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, spreadRadius: -1, offset: const Offset(0, 4)),
              ],
            ),
            child: Icon(Icons.add_rounded, size: 16, color: Theme.of(context).textTheme.bodyLarge?.color),
          ),
        ),
      ]),
    );
  }
}

// SUMMARY
// Vertical medicine card for the pharmacy home's shop-by-condition and self-care rows, laid out to the Figma card: a square photo
// with favourite, discount and add marks, then the name, strength and form, unit, price (with the old price
// struck when discounted) and how many pharmacies sell it.
