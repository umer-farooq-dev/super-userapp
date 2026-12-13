part of '../screen/prescription_order_list_screen.dart';

class _PharmacyResponseCard extends StatelessWidget {
  final PrescriptionRequestModel request;
  final PharmacyResponseModel response;
  const _PharmacyResponseCard({required this.request, required this.response});

  @override
  Widget build(BuildContext context) {
    final TextStyle mutedStyle = robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).disabledColor);
    final TextStyle countStyle = robotoBold.copyWith(fontSize: Dimensions.fontSizeSmall, color: Theme.of(context).textTheme.bodyLarge?.color);
    return CustomInkWell(
      onTap: response.id == null ? null : () => RequestDetailsScreen.show(context, request, response.id!),
      radius: Dimensions.radiusMedium,
      child: Container(
        width: 280,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).disabledColor.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(Dimensions.radiusMedium),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.start, children: [
          PharmacyInfoRow(response: response, trailing: Container(
            height: 32, width: 32,
            decoration: BoxDecoration(color: Theme.of(context).cardColor, shape: BoxShape.circle),
            child: Icon(Icons.arrow_forward, size: 16, color: Theme.of(context).textTheme.bodyLarge?.color),
          )),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
            child: Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
          ),
          Text.rich(TextSpan(style: mutedStyle, children: [
            TextSpan(text: '${'available_items'.tr}: '),
            TextSpan(text: '${response.availableCount}', style: countStyle),
            TextSpan(text: ',  ${'unavailable_items'.tr}: '),
            TextSpan(text: '${response.unavailableCount}', style: countStyle),
          ]), maxLines: 1, overflow: TextOverflow.ellipsis),
        ]),
      ),
    );
  }
}
