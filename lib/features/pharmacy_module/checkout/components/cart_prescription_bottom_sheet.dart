import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/cart/domain/models/cart_model.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/pharmacy_checkout.dart';

class CartPrescriptionBottomSheet extends StatefulWidget {
  const CartPrescriptionBottomSheet({super.key});

  @override
  State<CartPrescriptionBottomSheet> createState() => _CartPrescriptionBottomSheetState();
}

class _CartPrescriptionBottomSheetState extends State<CartPrescriptionBottomSheet> {
  bool _isItemListExpanded = true;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PharmacyCheckoutController>(builder: (pharmacyCheckoutController) {
      final List<CartModel> items = pharmacyCheckoutController.prescriptionCartItems;
      return PharmacyFullScreenBottomSheet(
        title: 'prescription'.tr,
        bottomBar: CustomButton(
          buttonText: 'continue'.tr,
          onPressed: pharmacyCheckoutController.pickedPrescriptions.isEmpty ? null : () => Get.back(),
        ),
        children: [
          InkWell(
            onTap: () => setState(() => _isItemListExpanded = !_isItemListExpanded),
            child: Row(children: [
              Expanded(child: Text('${'item_info'.tr} (${items.length})', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge))),
              Container(
                height: 28, width: 28,
                decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(_isItemListExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down, size: 20),
              ),
            ]),
          ),
          if(_isItemListExpanded)
            ...items.map((CartModel cart) => _PrescriptionCartRow(cart: cart)),
          const SizedBox(height: Dimensions.paddingSizeDefault),
          Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          const PharmacySectionCard(children: [PrescriptionUploadSection()]),
        ],
      );
    });
  }
}

class _PrescriptionCartRow extends StatelessWidget {
  final CartModel cart;
  const _PrescriptionCartRow({required this.cart});

  @override
  Widget build(BuildContext context) {
    final Item? item = cart.item;
    final double? variationPrice = cart.variation?.firstOrNull?.price;
    return Padding(
      padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
          ),
          child: CustomImage(image: item?.imageFullUrl ?? cart.thumbnails.firstOrNull ?? '', height: 56, width: 56, fit: BoxFit.cover),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(item?.name ?? cart.bogoDetails?.offerTitle ?? cart.bundleDetails?.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
          Text(
            item == null
                ? PriceConverter.convertPrice(cart.discountedPrice)
                : PriceConverter.convertPrice(variationPrice ?? item.price, discount: item.discount, discountType: item.discountType),
            textDirection: TextDirection.ltr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),
          if(item?.unitType?.isNotEmpty ?? false)
            Text(
              '${'per'.tr} ${item!.unitType}'.capitalizeFirst!,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor),
            ),
        ])),
      ]),
    );
  }
}

// SUMMARY
// Full-height sheet for a cart's prescription. Lists the cart's prescription medicines with their photo, price and unit
// in a collapsible Item Info, holds the upload area, and enables Continue once at least one file is picked.
