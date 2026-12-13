import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/no_data_screen.dart';
import 'package:sixam_mart/common/widgets/paginated_list_view.dart';
import 'package:sixam_mart/features/review/controllers/review_controller.dart';
import 'package:sixam_mart/features/review/widgets/rating_summary_card.dart';
import 'package:sixam_mart/features/review/widgets/review_list_widget.dart';
import 'package:sixam_mart/features/store/domain/models/store_model.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class StoreReviewBottomSheet extends StatefulWidget {
  final Store store;
  const StoreReviewBottomSheet({super.key, required this.store});

  // Desktop keeps the page, which also serves the shareable web route.
  static void open(BuildContext context, Store store) {
    if(ResponsiveHelper.isDesktop(context)) {
      Get.toNamed(RouteHelper.getStoreReviewRoute(store.id, store.name, store, slug: store.slug ?? store.name!));
      return;
    }
    Get.bottomSheet(
      StoreReviewBottomSheet(store: store),
      isScrollControlled: true, backgroundColor: Colors.transparent,
    );
  }

  @override
  State<StoreReviewBottomSheet> createState() => _StoreReviewBottomSheetState();
}

class _StoreReviewBottomSheetState extends State<StoreReviewBottomSheet> {
  final ValueNotifier<bool> _isFullScreen = ValueNotifier<bool>(true);

  @override
  void initState() {
    super.initState();
    Get.find<ReviewController>().getStoreReviewList('${widget.store.id}');
  }

  @override
  void dispose() {
    _isFullScreen.dispose();
    super.dispose();
  }

  bool _updateCorners(DraggableScrollableNotification notification) {
    _isFullScreen.value = notification.maxExtent - notification.extent < 0.01;
    return false;
  }

  @override
  Widget build(BuildContext context) {
    // Opens full screen and can be pulled down to half before it closes, like the pharmacy item sheet.
    return NotificationListener<DraggableScrollableNotification>(
      onNotification: _updateCorners,
      child: DraggableScrollableSheet(
        initialChildSize: 1, minChildSize: 0.5, maxChildSize: 1, expand: false, snap: true,
        builder: (BuildContext context, ScrollController scrollController) => ValueListenableBuilder<bool>(
          valueListenable: _isFullScreen,
          builder: (BuildContext context, bool isFullScreen, Widget? child) => Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(isFullScreen ? 0 : Dimensions.radiusExtraLarge)),
            ),
            child: child,
          ),
          child: Column(children: [
            Padding(
              padding: EdgeInsets.fromLTRB(
                Dimensions.paddingSizeLarge, MediaQuery.paddingOf(context).top + Dimensions.paddingSizeExtraOverLarge + Dimensions.paddingSizeSmall,
                Dimensions.paddingSizeDefault, Dimensions.paddingSizeDefault,
              ),
              child: Row(children: [
                Expanded(child: Text('ratings_and_review'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge))),
                InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => Get.back(),
                  child: Container(
                    height: 36, width: 36,
                    decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
                    child: Icon(Icons.close, size: 18, color: Theme.of(context).textTheme.bodyLarge?.color),
                  ),
                ),
              ]),
            ),
            Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),

            Expanded(child: GetBuilder<ReviewController>(builder: (reviewController) {
              if(reviewController.storeReviewList == null) {
                return const Center(child: CircularProgressIndicator());
              }
              if(reviewController.storeReviewList!.isEmpty) {
                return Center(child: NoDataScreen(text: 'no_review_found'.tr));
              }
              return SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  RatingSummaryCard(
                    averageRating: widget.store.avgRating ?? 0,
                    ratingCount: widget.store.ratingCount ?? 0,
                    ratings: widget.store.ratings,
                  ),
                  const SizedBox(height: Dimensions.paddingSizeLarge),

                  Text(
                    '${'reviews'.tr} (${reviewController.storeReviewTotalSize ?? reviewController.storeReviewList!.length})',
                    style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
                  ),
                  const SizedBox(height: Dimensions.paddingSizeDefault),

                  PaginatedListView(
                    scrollController: scrollController,
                    totalSize: reviewController.storeReviewTotalSize,
                    offset: reviewController.storeReviewOffset,
                    onPaginate: (int? offset) async => await reviewController.getStoreReviewList('${widget.store.id}', offset: offset!),
                    itemView: ReviewListWidget(reviewController: reviewController, storeName: widget.store.name),
                  ),
                ]),
              );
            })),
          ]),
        ),
      ),
    );
  }
}

// SUMMARY
// Full-screen bottom sheet showing a store's rating summary and its paged reviews, opened from the store page on phones and
// pulled down to half before it closes. On desktop open() goes to the review page instead.
