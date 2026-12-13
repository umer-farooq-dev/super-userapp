import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/featured_store.dart';
import 'package:sixam_mart/common/widgets/last_visited_store_section.dart';
import 'package:sixam_mart/common/widgets/lazy_sliver.dart';
import 'package:sixam_mart/common/widgets/title_widget.dart';
import 'package:sixam_mart/features/banner/controllers/banner_controller.dart';
import 'package:sixam_mart/features/bogo_offer/controllers/bogo_offer_controller.dart';
import 'package:sixam_mart/features/bundle/controllers/bundle_controller.dart';
import 'package:sixam_mart/features/bundle/widgets/bundle_section_widget.dart';
import 'package:sixam_mart/features/category/controllers/category_controller.dart';
import 'package:sixam_mart/features/dashboard/widgets/banner_slider.dart';
import 'package:sixam_mart/features/dashboard/widgets/bogo_offer_card_widget.dart';
import 'package:sixam_mart/features/dashboard/widgets/category_section.dart';
import 'package:sixam_mart/features/dashboard/widgets/explore_restaurant_section.dart';
import 'package:sixam_mart/features/dashboard/widgets/just_for_you_section.dart';
import 'package:sixam_mart/features/dashboard/widgets/last_orders_section_widget.dart';
import 'package:sixam_mart/features/dashboard/widgets/search_header_widget.dart';
import 'package:sixam_mart/features/dashboard/widgets/sliver_gap.dart';
import 'package:sixam_mart/features/dashboard/widgets/top_picks_near_you_widget.dart';
import 'package:sixam_mart/features/home/controllers/advertisement_controller.dart';
import 'package:sixam_mart/features/home/widgets/views/promotional_banner_view.dart';
import 'package:sixam_mart/features/item/controllers/campaign_controller.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/features/pharmacy_module/home/widgets/prescription_order_widget.dart';
import 'package:sixam_mart/features/pharmacy_module/home/widgets/quick_and_emergency_delivery_widget.dart';
import 'package:sixam_mart/features/pharmacy_module/home/widgets/quick_delivery_card.dart';
import 'package:sixam_mart/features/pharmacy_module/home/widgets/shop_by_condition.dart';
import 'package:sixam_mart/features/pharmacy_module/item/controllers/pharmacy_item_controller.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/controllers/prescription_controller.dart';
import 'package:sixam_mart/features/reels/controllers/reels_controller.dart';
import 'package:sixam_mart/features/reels/widgets/reels_section_widget.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/store/controllers/store_controller.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/module_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sliver_tools/sliver_tools.dart';

class PharmacyModuleScreen extends StatefulWidget {
  final Key searchHeaderKey;
  final Key exploreRestaurantKey;
  final ScrollController scrollController;
  final bool isSearchPinned;
  const PharmacyModuleScreen({super.key, required this.searchHeaderKey, required this.exploreRestaurantKey, required this.scrollController, this.isSearchPinned = false});

  @override
  State<PharmacyModuleScreen> createState() => _PharmacyModuleScreenState();
}

class _PharmacyModuleScreenState extends State<PharmacyModuleScreen> {

  @override
  Widget build(BuildContext context) {
    return MultiSliver(children: [
      // Section: search and quick filters
      SliverToBoxAdapter(
        child: Visibility(
          visible: !widget.isSearchPinned,
          maintainSize: true, maintainState: true, maintainAnimation: true,
          child: SearchAndQuickFilterWidget(key: widget.searchHeaderKey, isPinned: false),
        ),
      ),

      sliverGepY(value: Dimensions.paddingSizeExtraSmall),

      // prescription order — the card and its gap follow the admin's prescription order setting
      if(Get.find<SplashController>().configModel?.prescriptionStatus == true) ...[
        LazySliver(
          onReveal: () {
            if(AuthHelper.isLoggedIn()) {
              Get.find<PrescriptionController>().getPrescriptionRequests(1);
            }
          },
          sliver: SliverToBoxAdapter(child: GetBuilder<PrescriptionController>(builder: (controller) {
            return PrescriptionOrderWidget(reviewCount: controller.requestList?.totalSize ?? 0);
          })),
        ),
        sliverGepY(value: 32),
      ],

      // shop by condition — section + gap collapse when empty
      GetBuilder<PharmacyItemController>(builder: (controller) {
        final visible = controller.commonConditions == null || controller.commonConditions!.isNotEmpty;
        return _conditionalSection(visible: visible, slivers: [
          ShopByConditionSection(title: 'shop_by_condition'.tr,),
          sliverGepY(value: 32),
        ]);
      }),

      // category — whole gradient block + gap collapse when empty
      GetBuilder<CategoryController>(builder: (controller) {
        final visible = controller.categoryList == null || controller.categoryList!.isNotEmpty;
        return _conditionalSection(visible: visible, slivers: [
          SliverToBoxAdapter(child: Container(
            padding: const EdgeInsets.only(top: 20, bottom: 16),
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusLarge)),
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.blueAccent.withAlpha(30), Colors.blueAccent.withAlpha(5),],
              )
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                  child: TitleWidget(title: 'categories'.tr),
                ),
                const SizedBox(height: 16),
                const CategorySection(asList: false),
              ],
            ),
          )),
        ]);
      }),

      LazySliver(
        onReveal: () {
          if(AuthHelper.isLoggedIn() && Get.find<SplashController>().configModel?.repeatOrderOption == 1) {
            Get.find<OrderController>().getLastOrders(isHome: false);
          }
        },
        sliver: GetBuilder<OrderController>(builder: (controller) {
          final visible = controller.lastOrders == null || controller.lastOrders!.isNotEmpty;
          return _conditionalSection(visible: visible, slivers: [
            const SliverToBoxAdapter(child: LastOrdersSectionWidget(moduleType: AppConstants.pharmacy)),
            sliverGepY(value: 25),
          ]);
        }),
      ),

      LazySliver(
        onReveal: () {
          if(AuthHelper.isLoggedIn() && Get.find<SplashController>().configModel?.repeatOrderOption == 1) {
            Get.find<StoreController>().getVisitAgainStoreList(fromModule: true);
          }
        },
        sliver: GetBuilder<StoreController>(builder: (controller) {
          final visible = controller.visitAgainStoreList == null || controller.visitAgainStoreList!.isNotEmpty;
          return _conditionalSection(visible: visible, slivers: [
            const SliverToBoxAdapter(child: LastVisitedStoreSection()),
            sliverGepY(value: 32),
          ]);
        }),
      ),

      // banner
      LazySliver(
        onReveal: () => Get.find<BannerController>().getBannerList(true),
        sliver: GetBuilder<BannerController>(builder: (controller) {
          final visible = controller.bannerImageList == null || controller.bannerImageList!.isNotEmpty;
          return _conditionalSection(visible: visible, slivers: [
            const SliverToBoxAdapter(child: BannerSliderWidget()),
            sliverGepY(value: 24),
          ]);
        }),
      ),

      LazySliver(
        onReveal: () {
          Get.find<StoreController>().getQuickDeliveryStoreList(reload: true);
          Get.find<StoreController>().getVerifiedStoreList(reload: true, notify: false);
        },
        sliver: GetBuilder<StoreController>(builder: (controller) {
          final quickStores = controller.quickDeliveryStoreList?.stores;
          final bool quickVisible = controller.quickDeliveryStoreList == null || (quickStores != null && quickStores.isNotEmpty);
          final bool verifiedVisible = controller.verifiedStoreList == null || controller.verifiedStoreList!.isNotEmpty;
          return _conditionalSection(visible: quickVisible || verifiedVisible, slivers: [
            SliverToBoxAdapter(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.blueAccent.withAlpha(30),
                      Colors.blueAccent.withAlpha(5),
                    ],
                  ),
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 24),
                    // Section: quick Delivery
                    QuickAndEmergencyDeliveryWidget(isQuick: true, title: "quick_emergency_delivery".tr, subTitle: 'fastest_delivery_pharmacy'.tr,),
                    const SizedBox(height: 38),

                    // Section: top picks carousel
                    TopPicksNearYouWidget(title: "verified_pharmacies".tr, subTitle: "secure_buying_experience".tr, isVerifiedStore: true,),
                  ],
                ),
              ),
            ),
            sliverGepY(value: 32),
          ]);
        }),
      ),

      // Section: featured stores list
      LazySliver(
        onReveal: () => Get.find<AdvertisementController>().getAdvertisementList(),
        sliver: GetBuilder<AdvertisementController>(builder: (controller) {
          final visible = controller.advertisementList == null || controller.advertisementList!.isNotEmpty;
          return _conditionalSection(visible: visible, slivers: [
            sliverPadX(child: const FeaturedStore()),
            sliverGepY(value: 21),
          ]);
        }),
      ),

      // Section: BOGO offers — the whole block hides itself when no offer is live
      LazySliver(
        onReveal: () => Get.find<BogoOfferController>().getBogoHomeData(),
        sliver: GetBuilder<BogoOfferController>(builder: (controller) {
          return _conditionalSection(visible: controller.showHomeCard, slivers: [
            sliverGepY(value: Dimensions.paddingSizeDefault),
            const SliverToBoxAdapter(child: BogoOfferCardWidget()),
          ]);
        }),
      ),

      // reels
      LazySliver(
        onReveal: () => Get.find<ReelsController>().getReelsList(offset: 1),
        sliver: GetBuilder<ReelsController>(builder: (controller) {
          final visible = (controller.reelsList == null && controller.isLoading)
              || (controller.reelsList != null && controller.reelsList!.isNotEmpty);
          return _conditionalSection(visible: visible, slivers: [
            const SliverToBoxAdapter(child: ReelsSectionWidget()),
          ]);
        }),
      ),

      LazySliver(
        onReveal: () {
          Get.find<CampaignController>().getBasicCampaignList(true);
          Get.find<CampaignController>().getItemCampaignList(true);
        },
        sliver: GetBuilder<CampaignController>(builder: (controller) {
          final visible = controller.itemCampaignList == null || controller.itemCampaignList!.isNotEmpty;
          return _conditionalSection(visible: visible, slivers: [
            sliverGepY(value: 21),
            const SliverToBoxAdapter(child: JustForYouSection()),
            ModuleHelper.isBundleEnabled(moduleType: AppConstants.pharmacy) ?  const SizedBox.shrink() : sliverGepY(value: 48),
          ]);
        }),
      ),
      

      // Section: bundle items — the block hides itself when the module has no
      // bundles, which is also what the endpoint returns when the feature is off.
      LazySliver(
        onReveal: () {
          if(ModuleHelper.isBundleEnabled(moduleType: AppConstants.pharmacy)) {
            Get.find<BundleController>().getBundleHome();
          }
        },
        sliver: GetBuilder<BundleController>(builder: (controller) {
          return _conditionalSection(visible: controller.homeBundles?.isNotEmpty ?? false, slivers: [
            sliverGepY(value: Dimensions.paddingSizeSmall),
            const SliverToBoxAdapter(child: BundleSectionWidget()),
          ]);
        }),
      ),

      // Section: self care / OTC — leading + trailing gap collapse with it
      LazySliver(
        onReveal: () => Get.find<PharmacyItemController>().getBasicMedicine(true, false),
        sliver: GetBuilder<PharmacyItemController>(builder: (controller) {
          final products = controller.basicMedicineModel?.products;
          final visible = products == null || products.isNotEmpty;
          return _conditionalSection(visible: visible, slivers: [
            SliverToBoxAdapter(child: QuickDeliveryCardSection(title: 'self_care_otc'.tr, subTitle:'no_prescription_required'.tr)),
            sliverGepY(value: 25),
          ]);
        }),
      ),

      // Section: promotional banner
      LazySliver(
        onReveal: () => Get.find<BannerController>().getPromotionalBannerList(true),
        sliver: const PromotionalBannerSliver(),
      ),
      sliverGepY(value: Dimensions.paddingSizeDefault),

      SliverToBoxAdapter(child: Container(
        height: 5, width: double.infinity, color: Theme.of(context).disabledColor.withValues(alpha: 0.2),
      )),
      sliverGepY(value: Dimensions.paddingSizeDefault),

      // Section: explore restaurants
      LazySliver(
        onReveal: () => Get.find<StoreController>().getStoreList(1, true),
        sliver: ExploreRestaurantSection(title: 'explore_pharmacy'.tr ,exploreRestaurantKey: widget.exploreRestaurantKey, scrollController: widget.scrollController),
      ),

    ]);
  }
}

// Renders a section together with its trailing/leading spacing, or nothing at
// all — dropping the gap — when the section has loaded but is empty. Always
// returns exactly one sliver so it stays valid inside the parent MultiSliver.
Widget _conditionalSection({required bool visible, required List<Widget> slivers}) {
  return visible
      ? MultiSliver(children: slivers)
      : const SliverToBoxAdapter(child: SizedBox.shrink());
}

// SUMMARY
// Home screen for the pharmacy module. Stacks the search header, prescription order card (with the
// customer's submitted request count, shown only when the prescription order setting is on),
// shop-by-condition, categories, orders, stores, banners, offers, reels, bundles and OTC
// sections, loading each lazily and collapsing the ones that come back empty.
