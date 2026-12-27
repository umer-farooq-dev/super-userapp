import 'package:get/get.dart';
import 'package:sixam_mart/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart/features/favourite/controllers/favourite_controller.dart';
import 'package:sixam_mart/features/location/controllers/location_controller.dart';
import 'package:sixam_mart/features/onboard/helpers/default_zone_helper.dart';
import 'package:sixam_mart/features/notification/domain/models/notification_body_model.dart';
import 'package:sixam_mart/features/pharmacy_module/prescription/screen/prescription_order_list_screen.dart';
import 'package:sixam_mart/features/rental_module/rental_order/screens/taxi_order_details_screen.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/maintenance_helper.dart';
import 'package:sixam_mart/helper/notification_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';

  void route({NotificationBodyModel? body}) {
    double? minimumVersion = _getMinimumVersion();
    bool isMaintenanceMode = MaintenanceHelper.isMaintenanceEnable();
    bool needsUpdate = AppConstants.appVersion < minimumVersion!;

    if(needsUpdate || isMaintenanceMode) {
      Get.offNamed(RouteHelper.getUpdateRoute(needsUpdate));
    }else if(!GetPlatform.isWeb){
      if(body != null) {
        _forNotificationRouteProcess(body);
      }else {
        _handleUserRouting();
      }
    }
  }

  double? _getMinimumVersion() {
    if (GetPlatform.isAndroid) {
      return Get.find<SplashController>().configModel!.appMinimumVersionAndroid;
    } else if (GetPlatform.isIOS) {
      return Get.find<SplashController>().configModel!.appMinimumVersionIos;
    }
    return 0;
  }

  void _forNotificationRouteProcess(NotificationBodyModel? notificationBody) {
    final notificationType = notificationBody?.notificationType;

    final Map<NotificationType, Function> notificationActions = {
      NotificationType.order: () => Get.toNamed(RouteHelper.getOrderDetailsRoute(notificationBody!.orderId, fromNotification: true)),
      NotificationType.block: () => Get.offNamed(RouteHelper.getSignInRoute(RouteHelper.notification)),
      NotificationType.unblock: () => Get.offNamed(RouteHelper.getSignInRoute(RouteHelper.notification)),
      NotificationType.message: () =>  Get.toNamed(RouteHelper.getChatRoute(notificationBody: notificationBody, conversationID: notificationBody!.conversationId, fromNotification: true)),
      NotificationType.add_fund: () => Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true)),
      NotificationType.referral_earn: () => Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true)),
      NotificationType.cashback: () => Get.toNamed(RouteHelper.getWalletRoute(fromNotification: true)),
      NotificationType.loyalty_point: () => Get.toNamed(RouteHelper.getLoyaltyRoute(fromNotification: true)),
      NotificationType.general: () => Get.toNamed(RouteHelper.getNotificationRoute(fromNotification: true)),
      NotificationType.booking_status: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(notificationBody!.orderId, fromNotification: true)),
      NotificationType.booking_reschedule: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(notificationBody!.orderId, fromNotification: true)),
      NotificationType.booking_location: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(notificationBody!.orderId, fromNotification: true)),
      NotificationType.booking_edit: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(notificationBody!.orderId, fromNotification: true)),
      NotificationType.serviceman_assigned: () => Get.toNamed(RouteHelper.getBookingDetailsRoute(notificationBody!.orderId, fromNotification: true)),
      NotificationType.custom_service_bid: () async => await NotificationHelper.customServiceBidRouteCheck(notificationBody!.orderId, notificationBody.moduleId),
      NotificationType.custom_service_request_posted: () async => await NotificationHelper.customServiceBidRouteCheck(notificationBody!.orderId, notificationBody.moduleId),
      NotificationType.custom_service_bid_withdrawn: () async => await NotificationHelper.customServiceBidRouteCheck(notificationBody!.orderId, notificationBody.moduleId),
      NotificationType.bogo_offer: () => NotificationHelper.routeToBogoOffer(
          notificationBody?.bogoOfferId, notificationBody?.moduleId),
      NotificationType.trip: () => _openOverHome(() {
        final int? tripId = notificationBody?.orderId;
        if(tripId != null) {
          Get.to(() => TaxiOrderDetailsScreen(tripId: tripId));
        }
      }),
      NotificationType.happy_hour: () => _openOverHome(() => NotificationHelper.routeToHappyHour(notificationBody?.moduleId)),
      NotificationType.prescription_offer: () => PrescriptionOrderListScreen.show(
          requestId: notificationBody?.prescriptionRequestId, offerId: notificationBody?.prescriptionOfferId),
      NotificationType.pharmacy_restock: () => _openOverHome(() => NotificationHelper.routeToRestockedItem(
          notificationBody?.itemId, notificationBody?.storeId, notificationBody?.moduleId)),
      NotificationType.ride_request: () async {
        if(notificationBody != null) {
          // Convert NotificationBodyModel to Map for notificationRouteCheck
          Map<String, dynamic> notificationData = {
            'type': 'ride_request',
            'action': notificationBody.action,
            'ride_request_id': notificationBody.rideRequestId,
            'next_level': notificationBody.nextLevel,
            'reward_amount': notificationBody.rewardAmount,
            'reward_type': notificationBody.rewardType,
          };
          await NotificationHelper.rideNotificationRouteCheck(notificationData, formSplash: true);
        }
      },
    };

    // A type with no screen of its own still has to leave the splash.
    (notificationActions[notificationType] ?? _handleUserRouting).call();
  }

  // Home replaces the splash first, so back from the opened screen lands on Home, not the splash.
  Future<void> _openOverHome(void Function() open) async {
    await _handleUserRouting();
    open();
  }

  Future<void> _forLoggedInUserRouteProcess() async {
    Get.find<AuthController>().updateToken();
    if (AddressHelper.getUserAddressFromSharedPref() != null) {
      if(Get.find<SplashController>().module != null && Get.find<SplashController>().module!.moduleType.toString() != AppConstants.ride) {
        await Get.find<FavouriteController>().getFavouriteList();
      }
      Get.offNamed(RouteHelper.getInitialRoute(fromSplash: true));
    } else {
      Get.find<LocationController>().navigateToLocationScreen('splash', offNamed: true);
    }
  }

  void _newlyRegisteredRouteProcess() {
    Get.offNamed(RouteHelper.getOnBoardingRoute());
  }

  Future<void> _forGuestUserRouteProcess() async {
    if (AddressHelper.getUserAddressFromSharedPref() == null) {
      await DefaultZoneHelper.ensureReadyForFeed();
    }
    Get.offNamed(RouteHelper.getInitialRoute(fromSplash: true));
  }

  Future<void> _handleUserRouting() async {
    final SplashController splash = Get.find<SplashController>();
    final bool introAllowed = splash.configModel?.superAppFeatures?.introVideoEnabled ?? true;
    if (AuthHelper.isLoggedIn()) {
      await _forLoggedInUserRouteProcess();
    } else if (splash.showIntro() == true && introAllowed) {
      _newlyRegisteredRouteProcess();
    } else if (AuthHelper.isGuestLoggedIn()) {
      await _forGuestUserRouteProcess();
    } else {
      await Get.find<AuthController>().guestLogin();
      await _forGuestUserRouteProcess();
    }
  }

// SUMMARY
// Decides where the splash sends the user once the config has loaded: the update screen, the screen a
// tapped notification points at, or the normal home, language, onboarding or location route.
