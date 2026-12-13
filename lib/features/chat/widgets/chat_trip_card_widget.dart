import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:sixam_mart/features/chat/widgets/chat_card_frame_widget.dart';
import 'package:sixam_mart/features/rental_module/common/enums/trip_status_enum.dart';
import 'package:sixam_mart/features/rental_module/common/models/trip_details_model.dart';
import 'package:sixam_mart/features/rental_module/common/widgets/status_tag.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/styles.dart';

class ChatTripCardWidget extends StatelessWidget {
  final int tripId;
  const ChatTripCardWidget({super.key, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<TaxiOrderController>(
      id: TaxiOrderController.chatTripUpdateId(tripId),
      initState: (_) => Get.find<TaxiOrderController>().loadChatTrip(tripId),
      builder: (taxiOrderController) {
        final TripDetailsModel? trip = taxiOrderController.chatTrip(tripId);
        final String pickup = trip?.pickupLocation?.locationName ?? '';

        return ChatCardFrameWidget(child: Column(children: [

          Container(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            decoration: BoxDecoration(
              color: Theme.of(context).disabledColor.withValues(alpha: 0.2),
              borderRadius: BorderRadius.vertical(
                top: const Radius.circular(Dimensions.radiusDefault),
                bottom: Radius.circular(pickup.isEmpty ? Dimensions.radiusDefault : 0),
              ),
            ),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.start, children: [

              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                  Text.rich(TextSpan(children: [
                    TextSpan(text: '${'trip_id'.tr} ', style: robotoMedium),
                    TextSpan(text: '#$tripId', style: robotoBold),
                  ])),

                  if(trip != null) Text(
                    '${'total'.tr}: ${PriceConverter.convertPrice(trip.tripAmount ?? 0, forTaxi: true)}',
                    style: robotoMedium.copyWith(color: Theme.of(context).primaryColor),
                  ),

                ]),
              ),

              if(trip != null) Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [

                  if(trip.tripStatus != null) Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: StatusTag(label: trip.tripStatus!.tr, color: TripStatusEnumColor.of(trip.tripStatus), background: TripStatusEnumColor.backgroundOf(trip.tripStatus)),
                  ),

                  if(trip.createdAt != null) Text(DateConverter.stringToLocalDateOnly(trip.createdAt!), style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeExtraSmall)),

                ]),
              ),

            ]),
          ),

          if(pickup.isNotEmpty) Container(
            width: double.infinity,
            padding: const EdgeInsets.all(Dimensions.paddingSizeSmall),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('pickup_location'.tr, style: robotoRegular.copyWith(color: Theme.of(context).disabledColor, fontSize: Dimensions.fontSizeSmall)),
              const SizedBox(height: Dimensions.paddingSizeExtraSmall),

              Text(pickup, maxLines: 2, overflow: TextOverflow.ellipsis, style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall)),
            ]),
          ),

        ]));
      },
    );
  }
}

// SUMMARY
// The trip card at the top of a chat message that was started for a rental trip, like the order card is for an order.
// It shows the trip id at once and, once the trip loads, its total, status, date and pickup location.
