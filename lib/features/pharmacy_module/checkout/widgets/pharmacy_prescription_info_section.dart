import '../pharmacy_checkout.dart';

class PharmacyPrescriptionInfoSection extends StatelessWidget {
  final PrescriptionRequestModel request;
  final PharmacyResponseModel response;
  final CheckoutController checkoutController;
  const PharmacyPrescriptionInfoSection({super.key, required this.request, required this.response, required this.checkoutController});

  @override
  Widget build(BuildContext context) {
    final TextStyle captionStyle = robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall);
    final bool isTakeAway = checkoutController.orderType == 'take_away';
    final String orderType = isTakeAway ? 'take_away'.tr : 'home_delivery'.tr;
    final String? deliveryType = isTakeAway ? null : request.deliveryType ?? 'standard';
    // The very fields Place Order sends as contact_person_name and contact_person_number, so what shows is what is sent.
    final String number = checkoutController.contactPersonNumberController.text;
    final String contactNumber = number.isEmpty ? '' : '${checkoutController.countryDialCode ?? ''} $number';

    return Column(children: [
      PharmacyCustomCardCheckout(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text((isTakeAway ? 'contact_information' : 'delivery_info').tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge)),
          const SizedBox(height: Dimensions.paddingSizeSmall),
          if(request.createdAt != null)
            Text('${'created'.tr}: ${DateConverter.isoStringToDayMonthYearTime(request.createdAt!)}', style: captionStyle),
          Text(
            '${'order_type_is'.tr} $orderType${deliveryType != null ? ' (${deliveryType.tr.capitalizeFirst})' : ''}',
            style: captionStyle,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeDefault),
            child: Divider(height: 1, color: Theme.of(context).disabledColor.withValues(alpha: 0.2)),
          ),
          _RouteStop(
            icon: Icons.location_on_outlined, showConnector: true,
            // The offer's store object carries no address, so it comes from the store checkout loads.
            title: response.storeName ?? '', subtitle: checkoutController.store?.address ?? response.storeAddress ?? '',
          ),
          _RouteStop(
            icon: isTakeAway ? Icons.person_outline : Icons.near_me_outlined,
            title: checkoutController.contactPersonNameController.text,
            titleSuffix: isTakeAway || contactNumber.isEmpty ? null : '($contactNumber)',
            // Take away has no delivery address, so the number takes the line the address would.
            subtitle: isTakeAway ? contactNumber : checkoutController.address?.address ?? '',
          ),
        ]),
      ),
      const SizedBox(height: Dimensions.paddingSizeLarge),

      PharmacyCustomCardCheckout(
        padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
        child: UploadedPrescriptionSection(onView: () => PharmacyFullScreenBottomSheet.show(
          context, UploadedPrescriptionBottomSheet.urls(urls: request.attachmentFullUrls),
        )),
      ),
      const SizedBox(height: Dimensions.paddingSizeLarge),
    ]);
  }
}

class _RouteStop extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? titleSuffix;
  final String subtitle;
  final bool showConnector;
  const _RouteStop({required this.icon, required this.title, this.titleSuffix, required this.subtitle, this.showConnector = false});

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Column(children: [
        Container(
          height: 28, width: 28,
          decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.1), shape: BoxShape.circle),
          child: Icon(icon, size: 16, color: Theme.of(context).disabledColor),
        ),
        if(showConnector)
          Expanded(child: Container(width: 1, margin: const EdgeInsets.symmetric(vertical: 2), color: Theme.of(context).disabledColor.withValues(alpha: 0.3))),
      ]),
      const SizedBox(width: Dimensions.paddingSizeDefault),
      Expanded(child: Padding(
        padding: EdgeInsets.only(bottom: showConnector ? Dimensions.paddingSizeDefault : 0),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text.rich(TextSpan(children: [
            TextSpan(text: title, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
            if(titleSuffix != null) TextSpan(text: '  $titleSuffix', style: robotoRegular),
          ])),
          if(subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(subtitle, style: robotoRegular.copyWith(color: Theme.of(context).disabledColor)),
          ],
        ]),
      )),
    ]));
  }
}

// SUMMARY
// Top of the checkout for a prescription response: when the request was created, how it is
// delivered, the route from the pharmacy to the customer (for take away, titled Contact Information, with
// just the customer's name and number), and the uploaded prescription with a link to view it. The name, number
// and address shown are the ones Place Order sends. Nothing here is editable; it was all chosen when the request was made.
