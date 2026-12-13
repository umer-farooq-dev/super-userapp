import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RatingSummaryCard extends StatelessWidget {
  final double averageRating;
  final int ratingCount;
  final List<int>? ratings;
  const RatingSummaryCard({super.key, required this.averageRating, required this.ratingCount, required this.ratings});

  static const List<String> _labels = ['excellent_rating', 'good_rating', 'average_rating', 'below_rating', 'poor'];

  @override
  Widget build(BuildContext context) {
    final Color mutedColor = Theme.of(context).disabledColor;
    final int total = (ratings ?? const <int>[]).fold<int>(0, (int sum, int count) => sum + count);
    return Container(
      padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(color: mutedColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
      child: IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Container(
          width: 110,
          padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
          decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Row(mainAxisAlignment: MainAxisAlignment.center, children: [
              const Icon(Icons.star_rounded, size: 26, color: Colors.amber),
              const SizedBox(width: Dimensions.paddingSizeExtraSmall),
              Text(averageRating.toStringAsFixed(1), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
            ]),
            Text(
              '$ratingCount ${'reviews'.tr}', textAlign: TextAlign.center,
              style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor),
            ),
          ]),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Expanded(child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: List.generate(_labels.length, (int index) {
          final int count = index < (ratings?.length ?? 0) ? ratings![index] : 0;
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 3),
            child: Row(children: [
              SizedBox(width: 58, child: Text(
                _labels[index].tr, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor),
              )),
              Expanded(child: LinearProgressIndicator(
                value: total == 0 ? 0 : count / total, minHeight: 4,
                backgroundColor: mutedColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
                valueColor: AlwaysStoppedAnimation<Color>(Theme.of(context).primaryColor),
              )),
              SizedBox(width: 30, child: Text('$count', textAlign: TextAlign.end, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall))),
            ]),
          );
        }))),
      ])),
    );
  }
}

// SUMMARY
// Rating summary on the store reviews screen. Shows the average rating and review count, and a bar with the count for each rating level.
