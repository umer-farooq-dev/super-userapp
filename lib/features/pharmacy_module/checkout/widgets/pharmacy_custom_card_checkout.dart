import '../pharmacy_checkout.dart';

class PharmacyCustomCardCheckout extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  const PharmacyCustomCardCheckout({super.key, required this.child, this.padding});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
      ),
      padding: padding ?? const EdgeInsets.all(Dimensions.paddingSizeExtraSmall),
      margin: const EdgeInsets.symmetric(horizontal: Dimensions.paddingSizeDefault),
      child: child,
    );
  }
}
