import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/confirmation_bottom_sheet.dart';
import 'package:sixam_mart/common/widgets/custom_app_bar.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:sixam_mart/common/widgets/paginated_list_view.dart';
import 'package:sixam_mart/features/pharmacy_module/common/widgets/prescription_image_viewer.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/controllers/prescription_controller.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/models/prescription_request_model.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/screen/request_details_screen.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/widgets/pharmacy_info_row.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

part '../widgets/pharmacy_response_card.dart';

class PrescriptionOrderListScreen extends StatefulWidget {
  final int? requestId;
  final int? offerId;
  const PrescriptionOrderListScreen({super.key, this.requestId, this.offerId});

  static void show({int? requestId, int? offerId}) => Get.to(() => PrescriptionOrderListScreen(requestId: requestId, offerId: offerId));

  @override
  State<PrescriptionOrderListScreen> createState() => _PrescriptionOrderListScreenState();
}

class _PrescriptionOrderListScreenState extends State<PrescriptionOrderListScreen> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    final PrescriptionController prescriptionController = Get.find<PrescriptionController>();
    prescriptionController.getPrescriptionRequests(1).then((_) {
      // There is no single-request endpoint, so a tapped offer push finds its request in the first page.
      final PrescriptionRequestModel? request = widget.offerId == null ? null
          : prescriptionController.requestList?.requests.firstWhereOrNull((PrescriptionRequestModel request) => request.id == widget.requestId);
      if(request != null && mounted) {
        RequestDetailsScreen.show(context, request, widget.offerId!);
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: CustomAppBar(title: 'prescription_order_list'.tr),
      body: GetBuilder<PrescriptionController>(builder: (prescriptionController) {
        final PrescriptionRequestListModel? requestList = prescriptionController.requestList;
        if(requestList == null) {
          return const Center(child: CircularProgressIndicator());
        }
        if(requestList.requests.isEmpty) {
          return NoDataScreen(text: 'no_prescription_request_found'.tr);
        }
        return SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.all(17),
          child: PaginatedListView(
            scrollController: _scrollController,
            totalSize: requestList.totalSize,
            offset: requestList.offset,
            onPaginate: (int? offset) => prescriptionController.getPrescriptionRequests(offset!),
            itemView: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: requestList.requests.length,
              separatorBuilder: (_, _) => const SizedBox(height: 20),
              itemBuilder: (context, index) => _PrescriptionRequestCard(request: requestList.requests[index]),
            ),
          ),
        );
      }),
    );
  }
}

class _PrescriptionRequestCard extends StatelessWidget {
  final PrescriptionRequestModel request;
  const _PrescriptionRequestCard({required this.request});

  static const double _imageHeight = 320;
  static const double _imageWidth = 240;

  @override
  Widget build(BuildContext context) {
    const Color accentColor = Color(0xFF3979E0);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeLarge),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 4, offset: const Offset(0, 1))],
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: Dimensions.paddingSizeLarge, right: 16),
          child: Row(children: [
            Expanded(child: Text(
              request.createdAt == null ? '' : '${'order_created'.tr}: ${DateConverter.isoStringToDayMonthYearTime(request.createdAt!)}',
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
            )),
            PopupMenuButton<bool>(
              icon: Icon(Icons.more_vert, size: 20, color: Theme.of(context).textTheme.bodyLarge?.color),
              padding: EdgeInsets.zero,
              style: IconButton.styleFrom(minimumSize: Size.zero, tapTargetSize: MaterialTapTargetSize.shrinkWrap),
              // Opens below the button instead of over it.
              position: PopupMenuPosition.under,
              color: Theme.of(context).cardColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
              // Runs after the menu has closed, so closing the menu cannot take the sheet with it.
              onSelected: (_) => ConfirmationBottomSheet.show(
                icon: Images.warning,
                description: 'are_you_sure_to_cancel_this_request'.tr,
                onYesPressed: () {
                  Get.back();
                  Get.find<PrescriptionController>().cancelPrescriptionRequest(request.id!);
                },
              ),
              itemBuilder: (context) => [PopupMenuItem<bool>(
                value: true,
                child: Row(children: [
                  Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Text('cancel_order'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge)),
                ]),
              )],
            ),
          ]),
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        SizedBox(
          height: _imageHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: Dimensions.paddingSizeLarge, right: 16),
            itemCount: request.attachmentFullUrls.length,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (context, index) => InkWell(
              onTap: () => Get.to(
                () => PrescriptionImageViewer.urls(urls: request.attachmentFullUrls, initialIndex: index),
                fullscreenDialog: true,
              ),
              borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
                  border: Border.all(color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(Dimensions.radiusMedium - 1),
                  child: CustomImage(image: request.attachmentFullUrls[index], height: _imageHeight, width: _imageWidth, fit: BoxFit.cover),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeLarge),

        if(request.pharmacyResponses.isEmpty)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(left: Dimensions.paddingSizeLarge, right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F6FD),
              borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
            ),
            child: Text('no_pharmacies_responded_yet'.tr, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: accentColor)),
          )
        else ...[
          Padding(
            padding: const EdgeInsets.only(left: Dimensions.paddingSizeLarge, right: 16),
            child: Text(
              '${'responded_pharmacies'.tr} (${request.pharmacyResponses.length})',
              style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault, height: 1.1, letterSpacing: -0.42, color: Theme.of(context).disabledColor),
            ),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          SizedBox(
            height: 109,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: Dimensions.paddingSizeLarge, right: 16),
              itemCount: request.pharmacyResponses.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) => _PharmacyResponseCard(request: request, response: request.pharmacyResponses[index]),
            ),
          ),
        ],
      ]),
    );
  }
}

// SUMMARY
// List of the customer's prescription requests, loaded from the server ten at a time as it scrolls,
// newest first. Loads its first page from its own initState, not from the caller, so show() is a
// plain navigation call safe to invoke from anywhere, including a notification tap handler. Each card
// shows when the request was created with a menu to cancel the request after a confirmation, a horizontally scrolling strip of its prescription images that
// open full screen when tapped, and either a "no pharmacies responded yet" note or the pharmacies that responded.
// Opened from a prescription offer push, it also opens that offer's request details once the first page loads.
