import 'dart:convert';
import 'dart:io';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:sixam_mart/common/widgets/item_new_bottom_sheet.dart';
import 'package:sixam_mart/common/models/module_model.dart';
import 'package:sixam_mart/common/widgets/demo_reset_dialog_widget.dart';
import 'package:sixam_mart/common/widgets/taxi_make_payment_bottomsheet.dart';
import 'package:sixam_mart/features/chat/controllers/chat_controller.dart';
import 'package:sixam_mart/features/chat/enums/user_type_enum.dart';
import 'package:sixam_mart/features/dashboard/screens/dashboard_screen.dart';
import 'package:sixam_mart/features/happy_hour/controllers/happy_hour_controller.dart';
import 'package:sixam_mart/features/happy_hour/screens/happy_hour_screen.dart';
import 'package:sixam_mart/features/notification/controllers/notification_controller.dart';
import 'package:sixam_mart/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart/features/notification/widgets/notification_popup_dialog_widget.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/screen/prescription_order_list_screen.dart';
import 'package:sixam_mart/features/profile/controllers/profile_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/controllers/taxi_order_controller.dart';
import 'package:sixam_mart/features/rental_module/rental_order/screens/taxi_order_details_screen.dart';
import 'package:sixam_mart/features/ride_share_module/ride_home/widgets/driver_request_dialog.dart';
import 'package:sixam_mart/features/ride_share_module/ride_location/domain/models/shared_passenger_model.dart';
import 'package:sixam_mart/features/ride_share_module/ride_location/widgets/shared_passenger_sheet.dart';
import 'package:sixam_mart/features/ride_share_module/ride_order/controllers/ride_controller.dart';
import 'package:sixam_mart/features/ride_share_module/ride_order/screens/ride_order_complete_screen.dart';
import 'package:sixam_mart/features/ride_share_module/safety_alert/controllers/safety_alert_controller.dart';
import 'package:sixam_mart/features/service_module/booking_details/controllers/booking_controller.dart';
import 'package:sixam_mart/features/service_module/custom_service_request/controllers/custom_service_request_controller.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/features/store/domain/models/store_model.dart';
import 'package:sixam_mart/features/store/screens/store_screen.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/pusher_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';

import '../features/ride_share_module/ride_location/screens/map_screen.dart';

const List<String> _sharedRideActions = [
  'customer_ride_shared_with_another_customer',
  'customer_ride_joined_a_shared_ride',
  'customer_shared_ride_became_private',
  'customer_shared_ride_partner_cancelled',
  'customer_shared_ride_partner_left_before_sharing',
  'customer_shared_ride_partner_picked_up',
  'customer_shared_ride_partner_dropped_off',
];

Future<void> _onSharedRideAction(String action, String rideId) async {
  final RideController rideController = Get.find<RideController>();
  // A cancelling partner is unlinked on the server, so they are gone from the ride once it is re-read.
  final SharedPassenger? previousPartner = rideController.coPassenger;
  await rideController.refreshSharedRide(rideId);
  final SharedPassenger? partner = rideController.coPassenger;
  if(action == 'customer_ride_shared_with_another_customer' && partner != null) {
    SharedPassengerSheet.showJoined(partner.name, partner.image);
  } else if(action == 'customer_shared_ride_partner_cancelled' && previousPartner != null) {
    SharedPassengerSheet.showCancelled(previousPartner.name, previousPartner.image);
  } else if(action == 'customer_shared_ride_partner_left_before_sharing' && previousPartner != null) {
    SharedPassengerSheet.showLeftBeforeSharing(previousPartner.name, previousPartner.image);
  }
}

class NotificationHelper {

  static Future<void> initialize(FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin) async {
    var androidInitialize = const AndroidInitializationSettings('notification_icon');
    var iOSInitialize = const DarwinInitializationSettings();
    var initializationsSettings = InitializationSettings(android: androidInitialize, iOS: iOSInitialize);
    final AndroidFlutterLocalNotificationsPlugin? androidPlugin = flutterLocalNotificationsPlugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    androidPlugin?.requestNotificationsPermission();
    // The manifest's default FCM channel; a push drawn by Android while the app is killed needs it to exist.
    await androidPlugin?.createNotificationChannel(const AndroidNotificationChannel(
      '6ammart', AppConstants.appName, importance: Importance.max,
      sound: RawResourceAndroidNotificationSound('notification'),
    ));
    flutterLocalNotificationsPlugin.initialize(settings: initializationsSettings, onDidReceiveNotificationResponse: (NotificationResponse load) async {
      try{
        if(load.payload!.isNotEmpty) {

          NotificationBodyModel payload = NotificationBodyModel.fromJson(jsonDecode(load.payload!));

          if (payload.notificationType == NotificationType.ride_request) {
            await rideNotificationRouteCheck(payload.toJson());
            return;
          }

          final Map<NotificationType, Function> notificationActions = {
            NotificationType.order: () {
              if(AuthHelper.isGuestLoggedIn()) {
                Get.to(()=> const DashboardScreen(pageIndex: 3, fromSplash: false));
              } else {
                Get.toNamed(RouteHelper.getOrderDetailsRoute(int.parse(payload.orderId.toString()), fromNotification: true));
              }
            },
            NotificationType.block: () => Get.toNamed(RouteHelper.getSignInRoute(RouteHelper.notification)),
            NotificationType.unblock: () => Get.toNamed(RouteHelper.getSignInRoute(RouteHelper.notification)),
            NotificationType.message: () => Get.toNamed(RouteHelper.getChatRoute(notificationBody: payload, conversationID: payload.conversationId, fromNotification: true)),
            NotificationType.otp: () => null,
            NotificationType.add_fund: () => Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true)),
            NotificationType.referral_earn: () => Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true)),
            NotificationType.cashback: () => Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true)),
            NotificationType.loyalty_point: () => Get.toNamed(RouteHelper.getLoyaltyRoute(fromNotification: true)),
            NotificationType.general: () => Get.toNamed(RouteHelper.getNotificationRoute(fromNotification: true)),
            NotificationType.trip: () => Get.to(()=> TaxiOrderDetailsScreen(tripId: int.parse(payload.orderId.toString()))),
            NotificationType.booking_status: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(payload.orderId, fromNotification: true)),
            NotificationType.booking_reschedule: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(payload.orderId, fromNotification: true)),
            NotificationType.booking_location: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(payload.orderId, fromNotification: true)),
            NotificationType.booking_edit: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(payload.orderId, fromNotification: true)),
            NotificationType.serviceman_assigned: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(payload.orderId, fromNotification: true)),
            NotificationType.custom_service_bid: () => customServiceBidRouteCheck(payload.orderId, payload.moduleId),
            NotificationType.custom_service_request_posted: () => customServiceBidRouteCheck(payload.orderId, payload.moduleId),
            NotificationType.custom_service_bid_withdrawn: () => customServiceBidRouteCheck(payload.orderId, payload.moduleId),
            NotificationType.bogo_offer: () => routeToBogoOffer(payload.bogoOfferId, payload.moduleId),
            NotificationType.happy_hour: () => routeToHappyHour(payload.moduleId),
            NotificationType.prescription_offer: () => PrescriptionOrderListScreen.show(requestId: payload.prescriptionRequestId, offerId: payload.prescriptionOfferId),
            NotificationType.pharmacy_restock: () => routeToRestockedItem(payload.itemId, payload.storeId, payload.moduleId),
          };

          notificationActions[payload.notificationType]?.call();
        }
      }catch (e) {
        if (kDebugMode) {
          print('====> Notification tap routing failed: $e');
        }
      }
      return;
    });

    FirebaseMessaging.onMessage.listen(handleForegroundMessage);

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) async {
      if (kDebugMode) {
        debugPrint("onOpenApp: ${message.data}");
      }
      try{
        if(message.data.isNotEmpty) {
          NotificationBodyModel notificationBody = convertNotification(message.data);

          if (notificationBody.notificationType == NotificationType.ride_request) {
            await rideNotificationRouteCheck(message.data);
            return;
          }

          final Map<NotificationType, Function> notificationActions = {
            NotificationType.order: () => Get.toNamed(RouteHelper.getOrderDetailsRoute(int.parse(message.data['order_id']), fromNotification: true)),
            NotificationType.block: () => Get.toNamed(RouteHelper.getSignInRoute(RouteHelper.notification)),
            NotificationType.unblock: () => Get.toNamed(RouteHelper.getSignInRoute(RouteHelper.notification)),
            NotificationType.message: () => Get.toNamed(RouteHelper.getChatRoute(notificationBody: notificationBody, conversationID: notificationBody.conversationId, fromNotification: true)),
            NotificationType.otp: () => null,
            NotificationType.add_fund: () => Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true)),
            NotificationType.referral_earn: () => Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true)),
            NotificationType.cashback: () => Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true)),
            NotificationType.loyalty_point: () => Get.toNamed(RouteHelper.getLoyaltyRoute(fromNotification: true)),
            NotificationType.general: () => Get.toNamed(RouteHelper.getNotificationRoute(fromNotification: true)),
            NotificationType.trip: () => Get.to(()=> TaxiOrderDetailsScreen(tripId: int.parse(message.data['order_id']))),
            NotificationType.booking_status: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(int.tryParse('${message.data['order_id']}'), fromNotification: true)),
            NotificationType.booking_reschedule: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(int.tryParse('${message.data['order_id']}'), fromNotification: true)),
            NotificationType.booking_location: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(int.tryParse('${message.data['order_id']}'), fromNotification: true)),
            NotificationType.booking_edit: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(int.tryParse('${message.data['order_id']}'), fromNotification: true)),
            NotificationType.serviceman_assigned: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(int.tryParse('${message.data['order_id']}'), fromNotification: true)),
            NotificationType.custom_service_bid: () => customServiceBidRouteCheck(
                int.tryParse('${message.data['order_id']}'), int.tryParse('${message.data['module_id']}')),
            NotificationType.custom_service_request_posted: () => customServiceBidRouteCheck(
                int.tryParse('${message.data['order_id']}'), int.tryParse('${message.data['module_id']}')),
            NotificationType.custom_service_bid_withdrawn: () => customServiceBidRouteCheck(
                int.tryParse('${message.data['order_id']}'), int.tryParse('${message.data['module_id']}')),
            NotificationType.bogo_offer: () => routeToBogoOffer(notificationBody.bogoOfferId, notificationBody.moduleId),
            NotificationType.happy_hour: () => routeToHappyHour(notificationBody.moduleId),
            NotificationType.prescription_offer: () => PrescriptionOrderListScreen.show(
                requestId: notificationBody.prescriptionRequestId, offerId: notificationBody.prescriptionOfferId),
            NotificationType.pharmacy_restock: () => routeToRestockedItem(notificationBody.itemId, notificationBody.storeId, notificationBody.moduleId),
          };

          notificationActions[notificationBody.notificationType]?.call();
        }
      }catch (e) {
        if (kDebugMode) {
          print('====> Notification tap routing failed: $e');
        }
      }
    });
  }

  static Future<void> handleForegroundMessage(RemoteMessage message) async {
    final String transport = '${message.data['transport'] ?? (message.messageId != null ? 'firebase' : 'reverb')}';
    // Two identical chat messages are two notifications, so chat is never deduplicated.
    final bool isFirstDelivery = message.data['type'] == 'message' || _isFirstDelivery(message.data['notification_id']);
    if (kDebugMode) {
      debugPrint('====> Notification via $transport'
          ' | type: ${message.data['type']} | action: ${message.data['action']} | order: ${message.data['order_id']} | id: ${message.data['notification_id']}'
          '${isFirstDelivery ? '' : ' | duplicate, dropped'}');
    }
    if(!isFirstDelivery) {
      return;
    }
    final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();

    if (kDebugMode) {
      debugPrint("onMessage: ${message.data['type']}/${message.data}");
    }


      /// For Ride Share
      if (message.data['action'] == 'customer_driver_on_the_way') {
        if(Get.isDialogOpen == true) {
          Get.back();
        }
        Get.find<RideController>().refreshRideStatus(message.data['ride_request_id']);
      }
      else if (message.data['type'] == 'ride_request' && _sharedRideActions.contains(message.data['action'])) {
        _onSharedRideAction(message.data['action'], message.data['ride_request_id']);
      }
      else if (message.data['action'] == 'customer_trip_started' && message.data['type'] == 'ride_request') {
        Get.find<SafetyAlertController>().checkDriverNeedSafety();
        Get.find<RideController>().refreshRideStatus(message.data['ride_request_id']);

    }
    else if ((message.data['action'] == 'customer_trip_resumed' || message.data['action'] == 'customer_trip_paused') && message.data['type'] == 'ride_request') {
      Get.find<RideController>().getRideDetails(message.data['ride_request_id'], isUpdate: false);
    }
    else if (message.data['action'] == 'payment_successful') {
      if (message.data['type'] == 'ride_request') {
        Get.find<RideController>().refreshRideStatus(message.data['ride_request_id']);
        PusherHelper.unsubscribeTripChannels(message.data['ride_request_id']);
      }
    }
    else if (message.data['action'] == 'customer_trip_completed' && message.data['type'] == 'ride_request') {
      Get.find<RideController>().showRideCompleted(message.data['ride_request_id']);
    }
    else if (message.data['action'] == 'customer_trip_canceled' && message.data['type'] == 'ride_request') {
      Get.find<SafetyAlertController>().cancelDriverNeedSafetyStream();
      Get.find<RideController>().getCurrentRide();
      // Carried over from `driver-trip-cancelled`, which stopped the position feed and is now gone.
      Get.find<RideController>().stopLocationRecord();
      Get.find<RideController>().refreshRideStatus(message.data['ride_request_id']);
      PusherHelper.unsubscribeTripChannels(message.data['ride_request_id']);
    }
    else if (message.data['action'] == 'driver_trip_request_canceled' && message.data['type'] == 'ride_request') {
      Get.find<RideController>().getCurrentRide();
      Get.find<RideController>().stopLocationRecord();
      Get.find<SafetyAlertController>().cancelDriverNeedSafetyStream();
      Get.offAllNamed(RouteHelper.getInitialRoute(fromSplash: false));
    }
    else if (message.data['action'] == 'driver_customer_canceled_trip' && message.data['type'] == 'ride_request') {
      Get.find<SafetyAlertController>().cancelDriverNeedSafetyStream();
      Get.find<RideController>().getCurrentRide();
      await Get.find<RideController>().getCurrentRideStatus(fromRefresh: true);
      Get.offAllNamed(RouteHelper.getInitialRoute(fromSplash: false));
    }
    else if (message.data['action'] == 'driver_received_new_bid') {
      Get.find<RideController>().getBiddingList(
          message.data['ride_request_id'], 1).then((value) {
        if (value.statusCode == 200) {
          if(Get.find<RideController>().biddingList.length != 1 && Get.isDialogOpen == true) {
            Get.back();
          }

          Get.dialog(
              barrierDismissible: true,
              barrierColor: Colors.black.withValues(alpha: 0.5),
              transitionDuration: const Duration(milliseconds: 500),
              DriverRideRequestDialog(tripId: message.data['ride_request_id'])
          );
        }
      });
    }
    else if (message.data['action'] == 'driver_canceled_ride_request') {
      Get.find<RideController>().getBiddingList(
          message.data['ride_request_id'], 1).then((value) {
        if (value.statusCode == 200) {
          if (Get.find<RideController>().biddingList.isEmpty && Get.isDialogOpen!) {
            Get.back();
          }
        }
      });
    }
    else if (message.data['action'] == 'referral_reward_received') {
      ///
    } else if (message.data['action'] == 'safety_problem_resolved') {
      Get.find<SafetyAlertController>().getSafetyAlertDetails(message.data['ride_request_id']);
    } else if( message.data['action'] == 'customer_payment_successful' && Get.currentRoute.contains('/RidePaymentScreen')) {
      Get.offAll(() => RideOrderCompleteScreen(tripId: message.data['ride_request_id'], fromNotification: true));
    }


    ///Existing Notifications

    if(message.data['type'] == 'demo_reset') {
      Get.dialog(const DemoResetDialogWidget(), barrierDismissible: false);
    }
    if(message.data['type'] == 'maintenance'){
      debugPrint("Maintenance mood is on");
      Get.find<SplashController>().getConfigData();
    }
    if(message.data['type'] == 'message' && Get.currentRoute.startsWith(RouteHelper.messages)) {
      if(AuthHelper.isLoggedIn()) {
        final ChatController chatController = Get.find<ChatController>();
        final Object? conversationId = message.data['conversation_id'];
        if(chatController.claimChatEvent('list', conversationId, 'notification')) {
          chatController.getConversationList(1);
        }
        final bool isOpenChat = chatController.messageModel!.conversation!.id.toString() == conversationId.toString();
        final bool isFirstForThread = isOpenChat && chatController.claimChatEvent('thread', conversationId, 'notification');
        if (kDebugMode) {
          debugPrint(!isOpenChat ? '====> Chat message via $transport notification | conversation: $conversationId | other chat, showing banner'
              : isFirstForThread ? '====> Chat message via $transport notification | conversation: $conversationId | came first, reloading open chat'
              : '====> Chat message via reverb chat frame | conversation: $conversationId | came first, $transport notification ignored');
        }
        if(isFirstForThread) {
          Get.find<ChatController>().getMessages(
            1, NotificationBodyModel(
            notificationType: NotificationType.message, adminId: message.data['sender_type'] == UserType.admin.name ? 0 : null,
            restaurantId: message.data['sender_type'] == UserType.vendor.name ? 0 : null,
            deliverymanId: message.data['sender_type'] == UserType.delivery_man.name ? 0 : null,
          ),
            null, int.parse(message.data['conversation_id'].toString()),
          );
        }else if(!isOpenChat) {
          NotificationHelper.showNotification(message, flutterLocalNotificationsPlugin);
        }
      }
    } else if(message.data['type'] == 'maintenance'){
      debugPrint("Maintenance mood is on");
    } else if(message.data['type'] == 'message' && Get.currentRoute.startsWith(RouteHelper.conversation)) {
      // The socket already moved the row up with its badge, so a later push adds nothing.
      final bool isFirstForList = Get.find<ChatController>().claimChatEvent('list', message.data['conversation_id'], 'notification');
      if (kDebugMode) {
        debugPrint(isFirstForList ? '====> Chat message via $transport notification | conversation: ${message.data['conversation_id']} | came first, showing banner'
            : '====> Chat message via reverb chat frame | conversation: ${message.data['conversation_id']} | came first, $transport notification ignored');
      }
      if(isFirstForList) {
        if(AuthHelper.isLoggedIn()) {
          Get.find<ChatController>().getConversationList(1);
        }
        NotificationHelper.showNotification(message, flutterLocalNotificationsPlugin);
      }
    } else if(message.data['type'] == 'demo_reset'){
    } else if(message.data['type'] == 'trip_status' && message.data['status'] == 'completed' && message.data['order_id'] != '' && message.data['order_id'] != null) {
      if(!Get.currentRoute.contains('/TaxiOrderDetailsScreen')) {
        Get.bottomSheet(TaxiMakePaymentBottomSheet(orderId: message.data['order_id']));
      }
      Get.find<TaxiOrderController>().getTripList(1, isRunning: true);
      Get.find<TaxiOrderController>().getTripList(1, isRunning: false);
      if(Get.currentRoute.contains('/TaxiOrderDetailsScreen')) {
        Get.find<TaxiOrderController>().getTripDetails(int.parse(message.data['order_id']), willUpdate: false);
      }
    }
    else {
      NotificationHelper.showNotification(message, flutterLocalNotificationsPlugin);
      if(AuthHelper.isLoggedIn()) {
        if(message.data['type'] == 'message' && Get.currentRoute.startsWith('/MapScreen')) {
          Get.find<RideController>().setRideGetMessage(true);
        }
        // A RideShare payload carries no order_id, so it has nothing to change in the order lists.
        // BOGO and Happy Hour pushes are promotions and never change an order.
        if(message.data['type'] != 'trip_status' && message.data['type'] != 'ride_request'
            && !isBogoNotification(message.data['type']) && !isHappyHourNotification(message.data['type'])) {
          Get.find<OrderController>().getOrders(OrderListType.running, 1);
          Get.find<OrderController>().getOrders(OrderListType.previous, 1);
        }
        if(message.data['type'] == 'cashback' || message.data['type'] == 'add_fund' || message.data['type'] == 'loyalty_point') {
          Get.find<ProfileController>().getUserInfo();
        }
        if(message.data['order_type'] == 'service_booking' && message.data['order_id'] != '' && message.data['order_id'] != null
            && (Get.currentRoute.startsWith(RouteHelper.bookingDetails) || Get.currentRoute.startsWith(RouteHelper.subBookingDetails))) {
          Get.find<BookingController>().refreshBookingDetail(int.parse(message.data['order_id']), notify: false);
        }
        // A provider bid on a custom service request. Only refresh when the open details page is
        // that same request — the route carries the id as a query param, so compare it too.
        if(message.data['type'] == 'custom_service_bid' && message.data['order_id'] != '' && message.data['order_id'] != null
            && Get.currentRoute.startsWith(RouteHelper.customServiceDetails)
            && Get.parameters['id'] == '${message.data['order_id']}'
            && Get.isRegistered<CustomServiceRequestController>()) {
          Get.find<CustomServiceRequestController>().refreshDetail(int.parse(message.data['order_id']));
        }

        Get.find<NotificationController>().getNotificationList(true);
        if(message.data['type'] == 'trip_status' && message.data['order_id'] != '' && message.data['order_id'] != null) {
          if(Get.isBottomSheetOpen!) {
            Get.back();
          }
          if(Get.currentRoute.contains('/TaxiOrderDetailsScreen')) {
           await Get.find<TaxiOrderController>().getTripDetails(int.parse(message.data['order_id']), willUpdate: false);
          }
          Get.find<TaxiOrderController>().getTripList(1, isRunning: true);
          Get.find<TaxiOrderController>().getTripList(1, isRunning: false);
        }

      } else if(message.data['type'] == 'trip_status' && message.data['order_id'] != '' && message.data['order_id'] != null) {
        if(Get.isBottomSheetOpen!) {
          Get.back();
        }
        if(Get.currentRoute.contains('/TaxiOrderDetailsScreen')) {
          await Get.find<TaxiOrderController>().getTripDetails(int.parse(message.data['order_id']), willUpdate: false);
        }
      }
    }

    Map<String, String> payloadData = {
      'title' : '${message.data['title']}',
      'body' : '${message.data['body']}',
      'order_id' : '${message.data['order_id']}',
      'image' : '${message.data['image']}',
      'type' : '${message.data['type']}',
    };

    PayloadModel payload = PayloadModel.fromJson(payloadData);

    if(kIsWeb) {
      showDialog(context: Get.context!, builder: (context) => Center(
        child: NotificationPopUpDialogWidget(payload),
      ));
    }
  }

  static final Map<String, DateTime> _deliveredNotifications = {};

  static bool _isFirstDelivery(String? notificationId) {
    if(notificationId == null || notificationId.isEmpty) {
      return true;
    }
    final DateTime now = DateTime.now();
    _deliveredNotifications.removeWhere((_, deliveredAt) => now.difference(deliveredAt) > const Duration(minutes: 10));
    if(_deliveredNotifications.containsKey(notificationId)) {
      return false;
    }
    _deliveredNotifications[notificationId] = now;
    return true;
  }

  static Future<void> showNotification(RemoteMessage message, FlutterLocalNotificationsPlugin fln) async {
    // iOS draws FCM banners itself; socket events have no messageId, so they are drawn here.
    final bool drawnBySystem = GetPlatform.isIOS && message.messageId != null;
    if(!drawnBySystem && message.data.isNotEmpty) {
      String? title;
      String? body;
      String? orderID;
      String? image;
      NotificationBodyModel notificationBody = convertNotification(message.data);

      title = message.data['title'];
      body = message.data['body'];
      orderID = message.data['order_id'];
      image = (message.data['image'] != null && message.data['image'].isNotEmpty) ? message.data['image'].startsWith('http') ? message.data['image']
        : '${AppConstants.baseUrl}/storage/app/public/notification/${message.data['image']}' : null;

      if(image != null && image.isNotEmpty) {
        try{
          await showBigPictureNotificationHiddenLargeIcon(title, body, orderID, notificationBody, image, fln);
        }catch(e) {
          await showBigTextNotification(title, body!, orderID, notificationBody, fln);
        }
      }else {
        await showBigTextNotification(title, body!, orderID, notificationBody, fln);
      }
    }
  }

  static Future<void> showBigTextNotification(String? title, String body, String? orderID, NotificationBodyModel? notificationBody, FlutterLocalNotificationsPlugin fln) async {
    BigTextStyleInformation bigTextStyleInformation = BigTextStyleInformation(
      body, htmlFormatBigText: true,
      contentTitle: title, htmlFormatContentTitle: true,
    );
    AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      '6ammart', AppConstants.appName, importance: Importance.max,
      styleInformation: bigTextStyleInformation, priority: Priority.max, playSound: true,
      sound: const RawResourceAndroidNotificationSound('notification'),
    );
    NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show(id: 0, title: title, body: body, notificationDetails: platformChannelSpecifics, payload: notificationBody != null ? jsonEncode(notificationBody.toJson()) : null);
  }

  static Future<void> showBigPictureNotificationHiddenLargeIcon(String? title, String? body, String? orderID, NotificationBodyModel? notificationBody, String image, FlutterLocalNotificationsPlugin fln) async {
    final String largeIconPath = await _downloadAndSaveFile(image, 'largeIcon');
    final String bigPicturePath = await _downloadAndSaveFile(image, 'bigPicture');
    final BigPictureStyleInformation bigPictureStyleInformation = BigPictureStyleInformation(
      FilePathAndroidBitmap(bigPicturePath), hideExpandedLargeIcon: true,
      contentTitle: title, htmlFormatContentTitle: true,
      summaryText: body, htmlFormatSummaryText: true,
    );
    final AndroidNotificationDetails androidPlatformChannelSpecifics = AndroidNotificationDetails(
      '6ammart', AppConstants.appName,
      largeIcon: FilePathAndroidBitmap(largeIconPath), priority: Priority.max, playSound: true,
      styleInformation: bigPictureStyleInformation, importance: Importance.max,
      sound: const RawResourceAndroidNotificationSound('notification'),
    );
    final NotificationDetails platformChannelSpecifics = NotificationDetails(android: androidPlatformChannelSpecifics);
    await fln.show(id: 0, title: title, body: body, notificationDetails: platformChannelSpecifics, payload: notificationBody != null ? jsonEncode(notificationBody.toJson()) : null);
  }

  static Future<String> _downloadAndSaveFile(String url, String fileName) async {
    final Directory directory = await getApplicationDocumentsDirectory();
    final String filePath = '${directory.path}/$fileName';
    final http.Response response = await http.get(Uri.parse(url));
    final File file = File(filePath);
    await file.writeAsBytes(response.bodyBytes);
    return filePath;
  }

  static bool isBogoNotification(String? type) {
    if(type == null || type.isEmpty) {
      return false;
    }
    return type == 'bogo_offer' || type.startsWith('bogo_') || type.startsWith('store_bogo_');
  }

  /// The customer broadcast for a running Happy Hour. Exactly `happy_hour` — unlike
  /// BOGO, there is no family of related types reaching the customer app.
  static bool isHappyHourNotification(String? type) => type == 'happy_hour';

  /// Happy Hour has no route of its own — it is a sheet shown over whatever is on
  /// screen — so the module is switched first and the sheet opened on top.
  static Future<void> routeToHappyHour(int? moduleId) async {
    if(moduleId != null && Get.find<SplashController>().module?.id != moduleId) {
      await Get.find<SplashController>().activateModuleById(moduleId);
    }
    // Refetch before opening: the offer may have ended between the push and the tap.
    await Get.find<HappyHourController>().getRunningHappyHour();
    final BuildContext? context = Get.context;
    if(context != null) {
      HappyHourScreen.show(context);
    }
  }

  static Future<void> routeToRestockedItem(int? itemId, int? storeId, int? moduleId) async {
    if(itemId == null || storeId == null) {
      return;
    }
    if(moduleId != null && Get.find<SplashController>().module?.id != moduleId) {
      await Get.find<SplashController>().activateModuleById(moduleId);
    }
    // An empty slug makes GetX match the parent '/' route and build the dashboard instead of the store.
    Get.toNamed(
      RouteHelper.getStoreRoute(id: storeId, page: 'store', slug: 'store_$storeId'),
      arguments: StoreScreen(store: Store(id: storeId), fromModule: false),
    );
    Get.bottomSheet(
      ItemNewBottomSheet(itemId: itemId, inStorePage: true, pharmacyStoreId: storeId),
      backgroundColor: Colors.transparent, isScrollControlled: true,
    );
  }

  static void routeToBogoOffer(String? offerIdOrSlug, int? moduleId) {
    if(offerIdOrSlug != null && offerIdOrSlug.isNotEmpty) {
      Get.toNamed(RouteHelper.getBogoOfferDetailsRoute(offerIdOrSlug, moduleId: moduleId));
    } else {
      Get.toNamed(RouteHelper.getBogoOfferRoute(moduleId: moduleId));
    }
  }

  static NotificationBodyModel convertNotification(Map<String, dynamic> data) {
    final type = data['type'];

    if(isHappyHourNotification(type)) {
      return NotificationBodyModel(
        type: type,
        notificationType: NotificationType.happy_hour,
        moduleId: int.tryParse('${data['module_id']}'),
      );
    }

    if(isBogoNotification(type)) {
      return NotificationBodyModel(
        type: type,
        notificationType: NotificationType.bogo_offer,
        bogoOfferId: NotificationBodyModel.firstNonEmptyOf(
          data, const ['data_id', 'bogo_offer_id', 'offer_slug', 'offer_id'],
        ),
        moduleId: int.tryParse('${data['module_id']}'),
      );
    }

    final rideRequestId = data['ride_request_id'];
    final action = data['action'];
    final nextLevel = data['next_level'];
    final rewardAmount = data['reward_amount'];
    final rewardType = data['reward_Type'];

    switch (type) {
      case 'referral_code':
        return NotificationBodyModel(notificationType: NotificationType.general);
      case 'referral_earn':
        return NotificationBodyModel(notificationType: NotificationType.referral_earn);
      case 'cashback':
        return NotificationBodyModel(notificationType: NotificationType.cashback);
      case 'loyalty_point':
        return NotificationBodyModel(notificationType: NotificationType.loyalty_point);
      case 'otp':
        return NotificationBodyModel(notificationType: NotificationType.otp);
      case 'add_fund':
        return NotificationBodyModel(notificationType: NotificationType.add_fund);
      case 'block':
        return NotificationBodyModel(notificationType: NotificationType.block);
      case 'unblock':
        return NotificationBodyModel(notificationType: NotificationType.unblock);
      case 'order_status':
        return _handleOrderNotification(data);
      case 'trip_status':
        return _handleTripNotification(data);
      case 'booking_status':
        return _handleBookingNotification(data);
      case 'booking_reschedule':
        return _handleBookingRescheduleNotification(data);
      case 'booking_location':
        return _handleBookingLocationNotification(data);
      case 'booking_edit':
        return _handleBookingEditNotification(data);
      case 'serviceman_assigned':
        return _handleServicemanAssignedNotification(data);
      case 'custom_service_bid':
        return _handleCustomServiceBidNotification(data);
      case 'custom_service_request_posted':
        return _handleCustomServiceRequestPostedNotification(data);
      case 'custom_service_bid_withdrawn':
        return _handleCustomServiceBidWithdrawnNotification(data);
      case 'message':
        return _handleMessageNotification(data);
      case 'prescription_offer':
        return NotificationBodyModel(
          notificationType: NotificationType.prescription_offer, prescriptionRequestId: int.tryParse('${data['requestId']}'),
          prescriptionOfferId: int.tryParse('${data['offerId']}'),
        );
      case 'pharmacy_restock':
        return NotificationBodyModel(
          notificationType: NotificationType.pharmacy_restock, itemId: int.tryParse('${data['item_id']}'),
          storeId: int.tryParse('${data['store_id']}'), moduleId: int.tryParse('${data['module_id']}'),
        );
      case 'ride_request':
        return NotificationBodyModel(
          type: type,
          notificationType: NotificationType.ride_request,
          rideRequestId: rideRequestId,
          action: action,
          nextLevel: nextLevel,
          rewardAmount: rewardAmount,
          rewardType: rewardType,
        );
      default:
        return NotificationBodyModel(notificationType: NotificationType.general);
    }
  }

  static NotificationBodyModel _handleOrderNotification(Map<String, dynamic> data) {
    final orderId = data['order_id'];
    return NotificationBodyModel(
      orderId: int.tryParse(orderId) ?? 0,
      notificationType: NotificationType.order,
    );
  }

  /// Service Module (addon — removable). Customer booking-status push: booking id arrives in `order_id`.
  static NotificationBodyModel _handleBookingNotification(Map<String, dynamic> data) {
    return NotificationBodyModel(
      orderId: int.tryParse('${data['order_id']}') ?? 0,
      notificationType: NotificationType.booking_status,
      type: data['type'],
    );
  }

  /// Service Module (addon — removable). Customer booking-reschedule push: booking id arrives in `order_id`.
  static NotificationBodyModel _handleBookingRescheduleNotification(Map<String, dynamic> data) {
    return NotificationBodyModel(
      orderId: int.tryParse('${data['order_id']}') ?? 0,
      notificationType: NotificationType.booking_reschedule,
      type: data['type'],
    );
  }

  /// Service Module (addon — removable). Customer booking-location push: booking id arrives in `order_id`.
  static NotificationBodyModel _handleBookingLocationNotification(Map<String, dynamic> data) {
    return NotificationBodyModel(
      orderId: int.tryParse('${data['order_id']}') ?? 0,
      notificationType: NotificationType.booking_location,
      type: data['type'],
    );
  }

  /// Service Module (addon — removable). Customer booking-edit push: booking id arrives in `order_id`.
  static NotificationBodyModel _handleBookingEditNotification(Map<String, dynamic> data) {
    return NotificationBodyModel(
      orderId: int.tryParse('${data['order_id']}') ?? 0,
      notificationType: NotificationType.booking_edit,
      type: data['type'],
    );
  }

  /// Service Module (addon — removable). Serviceman-assigned push: booking id arrives in `order_id`.
  static NotificationBodyModel _handleServicemanAssignedNotification(Map<String, dynamic> data) {
    return NotificationBodyModel(
      orderId: int.tryParse('${data['order_id']}') ?? 0,
      notificationType: NotificationType.serviceman_assigned,
      type: data['type'],
    );
  }

  /// Service Module (addon — removable). Provider-bid push: the custom service request id
  /// arrives in `order_id`, and `module_id` tells us which module to select before routing.
  static NotificationBodyModel _handleCustomServiceBidNotification(Map<String, dynamic> data) {
    return NotificationBodyModel(
      orderId: int.tryParse('${data['order_id']}') ?? 0,
      moduleId: int.tryParse('${data['module_id']}'),
      notificationType: NotificationType.custom_service_bid,
      type: data['type'],
    );
  }

  /// Service Module (addon — removable). Customer's own custom service request confirmation push:
  /// the request id arrives in `order_id`, and `module_id` tells us which module to select before routing.
  static NotificationBodyModel _handleCustomServiceRequestPostedNotification(Map<String, dynamic> data) {
    return NotificationBodyModel(
      orderId: int.tryParse('${data['order_id']}') ?? 0,
      moduleId: int.tryParse('${data['module_id']}'),
      notificationType: NotificationType.custom_service_request_posted,
      type: data['type'],
    );
  }

  /// Service Module (addon — removable). Provider withdrew their bid push: the custom service
  /// request id arrives in `order_id`, and `module_id` tells us which module to select before routing.
  static NotificationBodyModel _handleCustomServiceBidWithdrawnNotification(Map<String, dynamic> data) {
    return NotificationBodyModel(
      orderId: int.tryParse('${data['order_id']}') ?? 0,
      moduleId: int.tryParse('${data['module_id']}'),
      notificationType: NotificationType.custom_service_bid_withdrawn,
      type: data['type'],
    );
  }

  static NotificationBodyModel _handleTripNotification(Map<String, dynamic> data) {
    final orderId = data['order_id'];
    return NotificationBodyModel(
      orderId: int.tryParse(orderId) ?? 0,
      notificationType: NotificationType.trip,
    );
  }

  static NotificationBodyModel _handleMessageNotification(Map<String, dynamic> data) {
    final conversationId = data['conversation_id'];
    final senderType = data['sender_type'];

    return NotificationBodyModel(
      notificationType: NotificationType.message,
      deliverymanId: senderType == 'delivery_man' ? 0 : null,
      adminId: senderType == 'admin' ? 0 : null,
      // `vendor1` never matched: the payload's sender_type for a store is `vendor`,
      // so a vendor message notification opened the chat without its store id.
      restaurantId: senderType == UserType.vendor.name ? 0 : null,
      conversationId: int.parse(conversationId.toString()),
    );
  }

  /// Service Module (addon — removable). Selects the module the request belongs to before opening
  /// its details, so the page renders under the right module config/theme. An unknown or missing
  /// `module_id` still navigates — it just leaves the current module selected.
  static Future<void> customServiceBidRouteCheck(int? requestId, int? moduleId) async {
    if (requestId == null || requestId == 0) return;

    final SplashController splashController = Get.find<SplashController>();
    if (moduleId != null && splashController.module?.id != moduleId) {
      if (splashController.moduleList == null) {
        await splashController.getModules();
      }
      for (ModuleModel module in splashController.moduleList ?? []) {
        if (module.id == moduleId) {
          await splashController.setModule(module);
          break;
        }
      }
    }

    Get.toNamed(RouteHelper.getCustomServiceDetailsRoute(requestId));
  }

  static Future<void> rideNotificationRouteCheck(Map<String,dynamic> data, {bool formSplash = false , String? userName}) async {

    // Handle ride_request type notifications based on action
    if(data['type'] == 'ride_request') {
      //getmodule


      if(Get.find<SplashController>().module?.moduleType == null) {
        await Get.find<SplashController>().getModules();

      }

      // Check if current module is not ride-share, then switch to ride-share module
      if(Get.find<SplashController>().module?.moduleType != AppConstants.ride) {
        for(ModuleModel module in Get.find<SplashController>().moduleList!) {

          if(module.moduleType == AppConstants.ride) {
            await Get.find<SplashController>().setModule(module);

            // Execute the action after module is set
            _executeRideRequestAction(data, formSplash);
            break;
          }
        }
        // Execute the action after module is set
      } else {
        // Execute the action directly if already in ride-share module
        _executeRideRequestAction(data, formSplash);
      }

      return; // Exit early for ride_request type
    }

    if(data['action'] == 'customer_driver_on_the_way'){
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    }else if(data['action'] == 'customer_trip_started' && data['type'] == 'ride_request'){
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    }else if((data['action'] == 'customer_trip_resumed' || data['action'] == 'customer_trip_paused') && data['type'] == 'ride_request'){
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    } else if(data['action'] == 'payment_successful'){
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    }else if(data['action'] == 'customer_trip_completed' && data['type'] == 'ride_request'){
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    } else if(data['action'] == 'customer_trip_canceled' && data['type'] == 'ride_request'){
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    }else if(data['action'] == 'driver_received_new_bid'){
      Get.find<RideController>().getRideDetails(data['ride_request_id'], isUpdate: false).then((value) => {
        if(Get.currentRoute != '/MapScreen'){
          Get.find<RideController>().updateRideCurrentState(RideState.findingRider),

          _toRoute(formSplash, const MapScreen(fromScreen: MapScreenType.ride)),

        },
        Get.find<RideController>().getBiddingList(data['ride_request_id'], 1).then((value) async {
          if (value.statusCode == 200) {
            Get.dialog(
              barrierDismissible: true,
              barrierColor: Colors.black.withValues(alpha:0.5),
              transitionDuration: const Duration(milliseconds: 500),
              DriverRideRequestDialog(tripId: data['ride_request_id']),
            );
          }
        })
      });

    }
    else if(data['action'] == 'safety_problem_resolved' && data['type'] == 'safety_alert'){
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    }else{
      Get.offAllNamed(RouteHelper.getInitialRoute());
    }

  }

  static void notificationToRouteNavigate(String tripId, bool formSplash){
    Get.find<RideController>().refreshRideStatus(tripId, reapply: true, clearStack: formSplash);
  }

  static Future _toRoute(bool formSplash, Widget page) async {
    if(formSplash) {
      await Get.offAll(() => page);

    }else {
      await Get.to(() => page);
    }
  }

  static void _executeRideRequestAction(Map<String,dynamic> data, bool formSplash) {
    if(data['action'] == 'customer_driver_on_the_way'){
      if(Get.isDialogOpen == true) {
        Get.back();
      }
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    } else if(data['action'] == 'customer_trip_started'){
      Get.find<SafetyAlertController>().checkDriverNeedSafety();
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    } else if(data['action'] == 'customer_trip_resumed' || data['action'] == 'customer_trip_paused'){
      debugPrint('-----step---1');
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    } else if(data['action'] == 'payment_successful'){
      notificationToRouteNavigate(data['ride_request_id'], formSplash);

    } else if(data['action'] == 'customer_trip_completed'){
      Get.find<RideController>().showRideCompleted(data['ride_request_id'], reapply: true, clearStack: formSplash);

    } else if(data['action'] == 'customer_trip_canceled'){
      Get.find<SafetyAlertController>().cancelDriverNeedSafetyStream();
      notificationToRouteNavigate(data['ride_request_id'], formSplash);
    } else if(data['action'] == 'driver_received_new_bid'){
      Get.find<RideController>().getBiddingList(data['ride_request_id'], 1).then((value) {
        if (value.statusCode == 200) {
          if(Get.find<RideController>().biddingList.length != 1 && Get.isDialogOpen == true) {
            Get.back();
          }

          debugPrint('======bid gotten=====');
          Get.dialog(
              barrierDismissible: true,
              barrierColor: Colors.black.withValues(alpha:0.5),
              transitionDuration: const Duration(milliseconds: 500),
              DriverRideRequestDialog(tripId: data['ride_request_id'])
          );
        }
      });

    } else if(data['action'] == 'driver_canceled_ride_request'){
      Get.find<RideController>().getBiddingList(data['ride_request_id'], 1).then((value) {
        if (value.statusCode == 200) {
          if(Get.find<RideController>().biddingList.isEmpty && Get.isDialogOpen!){
            Get.back();
          }
        }
      });

    } else if(data['action'] == 'referral_reward_received'){
    } else if(data['action'] == 'safety_problem_resolved'){
      Get.find<SafetyAlertController>().getSafetyAlertDetails(data['ride_request_id']);
    }
  }

}



/// Runs in its own isolate when a message arrives with the app backgrounded or killed —
/// nothing from `main()` is initialised here, so Firebase and the notifications plugin are
/// set up again before use.
///
/// Only draws a notification when the message carries **no** `notification` block: FCM and
/// the OS render that one themselves, and building a second here would show the customer
/// two. A data-only message renders nothing without this, which is why a killed app stayed
/// silent.
@pragma('vm:entry-point')
Future<dynamic> myBackgroundMessageHandler(RemoteMessage message) async {
  if (kDebugMode) {
    debugPrint("onBackground: ${message.data} | notification: ${message.notification?.title} / ${message.notification?.body} | from: ${message.from}");
  }

  if (message.notification != null || message.data.isEmpty) {
    return;
  }

  try {
    if (Firebase.apps.isEmpty) {
      if (GetPlatform.isAndroid) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: "YOUR_GOOGLE_API_KEY",
            appId: "1:491987943015:android:a6fb4303cc4bf3d18f1ec2",
            messagingSenderId: "491987943015",
            projectId: "stackmart-500c7",
          ),
        );
      } else {
        await Firebase.initializeApp();
      }
    }

    final FlutterLocalNotificationsPlugin backgroundPlugin = FlutterLocalNotificationsPlugin();
    await backgroundPlugin.initialize(settings: const InitializationSettings(
      android: AndroidInitializationSettings('notification_icon'),
      iOS: DarwinInitializationSettings(),
    ));

    await NotificationHelper.showNotification(message, backgroundPlugin);
  } catch (e) {
    if (kDebugMode) {
      debugPrint("onBackground notification failed: $e");
    }
  }
}


class PayloadModel {
  PayloadModel({
    this.title,
    this.body,
    this.orderId,
    this.image,
    this.type,
  });

  String? title;
  String? body;
  String? orderId;
  String? image;
  String? type;

  factory PayloadModel.fromRawJson(String str) => PayloadModel.fromJson(json.decode(str));

  factory PayloadModel.fromJson(Map<String, dynamic> json) => PayloadModel(
    title: json["title"],
    body: json["body"],
    orderId: json["order_id"],
    image: json["image"],
    type: json["type"],
  );

  Map<String, dynamic> toJson() => {
    "title": title,
    "body": body,
    "order_id": orderId,
    "image": image,
    "type": type,
  };
}

// SUMMARY
// Receives push and socket notifications, shows each one once in the tray, refreshes the screens they
// affect, and routes the customer to the right page when a notification is tapped. Ride status pushes
// are always handled, even with a live socket, and they and taps go through the ride's single
// status-apply step, so each status opens its screen once. A prescription offer push opens the customer's
// prescription request list, since the payload carries no request or offer id to deep-link further.
// Both tap-handling paths log a routing failure in debug mode instead of swallowing it silently.
// Creates the Android channel FCM uses by default, so a push drawn while the app is killed has it.
