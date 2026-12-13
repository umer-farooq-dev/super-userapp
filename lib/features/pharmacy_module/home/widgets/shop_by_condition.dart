import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shimmer_animation/shimmer_animation.dart';
import 'package:sixam_mart/common/widgets/custom_ink_well.dart';
import 'package:sixam_mart/common/widgets/title_widget.dart';
import 'package:sixam_mart/features/dashboard/widgets/sliver_gap.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/item/domain/models/item_model.dart';
import 'package:sixam_mart/features/pharmacy_module/home/widgets/medicine_card_widget.dart';
import 'package:sixam_mart/features/pharmacy_module/item/controllers/pharmacy_item_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';
import 'package:sliver_tools/sliver_tools.dart';

class ShopByConditionSection extends StatefulWidget {
  final String? title;
  const ShopByConditionSection({super.key, this.title});

  @override
  State<ShopByConditionSection> createState() => _ShopByConditionSectionState();
}

class _ShopByConditionSectionState extends State<ShopByConditionSection> {
  @override
  void initState() {
    super.initState();
    final PharmacyItemController itemController = Get.find<PharmacyItemController>();
    if (itemController.commonConditions == null || itemController.commonConditions!.isEmpty) {
      itemController.getCommonConditions(false);
    } else if (itemController.conditionWiseProduct == null) {
      itemController.getConditionsWiseItem(
        itemController.commonConditions![itemController.selectedCommonCondition].id!, false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<PharmacyItemController>(
      builder: (itemController) {
        if (itemController.commonConditions == null) {
          return MultiSliver(children: [
            sliverPadX(child: TitleWidget(title: (widget.title ?? 'shop_by_condition').tr)),
            const SliverToBoxAdapter(child: _FilterChipShimmer()),
            sliverGepY(value: Dimensions.paddingSizeSmall),
            const SliverToBoxAdapter(child: _ShopByConditionShimmer()),
          ]);
        }

        if (itemController.commonConditions!.isEmpty) {
          return const SliverToBoxAdapter(child: SizedBox());
        }

        return MultiSliver(
          children: [
            sliverPadX(child: TitleWidget(title: (widget.title ?? 'shop_by_condition').tr)),
            SliverToBoxAdapter(child: FoodModuleExploreRestaurantFilterHeaderWidget(itemController: itemController)),
            sliverGepY(value: Dimensions.paddingSizeSmall),
            SliverToBoxAdapter(child: FoodModuleExploreRestaurantsListWidget(itemController: itemController)),
          ],
        );
      },
    );
  }
}

class FoodModuleExploreRestaurantFilterHeaderWidget extends StatelessWidget {
  static const double height = 46;
  final Key? filterKey;
  final PharmacyItemController itemController;

  const FoodModuleExploreRestaurantFilterHeaderWidget({super.key, this.filterKey, required this.itemController});

  @override
  Widget build(BuildContext context) {
    return Container(
      key: filterKey,
      height: height,
      color: Theme.of(context).cardColor,
      child: Center(
        child: Container(
          width: Dimensions.webMaxWidth,
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
          child: FoodModuleExploreRestaurantsFilterWidget(itemController: itemController),
        ),
      ),
    );
  }
}

class FoodModuleExploreRestaurantsFilterWidget extends StatelessWidget {
  final PharmacyItemController itemController;
  const FoodModuleExploreRestaurantsFilterWidget({super.key, required this.itemController});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(itemController.commonConditions!.length, (index) {
          final condition = itemController.commonConditions![index];
          final bool isSelected = itemController.selectedCommonCondition == index;
          return Builder(builder: (chipContext) => InkWell(
            onTap: () {
              itemController.selectCommonCondition(index);
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (!chipContext.mounted) return;
                Scrollable.of(chipContext).position.ensureVisible(
                  chipContext.findRenderObject()!, alignment: 0.5, duration: const Duration(milliseconds: 250), curve: Curves.easeOut,
                );
              });
            },
            child: _ExploreFilterChip(label: condition.name ?? '', isSelected: isSelected),
          ));
        }),
      ),
    );
  }
}

class FoodModuleExploreRestaurantsListWidget extends StatelessWidget {
  final PharmacyItemController itemController;
  const FoodModuleExploreRestaurantsListWidget({super.key, required this.itemController});

  @override
  Widget build(BuildContext context) {
    if (itemController.conditionWiseProduct == null) {
      return const _ShopByConditionShimmer();
    }

    if (itemController.conditionWiseProduct!.isEmpty) {
      return SizedBox(
        height: 120,
        child: Center(child: Text('no_product_available'.tr, style: robotoRegular)),
      );
    }

    final List<Item> products = itemController.conditionWiseProduct!;

    return SizedBox(
      height: _medicineRowHeight(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
        itemCount: products.length,
        separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeDefault),
        itemBuilder: (context, index) {
          final Item item = products[index];
          return CustomInkWell(
            onTap: () => Get.find<ItemController>().navigateToItemPage(item, context),
            child: MedicineCardWidget(item: item, width: _medicineCardWidth),
          );
        },
      ),
    );
  }
}

const double _medicineCardWidth = 170;

// The square photo plus the text lines below it, scaled with the system text size so nothing clips.
double _medicineRowHeight(BuildContext context) {
  return _medicineCardWidth + MediaQuery.textScalerOf(context).scale(MedicineCardWidget.textHeight);
}

class _ExploreFilterChip extends StatelessWidget {
  final String label;
  final bool isSelected;

  const _ExploreFilterChip({required this.label, required this.isSelected});

  @override
  Widget build(BuildContext context) {
    final Color primary = Theme.of(context).primaryColor;
    return Container(
      height: FoodModuleExploreRestaurantFilterHeaderWidget.height,
      margin: const EdgeInsets.only(right: Dimensions.paddingSizeExtraLarge),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(width: 3, color: isSelected ? primary : Colors.transparent)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: (isSelected ? robotoBold : robotoMedium).copyWith(
          fontSize: Dimensions.fontSizeDefault,
          color: isSelected ? primary : const Color(0xFF777777),
        ),
      ),
    );
  }
}

class _ShopByConditionShimmer extends StatelessWidget {
  const _ShopByConditionShimmer();

  @override
  Widget build(BuildContext context) {
    final Color shimmerColor = Theme.of(context).disabledColor.withAlpha(60);

    return SizedBox(
      height: _medicineRowHeight(context),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
        itemCount: 3,
        separatorBuilder: (_, _) => const SizedBox(width: Dimensions.paddingSizeDefault),
        itemBuilder: (_, _) => _MedicineCardShimmer(color: shimmerColor),
      ),
    );
  }
}

class _MedicineCardShimmer extends StatelessWidget {
  final Color color;
  const _MedicineCardShimmer({required this.color});

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      height: height, width: width,
      decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
    );

    return Shimmer(
      duration: const Duration(seconds: 2),
      child: SizedBox(
        width: _medicineCardWidth,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(
            height: _medicineCardWidth, width: _medicineCardWidth,
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          bar(_medicineCardWidth, 12),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          bar(_medicineCardWidth * 0.7, 12),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          bar(_medicineCardWidth * 0.45, 16),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          bar(_medicineCardWidth * 0.65, 10),
        ]),
      ),
    );
  }
}

class _FilterChipShimmer extends StatelessWidget {
  const _FilterChipShimmer();

  @override
  Widget build(BuildContext context) {
    final Color shimmerColor = Theme.of(context).disabledColor.withAlpha(60);
    return Container(
      height: FoodModuleExploreRestaurantFilterHeaderWidget.height,
      color: Theme.of(context).cardColor,
      child: Center(
        child: Container(
          width: Dimensions.webMaxWidth,
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
          child: Shimmer(
            duration: const Duration(seconds: 2),
            child: Row(children: List.generate(4, (index) => Padding(
              padding: const EdgeInsets.only(right: Dimensions.paddingSizeDefault),
              child: Container(
                height: 14, width: 70,
                decoration: BoxDecoration(color: shimmerColor, borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
              ),
            ))),
          ),
        ),
      ),
    );
  }
}

// SUMMARY
// Pharmacy home's "Shop by Condition" section: a row of condition tabs and, below it, a sideways
// list of vertical medicine cards for the selected condition that open the item when tapped, with
// matching loading shimmers.
