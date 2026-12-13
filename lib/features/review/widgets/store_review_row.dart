import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:sixam_mart/features/item/controllers/item_controller.dart';
import 'package:sixam_mart/features/review/domain/models/review_model.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class StoreReviewRow extends StatefulWidget {
  final ReviewModel review;
  final String? storeName;
  final bool hasDivider;
  const StoreReviewRow({super.key, required this.review, required this.storeName, required this.hasDivider});

  @override
  State<StoreReviewRow> createState() => _StoreReviewRowState();
}

class _StoreReviewRowState extends State<StoreReviewRow> {
  bool _isExpanded = false;

  String _date(String? raw) {
    final DateTime? date = DateTime.tryParse(raw ?? '')?.toLocal();
    return date == null ? '' : DateFormat('MMMM d, y').format(date);
  }

  bool _isLongerThanOneLine(String text, TextStyle style, double width) {
    final TextPainter painter = TextPainter(text: TextSpan(text: text, style: style), maxLines: 1, textDirection: Directionality.of(context));
    painter.layout(maxWidth: width);
    return painter.didExceedMaxLines;
  }

  Widget _comment(String comment, TextStyle style, bool hasReply) {
    if(hasReply) {
      return Text(comment, style: style);
    }
    return LayoutBuilder(builder: (context, constraints) {
      const double chevronWidth = 28;
      final bool canExpand = _isLongerThanOneLine(comment, style, constraints.maxWidth - chevronWidth);
      return InkWell(
        onTap: canExpand ? () => setState(() => _isExpanded = !_isExpanded) : null,
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Expanded(child: Text(comment, maxLines: _isExpanded ? null : 1, overflow: _isExpanded ? null : TextOverflow.ellipsis, style: style)),
          if(canExpand)
            SizedBox(width: chevronWidth, child: Icon(_isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, color: style.color)),
        ]),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final ReviewModel review = widget.review;
    final Color mutedColor = Theme.of(context).disabledColor;
    final Color linkColor = Colors.blue.shade700;
    final TextStyle commentStyle = robotoRegular.copyWith(color: mutedColor);
    final String name = review.customerName ?? '';
    final bool hasReply = review.reply?.isNotEmpty ?? false;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        CircleAvatar(
          radius: 20, backgroundColor: mutedColor.withValues(alpha: 0.15),
          child: Text(name.isEmpty ? '' : name[0].toUpperCase(), style: robotoMedium),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeLarge)),
          Text(_date(review.createdAt), style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor)),
        ])),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall, vertical: 2),
          decoration: BoxDecoration(color: Colors.amber.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
            const SizedBox(width: 2),
            Text((review.rating ?? 0).toStringAsFixed(1), style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor)),
          ]),
        ),
      ]),

      if(review.comment?.isNotEmpty ?? false) ...[
        const SizedBox(height: Dimensions.paddingSizeSmall),
        _comment(review.comment!, commentStyle, hasReply),
      ],

      // A store review has no item; other modules still link the item it was written for.
      if(review.item != null && (review.itemName?.isNotEmpty ?? false)) ...[
        const SizedBox(height: Dimensions.paddingSizeExtraSmall),
        InkWell(
          onTap: () => Get.find<ItemController>().navigateToItemPage(review.item, context),
          child: Text(review.itemName!, maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: linkColor)),
        ),
      ],

      if(hasReply) ...[
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Center(child: InkWell(
          onTap: () => setState(() => _isExpanded = !_isExpanded),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text('see_reply'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: linkColor)),
            Icon(_isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded, size: 20),
          ]),
        )),
        if(_isExpanded) ...[
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            decoration: BoxDecoration(color: mutedColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                Expanded(child: Text(widget.storeName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoMedium)),
                Text(_date(review.updatedAt), style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor)),
              ]),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),
              Text(review.reply!, style: commentStyle),
            ]),
          ),
        ],
      ],

      if(widget.hasDivider)
        Divider(height: 40, thickness: 1, color: mutedColor.withValues(alpha: 0.2)),
    ]);
  }
}

// SUMMARY
// One review on the store reviews screen on mobile. Shows the customer's initial, name, date, rating and comment, which
// expands when long, the reviewed item when there is one, and the store's reply behind See Reply.
