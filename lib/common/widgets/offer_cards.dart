import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/common/widgets/coupon_clipper.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/coupon/domain/models/coupon_model.dart';
import 'package:sixam_mart/features/pro/controllers/pro_controller.dart';
import 'package:sixam_mart/features/pro/domain/models/pro_active_offer_model.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

class OfferCardsRow extends StatelessWidget {
  final List<Widget> cards;

  const OfferCardsRow({super.key, required this.cards});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: Dimensions.paddingSizeLarge, bottom: Dimensions.paddingSizeSmall),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: List.generate(cards.length, (int index) {
              return Padding(
                padding: EdgeInsets.only(right: index < cards.length - 1 ? Dimensions.paddingSizeDefault : 0),
                child: cards[index],
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _AnnouncementPalette {
  const _AnnouncementPalette._();

  static bool _isDark(BuildContext context) => Theme.of(context).brightness == Brightness.dark;

  static Color card(BuildContext context, Color light, {Color? tint}) => _isDark(context)
      ? Color.alphaBlend((tint ?? light).withValues(alpha: 0.20), Theme.of(context).cardColor) : light;

  static Color title(BuildContext context) => _isDark(context)
      ? (Theme.of(context).textTheme.bodyLarge?.color ?? Colors.white) : const Color(0xFF1F2A44);

  static Color body(BuildContext context) => _isDark(context)
      ? Theme.of(context).hintColor : const Color(0xFF777777);
}

class OfferCardData {
  final String title;
  final String? subTitle;
  final String message;
  final String imageUrl;
  final Color color;
  final Color? tint;
  final bool isCoupon;
  final CouponModel? coupon;

  const OfferCardData({
    required this.title,
    required this.message,
    required this.imageUrl,
    required this.color,
    this.tint,
    this.isCoupon = false,
    this.subTitle,
    this.coupon,
  });

  factory OfferCardData.discount({required double discount, required String? discountType, double? minPurchase, double? maxDiscount}) {
    final List<String> conditions = <String>[
      if ((minPurchase ?? 0) > 0) '${'min_purchase'.tr} ${PriceConverter.convertPrice(minPurchase)}',
      if ((maxDiscount ?? 0) > 0) '${'and_max_discount_is'.tr} ${PriceConverter.convertPrice(maxDiscount)}',
    ];
    return OfferCardData(
      title: discountType == 'percent' ? '${discount.toStringAsFixed(discount % 1 == 0 ? 0 : 1)}% OFF' : '${PriceConverter.convertPrice(discount)} OFF',
      message: conditions.isEmpty ? 'valid_for_all_items'.tr : conditions.join(' '),
      imageUrl: Images.discountOfferIcon, color: const Color(0xFFFFF9EA), tint: const Color(0xFF039D55),
    );
  }
}

class OfferCard extends StatelessWidget {
  final OfferCardData data;

  const OfferCard({super.key, required this.data});

  @override
  Widget build(BuildContext context) {
    final cardContent = Container(
      width: 200,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall,),
      decoration: BoxDecoration(color: _AnnouncementPalette.card(context, data.color, tint: data.tint), borderRadius: data.isCoupon ? null : BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Image.asset(data.imageUrl, height: 14, width: 14),
              const SizedBox(width: 4),
              Text(data.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: _AnnouncementPalette.title(context)),
              ),
            ]),
          ),
        ]),
        data.subTitle == null ? const SizedBox.shrink() : Padding(
          padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
          child: Text(data.subTitle ?? '', maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault, color: _AnnouncementPalette.title(context)),
          ),
        ),
        data.subTitle == null ? const SizedBox.shrink() : const SizedBox(height: 4),
        Text(
          data.message,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: _AnnouncementPalette.body(context)),
        ),
      ]),
    );

    final Widget card = data.isCoupon
      ? ClipPath(
          clipper: CouponClipper(borderRadius: 16, notchRadius: 12),
          child: cardContent,
        )
      : cardContent;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showOfferSheet(context, OfferDetailSheet(
        title: data.title,
        subTitle: data.subTitle,
        message: data.message,
        accentColor: data.color,
        imageAsset: data.imageUrl,
        coupon: data.coupon,
      )),
      child: card,
    );
  }
}

class ProOfferCard extends StatelessWidget {
  final String discountText;
  final String subtitle;

  const ProOfferCard({super.key, required this.discountText, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    const Color proBlue = Color(0xFF3B5BDB);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => _showOfferSheet(context, OfferDetailSheet(
        title: discountText,
        message: subtitle,
        accentColor: const Color(0xFFE9F0FF),
        isPro: true,
      )),
      child: Container(
      width: 200,
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeSmall),
      decoration: BoxDecoration(color: _AnnouncementPalette.card(context, const Color(0xFFE9F0FF)), borderRadius: BorderRadius.circular(12)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
        Row(children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 3),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(Dimensions.radiusExtraLarge)),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.star_rounded, size: 16, color: proBlue),
              const SizedBox(width: 3),
              Text('pro'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: proBlue)),
            ]),
          ),
          const SizedBox(width: Dimensions.paddingSizeSmall),
          Flexible(
            child: Text(discountText, maxLines: 1, overflow: TextOverflow.ellipsis,
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, color: _AnnouncementPalette.title(context)),
            ),
          ),
        ]),
        const SizedBox(height: Dimensions.paddingSizeSmall),
        Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis,
          style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: _AnnouncementPalette.body(context)),
        ),
      ]),
      ),
    );
  }
}

void _showOfferSheet(BuildContext context, Widget sheet) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => sheet,
  );
}

class OfferDetailSheet extends StatelessWidget {
  final String title;
  final String? subTitle;
  final String message;
  final Color accentColor;
  final String? imageAsset;
  final CouponModel? coupon;
  final bool isPro;

  const OfferDetailSheet({
    super.key, required this.title, required this.message, required this.accentColor,
    this.subTitle, this.imageAsset, this.coupon, this.isPro = false,
  });

  @override
  Widget build(BuildContext context) {
    final Color hint = Theme.of(context).hintColor;
    final Color textColor = Theme.of(context).textTheme.bodyLarge!.color!;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(Dimensions.radiusExtraLarge)),
      ),
      child: SafeArea(
        top: false,
        child: Stack(children: [
        ConstrainedBox(
          constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(Dimensions.paddingSizeLarge, Dimensions.paddingSizeSmall, Dimensions.paddingSizeLarge, Dimensions.paddingSizeLarge),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [

              Center(child: Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(bottom: Dimensions.paddingSizeDefault),
                decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.4), borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
              )),

              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Container(
                  height: 48, width: 48, alignment: Alignment.center,
                  decoration: BoxDecoration(color: accentColor, borderRadius: BorderRadius.circular(Dimensions.radiusDefault)),
                  child: isPro
                      ? const Icon(Icons.star_rounded, color: Color(0xFF3B5BDB), size: 26)
                      : (imageAsset != null
                          ? Image.asset(imageAsset!, height: 24, width: 24)
                          : Icon(Icons.local_offer_outlined, color: Theme.of(context).primaryColor, size: 24)),
                ),
                const SizedBox(width: Dimensions.paddingSizeDefault),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge, color: textColor)),
                  if (subTitle != null && subTitle!.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(subTitle!, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: hint)),
                  ],
                ])),
                const SizedBox(width: Dimensions.paddingSizeExtremeLarge),
              ]),

              const SizedBox(height: Dimensions.paddingSizeDefault),
              Text(message, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault, color: hint, height: 1.4)),

              if (coupon != null) ...[
                const SizedBox(height: Dimensions.paddingSizeLarge),
                Text('coupon_code'.tr, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: hint)),
                const SizedBox(height: Dimensions.paddingSizeSmall),
                _CouponCodeBox(code: coupon!.code ?? '', accent: Theme.of(context).primaryColor),
                const SizedBox(height: Dimensions.paddingSizeDefault),
                if ((coupon!.minPurchase ?? 0) > 0) _detailRow(context, 'min_order'.tr, PriceConverter.convertPrice(coupon!.minPurchase)),
                if ((coupon!.maxDiscount ?? 0) > 0) _detailRow(context, 'max_discount'.tr, PriceConverter.convertPrice(coupon!.maxDiscount)),
                if ((coupon!.expireDate ?? '').isNotEmpty) _detailRow(context, 'valid_till'.tr, coupon!.expireDate!.split(' ').first),
              ],
            ]),
          ),
        ),

        Positioned(
          top: Dimensions.paddingSizeDefault,
          right: Dimensions.paddingSizeDefault,
          child: InkWell(
            onTap: () => Get.back(),
            borderRadius: BorderRadius.circular(50),
            child: Container(
              padding: const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
              decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(Icons.close, size: 18, color: hint),
            ),
          ),
        ),
      ]),
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeExtraSmall),
      child: Row(children: [
        Text(label, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).hintColor)),
        const Spacer(),
        Text(value, style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge!.color)),
      ]),
    );
  }
}

class _CouponCodeBox extends StatelessWidget {
  final String code;
  final Color accent;

  const _CouponCodeBox({required this.code, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault, vertical: Dimensions.paddingSizeDefault),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(Dimensions.radiusDefault),
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      child: Row(children: [
        Expanded(
          child: Text(code, maxLines: 1, overflow: TextOverflow.ellipsis,
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge, letterSpacing: 1.5, color: Theme.of(context).textTheme.bodyLarge!.color),
          ),
        ),
        const SizedBox(width: Dimensions.paddingSizeSmall),
        InkWell(
          onTap: () {
            if (code.isEmpty) return;
            Clipboard.setData(ClipboardData(text: code));
            showCustomSnackBar('coupon_code_copied'.tr, isError: false);
          },
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeSmall, vertical: 4),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.copy_rounded, size: 16, color: accent),
              const SizedBox(width: 4),
              Text('copy'.tr.toUpperCase(), style: robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: accent)),
            ]),
          ),
        ),
      ]),
    );
  }
}

Widget? buildProOfferCard(ProController proController) {
  if (!Get.find<SplashController>().proMemberStatus || !Get.find<ProfileController>().proStatus) {
    return null;
  }
  final ProActiveBenefit? benefit = proController.activeOfferModel?.benefit;
  if (benefit == null || !proController.isBenefitAllowedForCurrentModule(benefit.type)) {
    return null;
  }

  final bool hasMin = benefit.minOrderStatus == true && (benefit.minOrderAmount ?? 0) > 0;
  final String savingSubtitle = hasMin
      ? '${'min_purchase'.tr} ${PriceConverter.convertPrice(benefit.minOrderAmount)} ${'and_special_saving_for_mart_pro_members'.tr}'
      : 'special_saving_for_mart_pro_members'.tr;

  String? headline;
  String subtitle = savingSubtitle;

  switch (benefit.type!) {
    case ProBenefitType.discount:
      final double pct = benefit.percentage ?? 0;
      if (pct > 0) headline = '${pct.toStringAsFixed(pct % 1 == 0 ? 0 : 1)}% OFF';
      break;

    case ProBenefitType.deliveryFee:
      if (benefit.offerType == ProOfferType.fullFree) {
        headline = 'free_delivery'.tr;
      } else if ((benefit.chargeDiscountPercentage ?? 0) > 0) {
        headline = '${(benefit.chargeDiscountPercentage ?? 0).toStringAsFixed(0)}% OFF';
      }
      break;

    case ProBenefitType.coupon:
      headline = 'pro_coupon'.tr;
      subtitle = 'you_have_a_coupon_as_a_pro_member'.tr;
      break;
  }

  if (headline == null) return null;
  return ProOfferCard(discountText: headline, subtitle: subtitle);
}

// SUMMARY
// Offer cards shown in a horizontal row on store and provider pages: discount, coupon, announcement and Pro
// benefit cards, each opening a detail sheet, plus the row layout and the builder for the Pro benefit card.
