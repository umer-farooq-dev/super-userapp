import 'package:flutter/material.dart';
import 'package:sixam_mart/common/widgets/custom_image.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/domain/models/prescription_request_model.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class PharmacyInfoRow extends StatelessWidget {
  final PharmacyResponseModel response;
  final Widget? trailing;
  const PharmacyInfoRow({super.key, required this.response, this.trailing});

  @override
  Widget build(BuildContext context) {
    final TextStyle mutedStyle = robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor);
    return Row( crossAxisAlignment: CrossAxisAlignment.start, children: [
      ClipOval(child: CustomImage(image: response.logoFullUrl ?? '', height: 44, width: 44)),
      const SizedBox(width: Dimensions.paddingSizeSmall),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(response.storeName ?? '', maxLines: 1, overflow: TextOverflow.ellipsis, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeDefault)),
        const SizedBox(height: 2),
        Row(children: [
          const Icon(Icons.star_rounded, size: 18, color: Colors.amber),
          const SizedBox(width: 2),
          Text(response.rating?.toStringAsFixed(1) ?? '0.0', style: mutedStyle),
          if(response.deliveryTime?.isNotEmpty ?? false) ...[
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeExtraSmall),
              child: Icon(Icons.circle, size: 4, color: Theme.of(context).disabledColor),
            ),
            Icon(Icons.access_time_filled_rounded, size: 16, color: Theme.of(context).disabledColor),
            const SizedBox(width: 2),
            Flexible(child: Text(response.deliveryTime!, maxLines: 1, overflow: TextOverflow.ellipsis, style: mutedStyle)),
          ],
        ]),
      ])),
      ?trailing,
    ]);
  }
}

// SUMMARY
// One responding pharmacy at a glance: its round logo, name, star rating and delivery time,
// with an optional trailing widget such as an arrow.
