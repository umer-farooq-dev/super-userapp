import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/classifieds/screens/classified_screen.dart';
import 'package:sixam_mart/features/dashboard/screens/dashboard_screen.dart';
import 'package:sixam_mart/features/home/screens/all_stores_screen.dart';
import 'package:sixam_mart/features/monetization/screens/boost_and_kyc_screen.dart';
import 'package:sixam_mart/features/offer/offer_screen.dart';
import 'package:sixam_mart/features/reels/screens/tiktok_reels_screen.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class QuickFiltersWidget extends StatelessWidget {
  final bool? isPadding;
  final List<FoodModuleQuickFilterItem> items;
  // When provided, overrides the built-in food navigation so other modules
  // (e.g. service) can own their filter taps.
  final void Function(FoodModuleQuickFilterItem item)? onItemTap;

  const QuickFiltersWidget({
    super.key,
    this.isPadding = false,
    this.onItemTap,
    this.items = const [
      FoodModuleQuickFilterItem(titleKey: 'offers', image: Images.offerImage),
      FoodModuleQuickFilterItem(titleKey: 'express_delivery', image: Images.expressDelivery),
      FoodModuleQuickFilterItem(titleKey: 'top_rated', icon: Icons.workspace_premium_rounded, color: Color(0xFFFFB800)),
      FoodModuleQuickFilterItem(titleKey: 'nearby', image: Images.nearByIcon),
    ],
  });

  @override
  Widget build(BuildContext context) {
    final features = Get.isRegistered<SplashController>()
        ? Get.find<SplashController>().configModel?.superAppFeatures
        : null;
    final List<FoodModuleQuickFilterItem> effectiveItems = [
      if (features == null || features.liveSelling)
        const FoodModuleQuickFilterItem(titleKey: 'live_reels', icon: Icons.live_tv_rounded, color: Color(0xFFE11D48)),
      if (features == null || features.c2cClassifieds)
        const FoodModuleQuickFilterItem(titleKey: 'classifieds', icon: Icons.storefront_rounded, color: Color(0xFF059669)),
      const FoodModuleQuickFilterItem(titleKey: 'boost_kyc', icon: Icons.rocket_launch_rounded, color: Color(0xFFD97706)),
      ...items,
    ];

    return SizedBox(
      height: 40,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
        itemCount: effectiveItems.length,
        separatorBuilder: (context, index) => const SizedBox(width: Dimensions.paddingSizeSmall),
        itemBuilder: (context, index) {
          final FoodModuleQuickFilterItem item = effectiveItems[index];
          final padding = index == 0 ? const EdgeInsets.only(left: 16)
            : index == effectiveItems.length - 1 ? const EdgeInsets.only(right: 16) : EdgeInsets.zero;
          return Padding(
            padding: (isPadding ?? false) ? padding : EdgeInsets.zero,
            child: _QuickFilterCard(item: item, onTap: () {
              if (item.titleKey == 'live_reels' || item.titleKey == 'classifieds' || item.titleKey == 'boost_kyc') {
                _handleTap(context, item);
              } else {
                onItemTap != null ? onItemTap!(item) : _handleTap(context, item);
              }
            }),
          );
        },
      ),
    );
  }

  void _handleTap(BuildContext context, FoodModuleQuickFilterItem item) {
    switch(item.titleKey) {
      case 'live_reels':
        Get.to(() => const TikTokReelsScreen());
        break;
      case 'classifieds':
        Get.to(() => const ClassifiedsScreen());
        break;
      case 'boost_kyc':
        Get.to(() => const BoostAndKycScreen());
        break;
      case 'offers':
        // Switch the dashboard to its Offers tab in place (navbar stays visible
        // and the Offers tab highlights). Fall back to pushing the screen when
        // this widget is rendered outside the dashboard.
        if (!DashboardScreenState.switchToTab(context, DashboardScreenState.offersPageIndex)) {
          Get.to(() => const OfferScreen());
        }
        break;
      case 'express_delivery':
        Get.to(() => const AllStoresScreen());
        break;
      case 'top_rated':
        Get.to(() => const AllStoresScreen(mode: AllStoresMode.topRated));
        break;
      case 'nearby':
        Get.to(() => const AllStoresScreen(mode: AllStoresMode.nearBy));
        break;
      default:
        // Other filters are tappable for visual affordance but have no action wired yet.
        break;
    }
  }
}

class _QuickFilterCard extends StatelessWidget {
  final FoodModuleQuickFilterItem item;
  final VoidCallback onTap;

  const _QuickFilterCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final Color borderColor = Theme.of(context).disabledColor.withValues(alpha: 0.18);
    final BorderRadius radius = BorderRadius.circular(Dimensions.radiusExtraLarge + Dimensions.radiusSmall);

    return Center(
      child: Material(
        color: Theme.of(context).cardColor,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: Dimensions.paddingSizeSmall,
              vertical: Dimensions.paddingSizeSmall - 2,
            ),
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                (item.image != null)
                    ? Image.asset(item.image!, height: 14)
                    : Icon(item.icon, size: 14, color: item.color),
                const SizedBox(width: Dimensions.paddingSizeSmall),
                Text(
                  item.titleKey.tr,
                  style: robotoSemiBold.copyWith(
                    fontSize: Dimensions.fontSizeSmall,
                    color: Theme.of(context).textTheme.bodyLarge?.color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class FoodModuleQuickFilterItem {
  final String? image;
  final String titleKey;
  final IconData? icon;
  final Color? color;

  const FoodModuleQuickFilterItem({
    this.image,
    required this.titleKey,
    this.icon,
    this.color,
  });
}
