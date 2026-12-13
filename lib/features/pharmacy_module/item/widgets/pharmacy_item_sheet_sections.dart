import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/sheet_quantity_button.dart';
import 'package:sixam_mart/features/category/controllers/category_controller.dart';
import 'package:sixam_mart/features/category/domain/models/category_model.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/item/components/alternative_medicine_bottom_sheet.dart';
import 'package:sixam_mart/features/pharmacy_module/item/controllers/pharmacy_item_controller.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/components/why_upload_prescription_bottom_sheet.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/store/domain/models/store_model.dart';
import 'package:sixam_mart/features/store/screens/store_screen.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:url_launcher/url_launcher_string.dart';

bool isPharmacyStoreInStock(ItemStoreModel store) {
  return store.inStock && (store.stock == null || store.stock! > 0);
}

bool isPharmacyTypeOutOfStock(Variation variation) => variation.stock != null && variation.stock! <= 0;

bool isPharmacyItemOutOfStock(Item item) {
  final bool tracksStock = Get.find<SplashController>().configModel?.moduleConfig?.module?.stock ?? false;
  // Every pharmacy in the zone being out of stock leaves nothing to sell, whatever the shared stock says.
  final bool noPharmacyInStock = item.stores != null && !item.stores!.any((ItemStoreModel store) => isPharmacyStoreInStock(store));
  return (tracksStock && (item.stock ?? 0) <= 0) || noPharmacyInStock;
}

List<ItemStoreModel> pharmacyItemOffers(Item item) {
  return item.stores ?? const [];
}

class PharmacyItemPhotoBadges extends StatelessWidget {
  final Item item;
  final List<ItemStoreModel> offers;
  final double opacity;
  const PharmacyItemPhotoBadges({super.key, required this.item, required this.offers, required this.opacity});

  @override
  Widget build(BuildContext context) {
    final bool singleStoreOutOfStock = offers.length == 1 && !isPharmacyStoreInStock(offers.first);
    final bool isOutOfStock = isPharmacyItemOutOfStock(item) || offers.isEmpty || singleStoreOutOfStock;
    final bool needsPrescription = item.isPrescriptionRequired ?? false;
    return AnimatedPositioned(
      duration: const Duration(milliseconds: 200),
      left: Dimensions.paddingSizeDefault,
      bottom: Dimensions.paddingSizeExtraLarge,
      child: IgnorePointer(
        ignoring: opacity < 0.5,
        child: Opacity(
          opacity: opacity,
          child: Row(children: [
            if(isOutOfStock)
              _PhotoBadge(text: 'out_of_stock'.tr, textColor: Colors.white, backgroundColor: Theme.of(context).colorScheme.error),
            if(isOutOfStock && needsPrescription)
              const SizedBox(width: Dimensions.paddingSizeSmall),
            if(needsPrescription)
              // Fixed warm tones, since the badge always sits on a product photo rather than the themed background.
              _PhotoBadge(
                text: 'need_prescription'.tr, textColor: const Color(0xFFB0650F), backgroundColor: const Color(0xFFFFF7E0), icon: Icons.info_outline,
                onTap: () => Get.bottomSheet(const WhyUploadPrescriptionBottomSheet(), isScrollControlled: true),
              ),
          ]),
        ),
      ),
    );
  }
}

class _PhotoBadge extends StatelessWidget {
  final String text;
  final Color textColor;
  final Color backgroundColor;
  final IconData? icon;
  final VoidCallback? onTap;
  const _PhotoBadge({required this.text, required this.textColor, required this.backgroundColor, this.icon, this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
        decoration: BoxDecoration(color: backgroundColor, borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(text, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, color: textColor)),
          if(icon != null) ...[
            const SizedBox(width: Dimensions.paddingSizeExtraSmall),
            Icon(icon, size: 16, color: textColor),
          ],
        ]),
      ),
    );
  }
}

class PharmacyItemSummary extends StatefulWidget {
  final Item item;
  final int pharmacyCount;
  final bool inStorePage;
  final VoidCallback onPharmaciesTap;
  final Widget? typeSection;
  const PharmacyItemSummary({super.key,
    required this.item, required this.pharmacyCount, required this.inStorePage, required this.onPharmaciesTap, this.typeSection,
  });

  @override
  State<PharmacyItemSummary> createState() => _PharmacyItemSummaryState();
}

class _PharmacyItemSummaryState extends State<PharmacyItemSummary> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final Item item = widget.item;
    final TextStyle mutedStyle = robotoRegular.copyWith(color: Theme.of(context).disabledColor);
    final Color linkColor = Colors.blue.shade600;
    final List<String> categoryNames = _categoryNames(item);
    final bool hasDiscount = (item.discount ?? 0) > 0;
    final double? startingPrice = Get.find<ItemController>().getStartingPrice(item);

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if(categoryNames.isNotEmpty) ...[
        Text(categoryNames.join('  ›  '), maxLines: 1, overflow: TextOverflow.ellipsis, style: mutedStyle.copyWith(fontSize: Dimensions.fontSizeSmall)),
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
      ],
      Text(item.name ?? '', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),

      if(item.shortDescription?.isNotEmpty ?? false) ...[
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        LayoutBuilder(builder: (BuildContext context, BoxConstraints constraints) {
          final TextStyle descriptionStyle = mutedStyle.copyWith(height: 1.4);
          const double arrowWidth = Dimensions.paddingSizeSmall + 20 + Dimensions.paddingSizeExtraSmall * 2;
          final TextPainter painter = TextPainter(
            text: TextSpan(text: item.shortDescription, style: descriptionStyle), maxLines: 2,
            textDirection: Directionality.of(context), textScaler: MediaQuery.textScalerOf(context),
          )..layout(maxWidth: constraints.maxWidth - arrowWidth);
          final bool exceedsTwoLines = painter.didExceedMaxLines;
          painter.dispose();

          return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(
              item.shortDescription!, maxLines: _isExpanded ? null : 2, overflow: _isExpanded ? TextOverflow.visible : TextOverflow.ellipsis,
              style: descriptionStyle,
            )),
            if(exceedsTwoLines) ...[
              const SizedBox(width: Dimensions.paddingSizeSmall),
              InkWell(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                customBorder: const CircleBorder(),
                child: Container(
                  padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
                  decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                  child: Icon(_isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 20),
                ),
              ),
            ],
          ]);
        }),
      ],
      const SizedBox(height: Dimensions.paddingSizeSmall),

      if(!widget.inStorePage && (item.alternatives?.isNotEmpty ?? false)) ...[
        InkWell(
          onTap: () => Get.bottomSheet(
            AlternativeMedicineBottomSheet(medicines: item.alternatives!, onMedicineTap: (Item medicine, Route<dynamic> alternativesRoute) {
              _openAlternative(medicine, [alternativesRoute, ModalRoute.of(context)!]);
            }),
            isScrollControlled: true, backgroundColor: Colors.transparent,
          ),
          child: Text('alternative_medicine'.tr, style: robotoRegular.copyWith(
            fontSize: Dimensions.fontSizeLarge, color: linkColor, decoration: TextDecoration.underline, decorationColor: linkColor,
          )),
        ),
        const SizedBox(height: Dimensions.paddingSizeDefault),
      ],

      Wrap(crossAxisAlignment: WrapCrossAlignment.center, spacing: Dimensions.paddingSizeSmall, children: [
        Text(
          PriceConverter.convertPrice(startingPrice, discount: item.discount, discountType: item.discountType),
          textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeOverLarge),
        ),
        if(hasDiscount) ...[
          Text(
            PriceConverter.convertPrice(startingPrice), textDirection: TextDirection.ltr,
            style: mutedStyle.copyWith(fontSize: Dimensions.fontSizeLarge, decoration: TextDecoration.lineThrough),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 2),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.error, borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
            child: Text(
              '-${PriceConverter.percentageCalculation('${startingPrice ?? 0}', '${item.discount}', item.discountType ?? 'percent')}',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white),
            ),
          ),
        ],
      ]),
      if(item.unitType?.isNotEmpty ?? false)
        Text('${'per'.tr} ${item.unitType}'.capitalizeFirst!, style: mutedStyle),
      if(widget.typeSection != null) ...[
        const SizedBox(height: Dimensions.paddingSizeDefault),
        widget.typeSection!,
      ],
      if(!widget.inStorePage && widget.pharmacyCount > 0) ...[
        const SizedBox(height: Dimensions.paddingSizeDefault),
        InkWell(
          onTap: widget.onPharmaciesTap,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('${widget.pharmacyCount} ${'pharmacy_available'.tr}', style: robotoRegular.copyWith(color: linkColor)),
            Icon(Icons.keyboard_arrow_down_rounded, size: 20, color: linkColor),
          ]),
        ),
      ],
    ]);
  }

  void _openAlternative(Item medicine, List<Route<dynamic>> routesToClose) {
    // The alternatives API sends a null module_type.
    medicine.moduleType ??= widget.item.moduleType;
    Get.find<ItemController>().navigateToItemPage(medicine, context);
    // Removed only once the new sheet has slid up and covers them, so nothing flashes behind it.
    Future<void>.delayed(const Duration(milliseconds: 300), () {
      for(final Route<dynamic> route in routesToClose) {
        if(route.isActive) {
          route.navigator?.removeRoute(route);
        }
      }
    });
  }

  List<String> _categoryNames(Item item) {
    final List<CategoryModel> categories = Get.find<CategoryController>().categoryList ?? const <CategoryModel>[];
    final List<String> names = [];
    for(final CategoryIds categoryId in item.categoryIds ?? const <CategoryIds>[]) {
      final String? name = categories.firstWhereOrNull((CategoryModel category) => category.id == categoryId.id)?.name;
      if(name != null) {
        names.add(name);
      }
    }
    return names;
  }
}

double _pharmacyUnitPrice(ItemStoreModel store, Variation? variation) {
  return (variation != null ? PriceConverter.convertWithDiscount(variation.price, store.discount, store.discountType) : store.discountedPrice) ?? 0;
}

class PharmacyItemDetailsSection extends StatelessWidget {
  final Item item;
  final List<ItemStoreModel> offers;
  final int? selectedOffer;
  final bool isPharmacyListExpanded;
  final bool isPharmacyMissing;
  final GlobalKey pharmaciesKey;
  final VoidCallback onTogglePharmacyList;
  final ValueChanged<int> onSelectOffer;
  const PharmacyItemDetailsSection({super.key,
    required this.item, required this.offers, required this.selectedOffer, required this.isPharmacyListExpanded, required this.isPharmacyMissing,
    required this.pharmaciesKey, required this.onTogglePharmacyList, required this.onSelectOffer,
  });

  List<_SpecificationRow> _specifications() {
    final String? suitableFor = (item.suitableFor?.trim().isNotEmpty ?? false)
        ? item.suitableFor!.trim() : null;

    final String? feverAndPain = (item.feverAndPain?.trim().isNotEmpty ?? false)
        ? item.feverAndPain!.trim() : null;

    final String unit = '${item.unitValue ?? ''} ${item.unitType ?? ''}'.trim();

    final List<String> genericNames = item.genericName
        ?.where((String? name) => name != null && name.trim().isNotEmpty)
        .map((String name) => name.trim()) .toList() ?? const [];

    return [
      if (item.strength?.trim().isNotEmpty ?? false)
        _SpecificationRow(label: 'strength'.tr, value: item.strength!.trim()),
      if (suitableFor != null)
        _SpecificationRow(label: 'suitable_for'.tr, value: suitableFor),
      if (feverAndPain != null)
        _SpecificationRow(label: 'fever_and_pain'.tr, value: feverAndPain),
      if (item.manufacturer?.trim().isNotEmpty ?? false)
        _SpecificationRow(label: 'manufacturer'.tr, value: item.manufacturer!.trim()),
      if (item.medicineForm?.trim().isNotEmpty ?? false)
        _SpecificationRow(label: 'medicine_form'.tr, value: item.medicineForm!.trim()),
      if (genericNames.isNotEmpty)
        _SpecificationRow(label: 'generic_name'.tr, value: genericNames.join(', ')),
      if (unit.isNotEmpty)
        _SpecificationRow(label: 'unit'.tr, value: unit),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final bool canChoosePharmacy = offers.length > 1;
    final List<_SpecificationRow> specifications = _specifications();
    return Container(
      color: Theme.of(context).colorScheme.surface,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: Column(children: [
        if(specifications.isNotEmpty) ...[
          _SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('specifications'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            for(final _SpecificationRow row in specifications) ...[
              const SizedBox(height: Dimensions.paddingSizeDefault),
              row,
            ],
          ])),
          const SizedBox(height: Dimensions.paddingSizeDefault),
        ],

        if(offers.isNotEmpty) _SectionCard(key: pharmaciesKey, isHighlighted: isPharmacyMissing, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          canChoosePharmacy ? InkWell(
            onTap: onTogglePharmacyList,
            child: Row(children: [
              Expanded(child: Text('choose_pharmacy'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),
              Icon(isPharmacyListExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded),
            ]),
          ) : Text('pharmacy'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
          if(isPharmacyListExpanded || !canChoosePharmacy)
            ...List.generate(offers.length, (index) => _PharmacyOfferRow(
              offer: offers[index], isSelected: selectedOffer == index, showDivider: index != 0,
              onTap: canChoosePharmacy ? () => onSelectOffer(index) : null,
            )),
        ])),

        if(item.description?.isNotEmpty ?? false) ...[
          if(offers.isNotEmpty) const SizedBox(height: Dimensions.paddingSizeDefault),
          _DescriptionCard(description: item.description!),
        ],
      ]),
    );
  }
}

class _DescriptionCard extends StatefulWidget {
  final String description;
  const _DescriptionCard({required this.description});

  @override
  State<_DescriptionCard> createState() => _DescriptionCardState();
}

class _DescriptionCardState extends State<_DescriptionCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final Color linkColor = Colors.blue.shade600;
    return _SectionCard(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text('description'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
      const SizedBox(height: Dimensions.paddingSizeSmall),
      // HTML has no line limit, so collapsed it lays out at full height inside a fixed scroll view that clips it to about four lines.
      ConstrainedBox(
        constraints: BoxConstraints(maxHeight: _isExpanded ? double.infinity : Dimensions.fontSizeDefault * 1.4 * 4),
        child: SingleChildScrollView(primary: false, physics: const NeverScrollableScrollPhysics(), child: HtmlWidget(
          widget.description,
          textStyle: robotoRegular.copyWith(color: Theme.of(context).disabledColor, height: 1.4),
          onTapUrl: (String url) => launchUrlString(url),
        )),
      ),
      const SizedBox(height: Dimensions.paddingSizeSmall),
      Center(child: InkWell(
        onTap: () => setState(() => _isExpanded = !_isExpanded),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text((_isExpanded ? 'see_less' : 'see_more').tr, style: robotoRegular.copyWith(color: linkColor)),
          Icon(_isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 20, color: linkColor),
        ]),
      )),
    ]));
  }
}

class _SectionCard extends StatelessWidget {
  final Widget child;
  final bool isHighlighted;
  const _SectionCard({super.key, required this.child, this.isHighlighted = false});

  @override
  Widget build(BuildContext context) {
    const Color highlightColor = Color(0xFFFF2424);
    return AnimatedContainer(
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOut,
      width: double.infinity,
      padding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge),
        border: Border.all(color: isHighlighted ? highlightColor : Colors.transparent, width: isHighlighted ? 2 : 1.5),
        boxShadow: isHighlighted ? [BoxShadow(color: highlightColor.withValues(alpha: 0.18), blurRadius: 14, spreadRadius: 1)] : null,
      ),
      child: child,
    );
  }
}

class _SpecificationRow extends StatelessWidget {
  final String label;
  final String value;
  const _SpecificationRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
      const SizedBox(width: Dimensions.paddingSizeDefault),
      Expanded(child: Text(value, textAlign: TextAlign.end, style: robotoRegular)),
    ]);
  }
}

class _PharmacyOfferRow extends StatelessWidget {
  final ItemStoreModel offer;
  final bool isSelected;
  final bool showDivider;
  final VoidCallback? onTap;
  const _PharmacyOfferRow({required this.offer, required this.isSelected, required this.showDivider, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final TextStyle mutedStyle = robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor);
    final bool isOutOfStock = !isPharmacyStoreInStock(offer);

    return Column(children: [
      if(showDivider) Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
      InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
          child: Row(children: [
            ClipOval(child: CustomImage(image: offer.storeLogoFullUrl ?? '', height: 44, width: 44)),
            const SizedBox(width: Dimensions.paddingSizeSmall),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisSize: MainAxisSize.min, children: [
              Text(offer.storeName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge)),
              if(isOutOfStock)
                Text('out_of_stock'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).colorScheme.error)),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Text(PriceConverter.convertPrice(offer.discountedPrice), textDirection: TextDirection.ltr, style: robotoBold),
              if((offer.price ?? 0) > (offer.discountedPrice ?? 0))
                Text(PriceConverter.convertPrice(offer.price), textDirection: TextDirection.ltr, style: mutedStyle.copyWith(decoration: TextDecoration.lineThrough)),
            ]),
            if(onTap != null) ...[
              const SizedBox(width: Dimensions.paddingSizeSmall),
              Icon(
                isSelected ? Icons.radio_button_checked : Icons.radio_button_off, size: 24,
                color: isSelected ? Theme.of(context).primaryColor : Theme.of(context).disabledColor.withValues(alpha: 0.5),
              ),
            ],
          ]),
        ),
      ),
    ]);
  }
}

class PharmacyItemBottomBar extends StatelessWidget {
  final Item item;
  final ItemController itemController;
  final List<ItemStoreModel> offers;
  final int? selectedOffer;
  final int? selectedVariation;
  final int? cartId;
  final bool inStorePage;
  final VoidCallback onChoosePharmacy;
  final VoidCallback onChooseType;
  const PharmacyItemBottomBar({super.key, required this.item, required this.itemController, required this.offers,
    required this.selectedOffer, required this.selectedVariation, this.cartId, required this.inStorePage, required this.onChoosePharmacy, required this.onChooseType,
  });

  Future<void> _addToCart(BuildContext context, ItemStoreModel store, Variation? variation) async {
    final int? storeId = store.storeId;
    if(storeId == null) {
      return;
    }
    final bool isAdded = await itemController.addLoadedItemToCart(
      storeId: storeId, stock: variation?.stock ?? store.stock, price: _pharmacyUnitPrice(store, variation), variation: variation, cartId: cartId,
    );
    if(isAdded && context.mounted) {
      // Popped through the sheet's own navigator: Get.back would close the "added to cart" snackbar instead.
      Navigator.of(context).pop();
      if(cartId != null || inStorePage) {
        return;
      }
      // An empty slug makes GetX match the parent '/' route and build the dashboard instead of the store.
      Get.toNamed(
        RouteHelper.getStoreRoute(id: storeId, page: 'store', slug: 'store_$storeId'),
        arguments: StoreScreen(store: Store(id: storeId), fromModule: false, fromGlobalCart: true),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final ItemStoreModel? store = selectedOffer != null && selectedOffer! < offers.length ? offers[selectedOffer!] : null;
    final Variation? variation = (store?.variations.isNotEmpty ?? false) && selectedVariation != null && selectedVariation! < store!.variations.length ? store.variations[selectedVariation!] : null;
    // A restock request is per pharmacy, so it only fits when no type of it can be bought.
    final bool isStoreOutOfStock = store != null && (!isPharmacyStoreInStock(store) || (store.variations.isNotEmpty && store.variations.every(isPharmacyTypeOutOfStock)));

    return Container(
      color: Theme.of(context).cardColor,
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      child: SafeArea(top: false, child: offers.isEmpty || isStoreOutOfStock ? _RestockButton(
        itemId: item.id, storeId: store?.storeId,
      ) : store == null ? CustomButton(
        buttonText: 'choose_pharmacy'.tr,
        onPressed: onChoosePharmacy,
      ) : store.variations.isNotEmpty && variation == null ? CustomButton(
        buttonText: 'select_variation'.tr,
        onPressed: onChooseType,
      ) : variation != null && isPharmacyTypeOutOfStock(variation) ? CustomButton(
        buttonText: 'out_of_stock'.tr,
        onPressed: null,
      ) : _CartBar(
        itemController: itemController, store: store, variation: variation,
        buttonText: cartId != null ? 'update_in_cart'.tr : 'add_to_cart'.tr,
        onAddToCart: () => _addToCart(context, store, variation),
      )),
    );
  }
}

class _RestockButton extends StatelessWidget {
  final int? itemId;
  final int? storeId;
  const _RestockButton({required this.itemId, required this.storeId});

  @override
  Widget build(BuildContext context) {
    final bool isRestockActive = Get.find<SplashController>().configModel?.pharmacyRestockNotificationStatus ?? false;
    // A request is per store, so without one (no pharmacy sells it) there is nothing to ask for.
    if(!isRestockActive || itemId == null || storeId == null) {
      return CustomButton(buttonText: 'out_of_stock'.tr, onPressed: null);
    }
    return GetBuilder<PharmacyItemController>(builder: (pharmacyItemController) {
      if(AuthHelper.isLoggedIn() && pharmacyItemController.isRestockRequested(storeId, itemId)) {
        return CustomButton(buttonText: 'we_will_notify_you_when_available'.tr, onPressed: null);
      }
      return CustomButton(
        buttonText: 'notify_me_when_available'.tr,
        isLoading: pharmacyItemController.isRequestingRestock,
        // Read on tap: logging in from here returns to this sheet without rebuilding it.
        onPressed: () => AuthHelper.isLoggedIn() ? pharmacyItemController.requestRestockNotification(itemId!, storeId!)
            : Get.toNamed(RouteHelper.getSignInRoute(Get.currentRoute)),
      );
    });
  }
}

class _CartBar extends StatelessWidget {
  final ItemController itemController;
  final ItemStoreModel store;
  final Variation? variation;
  final String buttonText;
  final VoidCallback onAddToCart;
  const _CartBar({required this.itemController, required this.store, required this.variation, required this.buttonText, required this.onAddToCart});

  @override
  Widget build(BuildContext context) {
    final int quantity = itemController.quantity ?? 1;
    return Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Text('total'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
        const SizedBox(width: Dimensions.paddingSizeExtraSmall),
        Expanded(child: Text(Get.find<SplashController>().configModel?.systemTaxIncludeStatus == 1 ? 'vat_tax_inc'.tr : '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(
          fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor,
        ))),
        PriceConverter.convertAnimationPrice(_pharmacyUnitPrice(store, variation) * quantity, textStyle: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
      ]),
      const SizedBox(height: Dimensions.paddingSizeDefault),

      Row(children: [
        SheetQuantityButton(
          icon: Icons.remove,
          onTap: () {
            if(quantity > 1) {
              itemController.setQuantity(false, variation?.stock ?? store.stock, store.maximumCartQuantity, getxSnackBar: true);
            }
          },
        ),
        SizedBox(width: 70, child: Text('$quantity', textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge))),
        SheetQuantityButton(
          icon: Icons.add,
          onTap: () => itemController.setQuantity(true, variation?.stock ?? store.stock, store.maximumCartQuantity, getxSnackBar: true),
        ),
        const SizedBox(width: Dimensions.paddingSizeLarge),
        Expanded(child: CustomButton(
          height: 42, radius: Dimensions.radiusDefault, fontSize: Dimensions.fontSizeDefault,
          isLoading: itemController.isDirectlyAdding, buttonText: buttonText, onPressed: onAddToCart,
        )),
      ]),
    ]);
  }
}

// SUMMARY
// The pharmacy parts of the item sheet: the Out Of Stock and Need Prescription photo badges, the summary (category
// trail, name, expandable plain-text short description, alternatives link that opens a tapped medicine's own sheet (locked to a tapped pharmacy), price, unit and
// the chosen pharmacy's required Type, pharmacy count), the specifications (strength, suitable for, fever & pain, manufacturer, medicine form, generic name, unit), Choose Pharmacy
// (the in-stock pharmacies from the details, each at its own price) and the HTML description card, and the bottom bar that asks for a pharmacy, then shows its
// total, stepper and Add To Cart, which adds to that pharmacy's cart, closes the sheet and opens its store with the cart sheet.
// Opened from a cart row, the button updates that row instead and only closes the sheet. Opened from a store's page,
// it adds to that store and only closes the sheet, and the summary hides the alternatives and the pharmacy count.
// When the chosen pharmacy is out of stock, or every type of it is, the bar asks to be notified when it is back (a guest
// is sent to log in), shows that it already asked, or, with the feature off, just says Out Of Stock. When only the chosen
// type is out of stock and another type is available, the bar just says Out Of Stock.
