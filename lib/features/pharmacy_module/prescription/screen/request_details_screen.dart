import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/domain/models/pharmacy_checkout_source.dart';
import 'package:sixam_mart/features/pharmacy_module/checkout/screen/pharmacy_checkout_screen.dart';
import 'package:sixam_mart/features/pharmacy_module/common/components/pharmacy_full_screen_bottomsheet.dart';
import 'package:sixam_mart/features/pharmacy_module/common/widgets/prescription_image_viewer.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/components/unavailable_items_info_bottom_sheet.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/controllers/prescription_controller.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/models/prescription_request_model.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/widgets/pharmacy_info_row.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RequestDetailsScreen extends StatelessWidget {
  final PrescriptionRequestModel request;
  const RequestDetailsScreen({super.key, required this.request});

  static void show(BuildContext context, PrescriptionRequestModel request, int offerId) {
    Get.find<PrescriptionController>().getOfferDetails(request.id!, offerId);
    PharmacyFullScreenBottomSheet.show(context, RequestDetailsScreen(request: request));
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle sectionStyle = robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge);
    return GetBuilder<PrescriptionController>(builder: (prescriptionController) {
      final PharmacyResponseModel? offer = prescriptionController.offerDetails;
      return PharmacyFullScreenBottomSheet(
        title: 'request_details'.tr,
        bottomBar: CustomButton(
          buttonText: 'confirm_order'.tr,
          // GetX keeps checkout as its current route after a sheet opened there, since this sheet is not a page route.
          onPressed: offer == null ? null : () => Get.to(() => PharmacyCheckoutScreen(source: PrescriptionCheckoutSource(
            request: request, response: offer, items: prescriptionController.orderedItems,
          )), preventDuplicates: false),
        ),
        children: [
          if(prescriptionController.isOfferDetailsLoading)
            const Padding(padding: EdgeInsets.all(Dimensions.paddingSizeExtraOverLarge), child: Center(child: CircularProgressIndicator()))
          else if(offer == null)
            NoDataScreen(text: 'no_data_found'.tr)
          else ...[
            Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
              decoration: BoxDecoration(
                color: Theme.of(context).disabledColor.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
              ),
              child: PharmacyInfoRow(response: offer),
            ),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            Center(child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(children: List.generate(request.attachmentFullUrls.length, (index) => Padding(
                padding: EdgeInsets.only(right: index == request.attachmentFullUrls.length - 1 ? 0 : Dimensions.paddingSizeSmall),
                child: InkWell(
                  onTap: () => Get.to(
                    () => PrescriptionImageViewer.urls(urls: request.attachmentFullUrls, initialIndex: index),
                    fullscreenDialog: true,
                  ),
                  child: CustomImage(image: request.attachmentFullUrls[index], height: 300, width: 260, fit: BoxFit.fill),
                ),
              ))),
            )),
            const SizedBox(height: Dimensions.paddingSizeLarge),

            Text('${'available_items'.tr} (${offer.availableItems.length})', style: sectionStyle),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            ...offer.availableItems.map((PrescriptionItemModel item) => Padding(
              padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
              child: _PrescriptionItemRow(item: item, storeId: offer.storeId, trailing: _QuantityChip(quantity: item.quantity)),
            )),

            if(offer.unavailableItems.isNotEmpty) ...[
              Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
              const SizedBox(height: Dimensions.paddingSizeLarge),
              Row(children: [
                Expanded(child: Text('${'unavailable_items'.tr} (${offer.unavailableItems.length})', style: sectionStyle)),
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Get.bottomSheet(const UnavailableItemsInfoBottomSheet(), isScrollControlled: true),
                  child: Icon(Icons.error_outline, size: 22, color: Colors.blue.shade600),
                ),
              ]),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              ...offer.unavailableItems.map((PrescriptionItemModel item) => _UnavailableItemCard(
                item: item, storeId: offer.storeId, prescriptionController: prescriptionController,
              )),
            ],
          ],
        ],
      );
    });
  }
}

class _UnavailableItemCard extends StatelessWidget {
  final PrescriptionItemModel item;
  final int? storeId;
  final PrescriptionController prescriptionController;
  const _UnavailableItemCard({required this.item, required this.storeId, required this.prescriptionController});

  @override
  Widget build(BuildContext context) {
    final TextStyle labelStyle = robotoSemiBold.copyWith(fontSize: Dimensions.fontSizeSmall);
    return Container(
      margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
      padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // A medicine the pharmacy typed by name is not in the catalogue, so it has nothing but its name.
        item.itemId != null ? _PrescriptionItemRow(item: item, storeId: storeId)
            : Text(item.name ?? '', style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
          child: Divider(height: 1, color: Theme.of(context).hintColor.withValues(alpha: 0.4)),
        ),
        if(item.alternatives.isEmpty)
          Text('no_alternative_item'.tr, style: labelStyle)
        else ...[
          Text('alternative_item'.tr, style: labelStyle),
          ...item.alternatives.map((PrescriptionItemModel alternative) => Padding(
            padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
            child: _PrescriptionItemRow(item: alternative, storeId: storeId, trailing: Row(mainAxisSize: MainAxisSize.min, children: [
              _QuantityChip(quantity: alternative.quantity),
              const SizedBox(width: Dimensions.paddingSizeSmall),
              SizedBox(
                height: 24, width: 24,
                child: Checkbox(
                  value: prescriptionController.isAlternativeAccepted(alternative.id),
                  onChanged: (_) => prescriptionController.toggleAlternative(alternative.id),
                  activeColor: Theme.of(context).primaryColor,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
                ),
              ),
            ])),
          )),
        ],
      ]),
    );
  }
}

class _PrescriptionItemRow extends StatelessWidget {
  final PrescriptionItemModel item;
  final int? storeId;
  final Widget? trailing;
  const _PrescriptionItemRow({required this.item, required this.storeId, this.trailing});

  @override
  Widget build(BuildContext context) {
    final bool hasDiscount = (item.originalPrice ?? 0) > (item.price ?? 0);
    return InkWell(
      // Opens the medicine locked to this offer's pharmacy, so there is no pharmacy to choose.
      onTap: item.itemId == null ? null : () => Get.find<ItemController>().navigateToItemPage(
        Item(id: item.itemId, name: item.name, moduleType: AppConstants.pharmacy), context, pharmacyStoreId: storeId,
      ),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        height: 56, width: 56,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
          border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(Dimensions.radiusDefault - 2),
          child: CustomImage(image: item.imageFullUrl ?? '', height: 52, width: 52),
        ),
      ),
      const SizedBox(width: Dimensions.paddingSizeDefault),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(item.name ?? '', maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
        // A medicine the pharmacy typed by name has no price.
        if(item.price != null)
          Row(children: [
            Text(PriceConverter.convertPrice(item.price), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge), textDirection: TextDirection.ltr),
            if(hasDiscount) ...[
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),
              Text(
                PriceConverter.convertPrice(item.originalPrice), textDirection: TextDirection.ltr,
                style: robotoRegular.copyWith(color: Theme.of(context).disabledColor, decoration: TextDecoration.lineThrough, fontSize: Dimensions.fontSizeSmall),
              ),
            ],
          ]),
        if(item.unit != null)
          Text('${'per'.tr} ${item.unit}', style: robotoRegular.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall)),
      ])),
      ?trailing,
    ]),
    );
  }
}

class _QuantityChip extends StatelessWidget {
  final int? quantity;
  const _QuantityChip({required this.quantity});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: Dimensions.paddingSizeExtraSmall),
      decoration: BoxDecoration(
        color: Theme.of(context).disabledColor.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
      ),
      child: Text('${'qty'.tr} : ${quantity ?? 0}', style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault)),
    );
  }
}

// SUMMARY
// Details of one pharmacy's offer on a prescription request, loaded from the server when opened: the pharmacy,
// the prescription images, the medicines it has with quantity and price, and, when there are any, the ones it
// lacks (only the name for one typed by name) with the alternatives it offers for each, which the customer can keep or drop. Confirming opens checkout
// with the available medicines and the kept alternatives.
