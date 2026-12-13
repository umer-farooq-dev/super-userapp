import 'dart:async';
import 'dart:collection';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:sixam_mart/common/controllers/theme_controller.dart';
import 'package:sixam_mart/common/widgets/confirmation_dialog.dart';
import 'package:sixam_mart/common/widgets/custom_bottom_sheet_widget.dart';
import 'package:sixam_mart/common/widgets/custom_button.dart';
import 'package:sixam_mart/common/widgets/custom_dialog.dart';
import 'package:sixam_mart/common/widgets/custom_snackbar.dart';
import 'package:sixam_mart/features/auth/controllers/auth_controller.dart';
import 'package:sixam_mart/features/checkout/widgets/offline_success_dialog.dart';
import 'package:sixam_mart/features/language/controllers/language_controller.dart';
import 'package:sixam_mart/features/location/domain/models/zone_response_model.dart';
import 'package:sixam_mart/features/order/controllers/order_controller.dart';
import 'package:sixam_mart/features/order/domain/models/order_details_model.dart';
import 'package:sixam_mart/features/order/domain/models/order_model.dart';
import 'package:sixam_mart/features/order/domain/models/repeat_log_model.dart';
import 'package:sixam_mart/features/order/helper/reviewable_items_helper.dart';
import 'package:sixam_mart/features/order/model/billing_value.dart';
import 'package:sixam_mart/features/order/widgets/cancellation_dialogue_widget.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/address_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/billing_summary_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/deliveryman_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/item_info_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/note_collapsible_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/order_item_status_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/parcel_type_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/payment_method_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/payment_retry_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/prescription_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/repeat_order_section.dart';
import 'package:sixam_mart/features/order/widgets/order_details_info_widgets/scheduled_order_banner.dart';
import 'package:sixam_mart/features/order/widgets/order_status_history_sheet.dart';
import 'package:sixam_mart/features/order/widgets/parcel_cancellation/cancellation_reason_bottom_sheet.dart';
import 'package:sixam_mart/features/order/widgets/parcel_cancellation/slider_button_widget.dart';
import 'package:sixam_mart/features/pro/domain/models/pro_active_offer_model.dart';
import 'package:sixam_mart/features/review/controllers/review_controller.dart';
import 'package:sixam_mart/features/review/domain/models/review_body_model.dart';
import 'package:sixam_mart/features/review/screens/rate_review_screen.dart';
import 'package:sixam_mart/features/review/widgets/rate_sheet.dart';
import 'package:sixam_mart/features/splash/controllers/splash_controller.dart';
import 'package:sixam_mart/helper/address_helper.dart';
import 'package:sixam_mart/helper/auth_helper.dart';
import 'package:sixam_mart/helper/date_converter.dart';
import 'package:sixam_mart/helper/image_cache_helper.dart';
import 'package:sixam_mart/helper/marker_helper.dart';
import 'package:sixam_mart/helper/price_converter.dart';
import 'package:sixam_mart/helper/responsive_helper.dart';
import 'package:sixam_mart/helper/route_helper.dart';
import 'package:sixam_mart/util/app_constants.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:sixam_mart/util/images.dart';
import 'package:sixam_mart/util/styles.dart';

part '../widgets/order_details_appbar.dart';
part '../widgets/order_details_info.dart';
part '../widgets/order_details_status.dart';

class OrderDetailsNewScreen extends StatefulWidget {
  final OrderModel? orderModel;
  final int? orderId;
  final bool fromNotification;
  final bool fromOfflinePayment;
  final String? contactNumber;
  final bool fromNotificationList;
  const OrderDetailsNewScreen({super.key, required this.orderModel, required this.orderId, this.fromNotification = false, this.fromOfflinePayment = false,
    this.contactNumber, this.fromNotificationList = false});

  @override
  OrderDetailsNewScreenState createState() => OrderDetailsNewScreenState();
}

class OrderDetailsNewScreenState extends State<OrderDetailsNewScreen> {
  late int? _orderId = widget.orderId;
  Timer? _timer;
  final ScrollController scrollController = ScrollController();
  final DraggableScrollableController _sheetController = DraggableScrollableController();
  GoogleMapController? _mapController;
  Set<Marker> _markers = HashSet<Marker>();
  bool _mapLoading = true;

  static const double _sheetExpandedSize = 0.92;

  Future<void> _expandSheet() async {
    if (!_sheetController.isAttached || _sheetController.size >= _sheetExpandedSize) return;
    await _sheetController.animateTo(
      _sheetExpandedSize, duration: const Duration(milliseconds: 250), curve: Curves.easeOut,
    );
  }

  void _loadData(BuildContext context, bool reload) async {
    if (widget.fromNotification || widget.fromNotificationList) {
      // A repeat series notifies for each order, but the customer follows it from the parent, so switch before loading.
      final int? parentOrderId = (await Get.find<OrderController>().getOrderDetails(_orderId.toString()))?.firstOrNull?.parentOrderId;
      if (parentOrderId != null) _orderId = parentOrderId;
    }
    Get.find<OrderController>().setActiveTrackOrder(_orderId.toString());
    Get.find<OrderController>().clearRoutePolyline();
    Get.find<OrderController>().getPaymentFailedDetails(_orderId.toString());
    await Get.find<OrderController>().trackOrder(_orderId.toString(), reload ? null : widget.orderModel, false, contactNumber: widget.contactNumber).then((value) {
      if (widget.fromOfflinePayment) {
        Future.delayed(const Duration(seconds: 2), () => showAnimatedDialog(Get.context!, OfflineSuccessDialog(orderId: _orderId)));
      }
    });
    Get.find<OrderController>().timerTrackOrder(_orderId.toString(), contactNumber: widget.contactNumber);
    await Get.find<OrderController>().getOrderDetails(_orderId.toString());
  }

  void _startApiCall() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      if (!mounted) {
        timer.cancel();
        return;
      }
      final OrderController orderController = Get.find<OrderController>();
      await orderController.timerTrackOrder(_orderId.toString(), contactNumber: widget.contactNumber);
      // The series' order statuses arrive with the details, so tracking alone would leave the Orders cards stale.
      if (mounted && orderController.orderDetails?.firstOrNull?.repeatLog != null) {
        await orderController.refreshOrderDetails(_orderId.toString());
      }
    });
  }

  ({bool? isCodActive, double? maxAmount}) _resolveCodConfig(OrderModel order, bool parcel) {
    if (parcel || order.store == null) {
      return (isCodActive: false, maxAmount: null);
    }
    bool? isCodActive = false;
    double? maxAmount;
    final zones = AddressHelper.getUserAddressFromSharedPref()?.zoneData;
    if (zones != null) {
      for (ZoneData zData in zones) {
        if (zData.id == order.store!.zoneId) {
          isCodActive = zData.cashOnDelivery;
        }
        for (Modules m in zData.modules ?? []) {
          if (m.id == order.store!.moduleId) {
            maxAmount = m.pivot!.maximumCodOrderAmount;
            break;
          }
        }
      }
    }
    return (isCodActive: isCodActive, maxAmount: maxAmount);
  }

  Future<void> _handleTrackOrder(OrderModel order) async {
    _timer?.cancel();
    await Get.toNamed(RouteHelper.getOrderTrackingRoute(order.id, widget.contactNumber))?.whenComplete(() => _startApiCall());
  }

  Future<void> _openRepeatOrder(int orderId) async {
    final OrderController orderController = Get.find<OrderController>();
    final OrderModel? order = orderController.trackModel;
    final List<OrderDetailsModel>? details = orderController.orderDetails;
    _timer?.cancel();
    await Get.toNamed(RouteHelper.getOrderDetailsRoute(orderId));
    if (!mounted) return;
    // Every details screen shares one controller, so this order is put back at once and refreshed behind it.
    orderController.setActiveTrackOrder(_orderId.toString());
    orderController.showLoadedOrder(order, details);
    orderController.timerTrackOrder(_orderId.toString(), contactNumber: widget.contactNumber);
    orderController.refreshOrderDetails(_orderId.toString());
    _startApiCall();
  }

  Future<void> _setMarkers(OrderModel order) async {
    final bool isRestaurant = order.moduleType == 'food';
    try {
      final results = await Future.wait([
        MarkerHelper.createLabeledMarker(
          label: isRestaurant ? 'restaurant'.tr : 'store'.tr,
          imagePath: Images.restaurantMarkerIcon,
          iconSize: 32
        ),
        MarkerHelper.createLabeledMarker(
          label: 'rider'.tr,
          imagePath: Images.riderMarkerIcon,
          iconSize: 32
        ),
        MarkerHelper.createLabeledMarker(
          label: 'my_location'.tr,
          imagePath: Images.userMarkerIcon,
          iconSize: 32
        ),
      ]);
      final BitmapDescriptor storeIcon = results[0];
      final BitmapDescriptor dmIcon = results[1];
      final BitmapDescriptor userIcon = results[2];

      final Set<Marker> markers = HashSet<Marker>();

      if (order.store?.latitude != null && order.store?.longitude != null) {
        markers.add(Marker(
          markerId: const MarkerId('store'),
          position: LatLng(double.parse(order.store!.latitude!), double.parse(order.store!.longitude!)),
          icon: storeIcon,
          infoWindow: InfoWindow(title: order.store!.name ?? ''),
        ));
      }

      if (order.deliveryAddress?.latitude != null && order.deliveryAddress?.longitude != null) {
        markers.add(Marker(
          markerId: const MarkerId('destination'),
          position: LatLng(double.parse(order.deliveryAddress!.latitude!), double.parse(order.deliveryAddress!.longitude!)),
          icon: userIcon,
          infoWindow: InfoWindow(title: 'your_location'.tr),
        ));
      }

      final String? dmLat = order.deliveryMan?.lat;
      final String? dmLng = order.deliveryMan?.lng;
      if (dmLat != null && dmLng != null && dmLat.isNotEmpty && dmLng.isNotEmpty) {
        markers.add(Marker(
          markerId: const MarkerId('delivery_boy'),
          position: LatLng(double.parse(dmLat), double.parse(dmLng)),
          icon: dmIcon,
          infoWindow: InfoWindow(title: 'delivery_man'.tr),
        ));

        if (order.deliveryAddress?.latitude != null && order.deliveryAddress?.longitude != null) {
          Get.find<OrderController>().getDirectionPolyline(
            origin: LatLng(double.parse(dmLat), double.parse(dmLng)),
            destination: LatLng(double.parse(order.deliveryAddress!.latitude!), double.parse(order.deliveryAddress!.longitude!)),
          );
        }
      }

      if (_mapController != null
          && order.deliveryAddress?.latitude != null
          && order.store?.latitude != null) {
        final double addrLat = double.parse(order.deliveryAddress!.latitude!);
        final double addrLng = double.parse(order.deliveryAddress!.longitude!);
        final double storeLat = double.parse(order.store!.latitude!);
        final double storeLng = double.parse(order.store!.longitude!);
        final LatLngBounds bounds = LatLngBounds(
          southwest: LatLng(
            addrLat < storeLat ? addrLat : storeLat,
            addrLng < storeLng ? addrLng : storeLng,
          ),
          northeast: LatLng(
            addrLat > storeLat ? addrLat : storeLat,
            addrLng > storeLng ? addrLng : storeLng,
          ),
        );
        _mapController!.moveCamera(CameraUpdate.newLatLngBounds(bounds, 80));
      }

      if (mounted) setState(() { _markers = markers; _mapLoading = false; });
    } catch (_) {
      if (mounted) setState(() { _mapLoading = false; });
    }
  }

  @override
  void initState() {
    super.initState();
    _loadData(context, false);
    _startApiCall();
  }

  @override
  void dispose() {
    _timer?.cancel();
    final orderController = Get.find<OrderController>();
    if (orderController.activeTrackOrderId == _orderId.toString()) {
      orderController.setActiveTrackOrder(null);
    }
    _mapController?.dispose();
    scrollController.dispose();
    _sheetController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: Navigator.canPop(context),
      onPopInvokedWithResult: (didPop, result) async {
        if (widget.fromNotification || widget.fromOfflinePayment) {
          Get.offAllNamed(RouteHelper.getInitialRoute());
        } else {
          return;
        }
      },
      child: GetBuilder<OrderController>(builder: (orderController) {
        double deliveryCharge = 0;
        double itemsPrice = 0;
        double discount = 0;
        double couponDiscount = 0;
        double tax = 0;
        double addOns = 0;
        double dmTips = 0;
        double additionalCharge = 0;
        double extraPackagingCharge = 0;
        double referrerBonusAmount = 0;
        double proDiscount = 0;
        double deliveryTypeCharge = 0;
        OrderModel? order = orderController.trackModel;
        bool parcel = false;
        bool prescriptionOrder = false;
        bool taxIncluded = false;
        bool ongoing = false;
        bool isCashOnDeliveryActive = false;
        double? maxCodOrderAmount;
        bool isHappyHour = false;
        double happyHourPercentage = 0;
        bool isStoreDiscount = false;

        if (orderController.orderDetails != null && order != null) {
          parcel = order.orderType == 'parcel';
          prescriptionOrder = order.prescriptionOrder!;
          deliveryCharge = order.deliveryCharge!;
          couponDiscount = order.couponDiscountAmount!;
          
          discount = order.storeDiscountAmount! + order.flashAdminDiscountAmount! + order.flashStoreDiscountAmount!;
          tax = order.totalTaxAmount!;
          dmTips = order.dmTips!;
          taxIncluded = order.taxStatus!;
          additionalCharge = order.additionalCharge!;
          extraPackagingCharge = order.extraPackagingAmount!;
          referrerBonusAmount = order.referrerBonusAmount!;
          proDiscount = (order.benefitType == ProBenefitType.discount && (order.proDiscount ?? 0) > 0) ? order.proDiscount! : 0;
          if((order.deliveryType == 'slightly_delay' || order.deliveryType == 'express') && order.deliveryTypeCharge != null) {
            deliveryTypeCharge = order.deliveryType == 'slightly_delay' ? -order.deliveryTypeCharge! : order.deliveryTypeCharge!;
          }
          if (prescriptionOrder) {
            final orderAmount = order.orderAmount ?? 0;
            itemsPrice = (orderAmount + discount + couponDiscount + proDiscount) - ((taxIncluded ? 0 : tax) + deliveryCharge) - dmTips - additionalCharge;
          } else {
            for (OrderDetailsModel orderDetails in orderController.orderDetails!) {
              if (orderDetails.isHappyHour) {
                isHappyHour = true;
                happyHourPercentage = orderDetails.discountPercentage ?? happyHourPercentage;
              }
              if (orderDetails.isStoreDiscount) {
                isStoreDiscount = true;
              }
              if (orderDetails.isBogoBundle) {
                itemsPrice = itemsPrice + (orderDetails.bogoDetails?.totalPrice ?? 0);
                continue;
              }
              for (AddOn addOn in orderDetails.addOns ?? <AddOn>[]) {addOns = addOns + (addOn.price! * addOn.quantity!);}
              itemsPrice = itemsPrice + ((orderDetails.price ?? 0) * (orderDetails.quantity ?? 0));
            }
          }

          // shortcut: assumes every order in the series has the same items, revisit if the API sends the series' item total.
          if (order.isRepeatParent) {
            itemsPrice *= order.childOrdersCount ?? 1;
            addOns *= order.childOrdersCount ?? 1;
          }

          final cod = _resolveCodConfig(order, parcel);
          isCashOnDeliveryActive = cod.isCodActive ?? false;
          maxCodOrderAmount = cod.maxAmount;

          ongoing = (order.orderStatus != 'delivered' && order.orderStatus != 'failed' && order.orderStatus != 'canceled' && order.orderStatus != 'refund_requested'
              && order.orderStatus != 'refunded' && order.orderStatus != 'refund_request_canceled');
        }
        final subTotal = itemsPrice + addOns;
        final total = itemsPrice + addOns - discount + (taxIncluded ? 0 : tax) + deliveryCharge + deliveryTypeCharge - couponDiscount + dmTips + additionalCharge + extraPackagingCharge - referrerBonusAmount - proDiscount;
        final isReady = orderController.orderDetails != null && order != null && orderController.trackModel != null;

        final billing = BillingValues(parcel: parcel,  prescriptionOrder: prescriptionOrder, itemsPrice: itemsPrice, addOns: addOns,
          subTotal: subTotal, discount: discount, couponDiscount: couponDiscount, referrerBonusAmount: referrerBonusAmount,
          additionalCharge: additionalCharge, tax: tax, taxIncluded: taxIncluded, dmTips: dmTips, extraPackagingCharge: extraPackagingCharge,
          deliveryCharge: deliveryCharge, deliveryTypeCharge: deliveryTypeCharge, total: total,
          isHappyHour: isHappyHour, happyHourPercentage: happyHourPercentage, isStoreDiscount: isStoreDiscount);

        final bool hasDeliveryMan = order?.deliveryMan != null;
        // A series' root stands for every order in it, so one order's status, ETA and rider map would mislead.
        final bool isRepeatParent = order?.isRepeatParent ?? false;

        return Scaffold(
          backgroundColor: Theme.of(context).cardColor,
          appBar: _OrderDetailsAppBar(deliveryManAssigned: hasDeliveryMan),

          body: SafeArea(
            child: !isReady
              ? const Center(child: CircularProgressIndicator())
              : hasDeliveryMan && ongoing && !isRepeatParent
                ? Stack(children: [
                    Positioned.fill(
                      child: GoogleMap(
                        initialCameraPosition: CameraPosition(
                          target: LatLng(
                            double.tryParse(order.deliveryAddress?.latitude ?? '') ?? 0.0,
                            double.tryParse(order.deliveryAddress?.longitude ?? '') ?? 0.0,
                          ),
                          zoom: 15,
                        ),
                        markers: _markers,
                        polylines: orderController.routePolyline.length > 1 ? {
                          Polyline(
                            polylineId: const PolylineId('order_route'),
                            points: orderController.routePolyline,
                            width: 2,
                          ),
                        } : <Polyline>{},
                        zoomControlsEnabled: false,
                        onMapCreated: (controller) {
                          _mapController = controller;
                          _setMarkers(order);
                        },
                        style: Get.find<ThemeController>().darkTheme
                            ? Get.find<ThemeController>().darkMap
                            : Get.find<ThemeController>().lightMap,
                      ),
                    ),

                    if (_mapLoading) const Center(child: CircularProgressIndicator()),

                    Positioned.fill(child: DraggableScrollableSheet(
                      controller: _sheetController,
                      initialChildSize: 0.45,
                      minChildSize: 0.25,
                      maxChildSize: 1,
                      snap: true,
                      snapSizes: const [0.45, _sheetExpandedSize],
                      builder: (ctx, sheetScrollController) => CustomScrollView(
                        controller: sheetScrollController,
                        physics: const ClampingScrollPhysics(),
                        slivers: [
                          SliverToBoxAdapter(child: _OrderDetailsStatus(order: order, ongoing: ongoing)),
                          SliverToBoxAdapter(
                            child: Container(
                              decoration: BoxDecoration(
                                color: Theme.of(context).cardColor,
                                borderRadius: const BorderRadius.only(
                                  topLeft: Radius.circular(Dimensions.radiusExtraLarge),
                                  topRight: Radius.circular(Dimensions.radiusExtraLarge),
                                ),
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    margin: const EdgeInsets.only(top: Dimensions.paddingSizeSmall, bottom: Dimensions.paddingSizeExtraSmall),
                                    width: 40, height: 4,
                                    decoration: BoxDecoration(
                                      color: Theme.of(context).disabledColor.withValues(alpha: 0.4),
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  _OrderDetailsInfo(
                                    order: order,
                                    total: total,
                                    orderDetails: orderController.orderDetails ?? const [],
                                    billing: billing,
                                    isDraggable: true,
                                    onExpandSheet: _expandSheet,
                                    onOpenRepeatOrder: _openRepeatOrder,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          SliverToBoxAdapter(
                            child: _BottomView(
                              orderController: orderController, order: order, parcel: parcel, totalPrice: total, subtotal: subTotal,
                              billing: billing, isCashOnDeliveryActive: isCashOnDeliveryActive, maxCodOrderAmount: maxCodOrderAmount,
                              contactNumber: widget.contactNumber, onTrackOrder: () => _handleTrackOrder(order),
                            ),
                          ),
                        ],
                      ),
                    )),
                  ])
                : Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Theme.of(context).canvasColor.withValues(alpha: 3), Theme.of(context).cardColor],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.start, children: [
                      Expanded(
                        child: LayoutBuilder(builder: (context, constraints) {
                          return SingleChildScrollView(
                            controller: scrollController,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(minHeight: constraints.maxHeight),
                              child: SizedBox(
                                width: Dimensions.webMaxWidth,
                                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                                  if (!isRepeatParent) _OrderDetailsStatus(order: order, ongoing: ongoing),
                                  _OrderDetailsInfo(
                                    order: order,
                                    total: total,
                                    orderDetails: orderController.orderDetails ?? const [],
                                    billing: billing,
                                    onOpenRepeatOrder: _openRepeatOrder,
                                  ),
                                ]),
                              ),
                            ),
                          );
                        }),
                      ),
                      _BottomView(
                        orderController: orderController, order: order, parcel: parcel, totalPrice: total, subtotal: subTotal,
                        billing: billing, isCashOnDeliveryActive: isCashOnDeliveryActive, maxCodOrderAmount: maxCodOrderAmount,
                        contactNumber: widget.contactNumber, onTrackOrder: () => _handleTrackOrder(order),
                      ),
                    ]),
                  ),
          ),
        );
      }),
    );
  }
}

// SUMMARY
// Order details screen. Polls order tracking and a repeat series' orders, resolves billing totals and cash-on-delivery limits,
// and shows either a live rider map with a draggable details sheet or a plain scrolling details view. Opened from a
// notification for one order of a repeat series, it shows the series' parent order instead, which has no status,
// ETA or rider map of its own.
