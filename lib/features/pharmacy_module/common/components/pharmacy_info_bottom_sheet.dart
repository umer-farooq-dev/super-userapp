import 'package:flutter/material.dart';
import 'package:sixam_mart/features/pharmacy_module/common/components/pharmacy_titled_bottom_sheet.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class PharmacyInfoPoint {
  final Widget leading;
  final String title;
  final String description;
  const PharmacyInfoPoint({required this.leading, required this.title, required this.description});
}

class PharmacyInfoBottomSheet extends StatelessWidget {
  final String title;
  final List<PharmacyInfoPoint> points;
  const PharmacyInfoBottomSheet({super.key, required this.title, required this.points});

  @override
  Widget build(BuildContext context) {
    return PharmacyTitledBottomSheet(
      title: title,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ...points.map((PharmacyInfoPoint point) => _InfoPointTile(point: point)),
      ]),
    );
  }
}

class _InfoPointTile extends StatelessWidget {
  final PharmacyInfoPoint point;
  const _InfoPointTile({required this.point});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: Dimensions.paddingSizeLarge),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 32, width: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: point.leading,
        ),
        const SizedBox(width: Dimensions.paddingSizeDefault),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(point.title, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault)),
          const SizedBox(height: 2),
          Text(point.description, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor)),
        ])),
      ]),
    );
  }
}

// SUMMARY
// Bottom sheet that explains something in a few points, inside the shared titled sheet frame: each
// point has a small circled icon or number, a title and a short description.
