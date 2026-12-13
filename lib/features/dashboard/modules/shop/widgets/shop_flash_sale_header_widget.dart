import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/features/flash_sale/controllers/flash_sale_controller.dart';
import 'package:sixam_mart/features/flash_sale/domain/models/flash_sale_model.dart';
import 'package:sixam_mart/features/flash_sale/widgets/flash_sale_header_banner.dart';
import 'package:sixam_mart/common/widgets/food_item_card.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/dimensions.dart';

class ShopFlashSaleHeaderWidget extends StatefulWidget {
  const ShopFlashSaleHeaderWidget({super.key});

  @override
  State<ShopFlashSaleHeaderWidget> createState() => _ShopFlashSaleHeaderWidgetState();
}

class _ShopFlashSaleHeaderWidgetState extends State<ShopFlashSaleHeaderWidget> {
  @override
  Widget build(BuildContext context) {
    final double viewportWidth = MediaQuery.sizeOf(context).width;
    final double cardWidth = math.max(100, viewportWidth * 0.35);
    final double textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final double cardHeight = cardWidth + Dimensions.paddingSizeDefault + 130 * textScale;

    return GetBuilder<FlashSaleController>(builder: (flashSaleController) {
      if (flashSaleController.flashSaleModel == null) {
        return FlashSaleHeaderBackground(child: _ShopFlashSaleShimmer(cardWidth: cardWidth, cardHeight: cardHeight));
      }

      final List<ActiveProducts>? activeProducts = flashSaleController.flashSaleModel!.activeProducts;
      final Duration? duration = flashSaleController.duration;

      if (activeProducts == null || activeProducts.isEmpty || duration == null || duration.inSeconds <= 1) {
        return const SizedBox.shrink();
      }

      final List<ActiveProducts> saleProducts = activeProducts.where((ap) => ap.item != null).toList();

      if (saleProducts.isEmpty) {
        return const SizedBox.shrink();
      }

      final int flashSaleId = activeProducts[0].flashSaleId!;

      return FlashSaleHeaderBackground(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: Dimensions.paddingSizeDefault),
            GetBuilder<FlashSaleController>(id: 'flash_sale_timer', builder: (timerController) => FlashSaleHeaderBanner(
              duration: timerController.duration,
              onTap: () => Get.toNamed(RouteHelper.getFlashSaleDetailsScreen(flashSaleId)),
            )),
            const SizedBox(height: Dimensions.paddingSizeDefault),

            SizedBox(
              height: cardHeight,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
                itemCount: saleProducts.length,
                separatorBuilder: (context, index) => const SizedBox(width: Dimensions.paddingSizeSmall),
                itemBuilder: (context, index) => FoodItemCard(
                  data: saleProducts[index].item!, width: cardWidth, index: index,
                  availableStock: saleProducts[index].remainingStock,
                ),
              ),
            ),
          ],
        ),
      );
    });
  }
}

class _ShopFlashSaleShimmer extends StatelessWidget {
  final double cardWidth;
  final double cardHeight;
  const _ShopFlashSaleShimmer({required this.cardWidth, required this.cardHeight});

  @override
  Widget build(BuildContext context) {
    final Color shimmerColor = Theme.of(context).disabledColor.withAlpha(60);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
          child: Shimmer(
            duration: const Duration(seconds: 2),
            child: SizedBox(
              height: 50,
              child: Row(
                children: [
                  Container(
                    height: 42, width: 42,
                    decoration: BoxDecoration(color: shimmerColor, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          height: 12, width: 100,
                          decoration: BoxDecoration(color: shimmerColor, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          height: 10, width: 160,
                          decoration: BoxDecoration(color: shimmerColor, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: Dimensions.paddingSizeSmall),
                  Row(children: List.generate(4, (i) => Padding(
                    padding: const EdgeInsets.only(left: 6),
                    child: Container(
                      height: 40, width: 38,
                      decoration: BoxDecoration(color: shimmerColor, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
                    ),
                  ))),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: Dimensions.paddingSizeSmall),

        SizedBox(
          height: cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
            itemCount: 5,
            separatorBuilder: (context, index) => const SizedBox(width: Dimensions.paddingSizeSmall),
            itemBuilder: (context, index) => _ShimmerCard(width: cardWidth, color: shimmerColor),
          ),
        ),
      ],
    );
  }
}

class _ShimmerCard extends StatelessWidget {
  final double width;
  final Color color;
  const _ShimmerCard({required this.width, required this.color});

  @override
  Widget build(BuildContext context) {
    return Shimmer(
      duration: const Duration(seconds: 2),
      child: SizedBox(
        width: width,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: width,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(22)),
            ),
            const SizedBox(height: Dimensions.paddingSizeDefault),
            Container(
              height: 12, width: width * 0.6,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
            ),
            const SizedBox(height: 8),
            Container(
              height: 12, width: width * 0.85,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
            ),
            const SizedBox(height: 8),
            Container(
              height: 14, width: width * 0.45,
              decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
            ),
          ],
        ),
      ),
    );
  }
}

// SUMMARY
// Flash sale strip on the shop and grocery home. Shows the sale banner with its
// countdown and a horizontal row of the sale's products, each carrying what is left of
// its sale allocation, plus a shimmer while the sale is loading.
