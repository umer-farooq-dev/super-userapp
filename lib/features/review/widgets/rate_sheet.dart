import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/models/response_model.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/common/widgets/my_text_field.dart';
import 'package:sixam_mart/features/pharmacy_module/common/components/pharmacy_full_screen_bottomsheet.dart';
import 'package:sixam_mart/features/review/controllers/review_controller.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class RateSubject {
  final String image;
  final String name;
  final String subtitle;
  final Future<ResponseModel> Function(int rating, String comment) onSubmit;
  const RateSubject({required this.image, required this.name, required this.subtitle, required this.onSubmit});
}

class RateSheet extends StatefulWidget {
  final String title;
  final String heading;
  final String subheading;
  final List<RateSubject> subjects;
  final bool itemStyle;
  final VoidCallback? onCompleted;
  const RateSheet._({
    required this.title, required this.heading, required this.subheading, required this.subjects,
    this.itemStyle = false, this.onCompleted,
  });

  static Future<void> show(BuildContext context, {
    required String title, required String heading, required String subheading, required String image,
    required String name, required String subtitle, required Future<ResponseModel> Function(int rating, String comment) onSubmit,
  }) {
    return PharmacyFullScreenBottomSheet.show(context, isRounded: true, RateSheet._(
      title: title, heading: heading, subheading: subheading,
      subjects: [RateSubject(image: image, name: name, subtitle: subtitle, onSubmit: onSubmit)],
    ));
  }

  // Closing the sheet any other way leaves onCompleted uncalled, so the caller can tell the customer walked out.
  static Future<void> showItems(BuildContext context, {required List<RateSubject> items, required VoidCallback onCompleted}) {
    return PharmacyFullScreenBottomSheet.show(context, isRounded: true, RateSheet._(
      title: 'rate_your_item'.tr, heading: 'how_was_the_item'.tr,
      subheading: 'submit_your_valuable_feedback_for_the_items'.tr,
      subjects: items, itemStyle: true, onCompleted: onCompleted,
    ));
  }

  @override
  State<RateSheet> createState() => _RateSheetState();
}

class _RateSheetState extends State<RateSheet> {
  static const List<String> _ratingLabels = ['bad', 'average', 'good', 'best', 'excellent'];
  static const Color _starColor = Color(0xFFE5BD4C);

  late final List<TextEditingController> _reviewControllers = List.generate(widget.subjects.length, (_) => TextEditingController());
  late final List<int> _ratings = List.filled(widget.subjects.length, 0);
  late final List<bool> _submitted = List.filled(widget.subjects.length, false);
  int _index = 0;

  RateSubject get _subject => widget.subjects[_index];
  bool get _isLast => _index == widget.subjects.length - 1;

  @override
  void dispose() {
    for(final TextEditingController controller in _reviewControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _next() {
    if(!_isLast) {
      setState(() => _index++);
      return;
    }
    widget.onCompleted?.call();
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    if(_ratings[_index] == 0) {
      showCustomSnackBar('give_a_rating'.tr, getXSnackBar: true);
      return;
    }
    final ResponseModel response = await _subject.onSubmit(_ratings[_index], _reviewControllers[_index].text.trim());
    showCustomSnackBar(response.message, isError: !response.isSuccess, getXSnackBar: true);
    if(response.isSuccess && mounted) {
      _submitted[_index] = true;
      _next();
    }
  }

  Widget _star(int star) {
    final int rating = _ratings[_index];
    final bool isFilled = star <= rating;
    return SizedBox(width: 56, child: Column(mainAxisSize: MainAxisSize.min, children: [
      InkWell(
        customBorder: const CircleBorder(),
        onTap: _submitted[_index] ? null : () => setState(() => _ratings[_index] = star),
        child: Icon(isFilled ? Icons.star_rounded : Icons.star_outline_rounded, size: 44, color: _starColor),
      ),
      if(star == rating)
        Text(
          _ratingLabels[star - 1].tr.replaceAll('!', ''), maxLines: 1, overflow: TextOverflow.ellipsis,
          style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.blue.shade600),
        ),
    ]));
  }

  Widget _centeredHeader(Color mutedColor) {
    return SizedBox(width: double.infinity, child: Column(children: [
      Text(widget.heading, textAlign: TextAlign.center, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
      const SizedBox(height: Dimensions.paddingSizeExtraSmall),
      Text(widget.subheading, textAlign: TextAlign.center, style: robotoRegular.copyWith(color: mutedColor)),
      const SizedBox(height: Dimensions.paddingSizeLarge),
      ClipOval(child: CustomImage(image: _subject.image, height: 80, width: 80)),
      const SizedBox(height: Dimensions.paddingSizeSmall),
      Text(_subject.name, textAlign: TextAlign.center, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge)),
      Text(
        _subject.subtitle, textAlign: TextAlign.center,
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor),
      ),
    ]));
  }

  Widget _itemHeader(Color mutedColor) {
    final int total = widget.subjects.length;
    return Column(children: [
      Row(children: [
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.heading, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
          const SizedBox(height: Dimensions.paddingSizeExtraSmall),
          Text(widget.subheading, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: mutedColor)),
        ])),
        if(total > 1) ...[
          const SizedBox(width: Dimensions.paddingSizeSmall),
          _progressRing(total),
        ],
      ]),
      const SizedBox(height: Dimensions.paddingSizeDefault),

      Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
        _arrow(Icons.arrow_back, _index > 0 ? () => setState(() => _index--) : null, total),
        Expanded(child: Column(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
            child: CustomImage(image: _subject.image, height: 70, width: 70, fit: BoxFit.cover),
          ),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Text(
            _subject.name, textAlign: TextAlign.center, maxLines: 2, overflow: TextOverflow.ellipsis,
            style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeDefault),
          ),
          Text(
            _subject.subtitle, textDirection: TextDirection.ltr,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
          ),
        ])),
        _arrow(Icons.arrow_forward, !_isLast ? () => setState(() => _index++) : null, total),
      ]),
    ]);
  }

  Widget _progressRing(int total) {
    final Color primary = Theme.of(context).primaryColor;
    return SizedBox(width: 48, height: 48, child: Stack(alignment: Alignment.center, children: [
      SizedBox(width: 48, height: 48, child: CircularProgressIndicator(
        value: (_index + 1) / total, strokeWidth: 3, color: primary, backgroundColor: primary.withValues(alpha: 0.15),
      )),
      Container(
        width: 38, height: 38, alignment: Alignment.center,
        decoration: BoxDecoration(shape: BoxShape.circle, color: primary),
        child: Text('${_index + 1}/$total', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Colors.white)),
      ),
    ]));
  }

  Widget _arrow(IconData icon, VoidCallback? onTap, int total) {
    if(total == 1) {
      return const SizedBox(width: 40);
    }
    return InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: Container(
        width: 40, height: 40,
        decoration: BoxDecoration(shape: BoxShape.circle, color: Theme.of(context).disabledColor.withValues(alpha: 0.12)),
        child: Icon(icon, size: 20, color: onTap == null ? Theme.of(context).disabledColor.withValues(alpha: 0.4) : null),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Color mutedColor = Theme.of(context).disabledColor;
    return GetBuilder<ReviewController>(builder: (reviewController) {
      return PharmacyFullScreenBottomSheet(
        title: widget.title,
        bottomBar: Row(children: [
          Expanded(child: CustomButton(
            buttonText: 'skip_for_now'.tr,
            color: mutedColor.withValues(alpha: 0.15),
            textColor: Theme.of(context).textTheme.bodyLarge?.color,
            onPressed: _next,
          )),
          const SizedBox(width: Dimensions.paddingSizeDefault),
          Expanded(child: CustomButton(
            buttonText: _submitted[_index] ? 'submitted'.tr : 'submit'.tr,
            isLoading: reviewController.isLoading,
            onPressed: _submitted[_index] ? null : _submit,
          )),
        ]),
        children: [
          widget.itemStyle ? _itemHeader(mutedColor) : _centeredHeader(mutedColor),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(color: mutedColor.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(Dimensions.radiusLarge)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              SizedBox(width: double.infinity, child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [for(int star = 1; star <= 5; star++) _star(star)]),
              )),
              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text('review'.tr, style: robotoRegular),
              const SizedBox(height: Dimensions.paddingSizeSmall),
              MyTextField(
                key: ValueKey<int>(_index),
                controller: _reviewControllers[_index], maxLines: 3, capitalization: TextCapitalization.sentences,
                isEnabled: !_submitted[_index],
                hintText: 'enter_a_description'.tr, fillColor: Theme.of(context).cardColor,
              ),
            ]),
          ),
        ],
      );
    });
  }
}

// SUMMARY
// Full-screen rating sheet for a store, a deliveryman or the items of an order. Holds the subject's photo and name, five
// stars with a label and a review field, and sends the rating on Submit; with several items it steps through them with a
// progress ring and arrows, moving on after Submit or Skip For Now and closing after the last.
