part of '../screens/order_details_new_screen.dart';

class _OrderDetailsInfo extends StatefulWidget {
  final OrderModel order;
  final double total;
  final List<OrderDetailsModel> orderDetails;
  final BillingValues billing;
  final bool? isDraggable;
  final Future<void> Function()? onExpandSheet;
  final ValueChanged<int> onOpenRepeatOrder;

  const _OrderDetailsInfo({
    required this.order,
    required this.total,
    required this.orderDetails,
    required this.billing,
    this.isDraggable = false,
    this.onExpandSheet,
    required this.onOpenRepeatOrder,
  });

  @override
  State<_OrderDetailsInfo> createState() => _OrderDetailsInfoState();
}

class _OrderDetailsInfoState extends State<_OrderDetailsInfo> {
  final GlobalKey _billingKey = GlobalKey();

  Future<void> _scrollToBilling() async {
    await widget.onExpandSheet?.call();
    final BuildContext? billingContext = _billingKey.currentContext;
    if (billingContext == null || !billingContext.mounted) return;
    await Scrollable.ensureVisible(
      billingContext, duration: const Duration(milliseconds: 400), curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor.withValues(alpha: 0.08);
    final hasItems = widget.orderDetails.isNotEmpty;
    final OrderDetailsModel? firstLine = widget.orderDetails.firstOrNull;
    final RepeatLogModel? repeatLog = widget.order.moduleType == AppConstants.pharmacy ? firstLine?.repeatLog : null;
    final bool isSingleSeriesOrder = repeatLog != null && firstLine?.parentOrderId != null;
    final bool showsPrescription = !isSingleSeriesOrder && PrescriptionSection.hasPrescription(widget.order);
    final bool movesOrderNote = showsPrescription && PrescriptionSection.showsOrderNote(widget.order);

    return Container(
      padding: EdgeInsets.only(
        left: Dimensions.paddingSizeDefault, right: Dimensions.paddingSizeDefault,
        top: widget.isDraggable! ? Dimensions.paddingSizeSmall : Dimensions.paddingSizeLarge,
        bottom: Dimensions.paddingSizeSmall,
      ),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(Dimensions.radiusExtraLarge),
          topRight: Radius.circular(Dimensions.radiusExtraLarge),
        ),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (widget.isDraggable! && widget.order.deliveryMan != null) ...[
          DeliveryManSection(order: widget.order),
          const SizedBox(height: Dimensions.paddingSizeDefault),
        ],

        OrderItemStatusSection(
          order: widget.order, total: widget.total, repeatType: repeatLog?.repeatType,
          // The parent keeps its plain ID, and each order in the series shows its letter.
          displayId: isSingleSeriesOrder ? firstLine?.orderDisplayId : null,
        ),

        widget.order.orderStatus != 'canceled' && Get.find<SplashController>().configModel!.orderDeliveryVerification! ? Divider(height: Dimensions.paddingSizeLarge, color: Theme.of(context).disabledColor.withValues(alpha: 0.5)) : const SizedBox(),
        widget.order.orderStatus != 'canceled' && Get.find<SplashController>().configModel!.orderDeliveryVerification! ? Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('delivery_verification_code'.tr, style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),

          Text(widget.order.otp ?? '', style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge)),
        ]) : const SizedBox(),
        widget.order.orderStatus != 'canceled' && Get.find<SplashController>().configModel!.orderDeliveryVerification! ? Divider(height: Dimensions.paddingSizeLarge, color: Theme.of(context).disabledColor.withValues(alpha: 0.5)) : const SizedBox(),

        GestureDetector(
          onTap: _scrollToBilling,
          child: Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
            Text(
              PriceConverter.convertPrice(widget.total),
              style: robotoBold.copyWith(fontSize: Dimensions.fontSizeExtraLarge),
            ),
            const SizedBox(width: Dimensions.paddingSizeSmall),

            Container(width: 24, height: 24,
              decoration: BoxDecoration(color: Theme.of(context).disabledColor.withValues(alpha: 0.12), shape: BoxShape.circle),
              child: Icon(Icons.keyboard_arrow_down, size: 16, color: Theme.of(context).textTheme.bodyLarge?.color),
            ),
          ]),
        ),

        Padding(
          padding: const EdgeInsets.only(top: Dimensions.paddingSizeDefault),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Divider(height: 20, thickness: 1, color: dividerColor),

            if (repeatLog != null) ...[
              const SizedBox(height: Dimensions.paddingSizeSmall),
              RepeatOrderDatesRow(
                repeatLog: repeatLog,
                singleOrderDate: isSingleSeriesOrder ? repeatLog.orders.firstWhereOrNull((RepeatLogOrder order) => order.id == widget.order.id)?.scheduleAt : null,
              ),
              const SizedBox(height: Dimensions.paddingSizeDefault),
            ] else if (widget.order.scheduled == 1) ...[
              ScheduledOrderBanner(order: widget.order),
              Divider(height: 20, thickness: 1, color: dividerColor),
            ],

            if (!widget.isDraggable! && widget.order.deliveryMan != null) ...[
              const SizedBox(height: Dimensions.paddingSizeSmall),
              DeliveryManSection(order: widget.order),
              const SizedBox(height: Dimensions.paddingSizeDefault),
            ],

            StoreUserAddressBlock(order: widget.order),

            if ((widget.order.deliveryInstruction != null || widget.order.unavailableItemNote != null || (widget.order.orderNote != null && !movesOrderNote) || (widget.order.bringChangeAmount != null && widget.order.bringChangeAmount! > 0))) ...[
              const SizedBox(height: Dimensions.paddingSizeDefault),
              NotesCollapsible(order: widget.order, hideOrderNote: movesOrderNote),
            ],
          ]),
        ),

        if (repeatLog != null && !isSingleSeriesOrder) ...[
          Divider(height: 40, thickness: 1, color: dividerColor),
          RepeatOrdersSection(repeatLog: repeatLog, currentOrderId: widget.order.id, onOpenOrder: widget.onOpenRepeatOrder),
        ],

        if (showsPrescription) ...[
          Divider(height: 40, thickness: 1, color: dividerColor),
          PrescriptionSection(order: widget.order),
        ],

        if (hasItems) ...[
          Divider(height: 40, thickness: 1, color: dividerColor),
          ItemInfoSection(orderDetails: widget.orderDetails),
        ],

        if (widget.order.orderType == 'parcel' && widget.order.parcelCategory != null) ...[
          Divider(height: 40, thickness: 1, color: dividerColor),
          ParcelTypeSection(order: widget.order),
        ],

        if((widget.order.payments != null && widget.order.payments!.isNotEmpty) || (widget.order.paymentMethod != null && widget.order.paymentMethod!.isNotEmpty)) ...[
          Divider(height: 40, thickness: 1, color: dividerColor),
          if(widget.order.payments != null && widget.order.payments!.isNotEmpty)
            PaymentMethodSection(payments: widget.order.payments!)
          else
            PaymentMethodSection(payments: [Payments(paymentMethod: widget.order.paymentMethod, amount: widget.order.orderAmount)]),

          // Renders nothing unless the payment never completed — see PaymentRetrySection.
          PaymentRetrySection(order: widget.order),
        ],

        Divider(height: 40, thickness: 1, color: dividerColor),
        BillingSummarySection(key: _billingKey, order: widget.order, billing: widget.billing),
      ]),
    );
  }
}

class _BottomView extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final bool parcel;
  final double totalPrice;
  final double subtotal;
  final BillingValues billing;
  final bool isCashOnDeliveryActive;
  final double? maxCodOrderAmount;
  final String? contactNumber;
  final VoidCallback onTrackOrder;

  const _BottomView({
    required this.orderController,
    required this.order,
    required this.parcel,
    required this.totalPrice,
    required this.subtotal,
    required this.billing,
    required this.isCashOnDeliveryActive,
    required this.maxCodOrderAmount,
    required this.contactNumber,
    required this.onTrackOrder,
  });

  @override
  Widget build(BuildContext context) {
    return parcel ? _ParcelBottomView(orderController: orderController, order: order, totalPrice: totalPrice, subtotal: subtotal, billing: billing, isCashOnDeliveryActive: isCashOnDeliveryActive,
    maxCodOrderAmount: maxCodOrderAmount, contactNumber: contactNumber, onTrackOrder: onTrackOrder)
    : _RegularBottomView(orderController: orderController, order: order, totalPrice: totalPrice, subtotal: subtotal, billing: billing, isCashOnDeliveryActive: isCashOnDeliveryActive,
    maxCodOrderAmount: maxCodOrderAmount, contactNumber: contactNumber, onTrackOrder: onTrackOrder);
  }
}

class _RegularBottomView extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final double totalPrice;
  final double subtotal;
  final BillingValues billing;
  final bool isCashOnDeliveryActive;
  final double? maxCodOrderAmount;
  final String? contactNumber;
  final VoidCallback onTrackOrder;

  const _RegularBottomView({required this.orderController, required this.order, required this.totalPrice, required this.subtotal, required this.billing,
  required this.isCashOnDeliveryActive, required this.maxCodOrderAmount, required this.contactNumber, required this.onTrackOrder});

  @override
  Widget build(BuildContext context) {
    final showCancelButton = _ButtonVisibilityHelper.shouldShowCancelButton(order, orderController);
    final showReviewButton = _ButtonVisibilityHelper.shouldShowReviewButton(order, orderController);
    final showAnything = orderController.showCancelled || showCancelButton || showReviewButton;

    if (!showAnything) return const SizedBox.shrink();

    return _StickyBottomBar(
      child: Column(children: [
        if (!orderController.showCancelled) ...[

          if (showCancelButton)
            _CancelButtonRow(
              parcel: false,
              onCancelPressed: () {
                orderController.setOrderCancelReason('');
                Get.dialog(CancellationDialogueWidget(
                  orderId: order.id,
                  contactNumber: contactNumber,
                ));
              },
            ),
        ] else
          const _CancelledOrderView(),

        if (showReviewButton)
          _ReviewButton(orderController: orderController, order: order),
      ]),
    );
  }
}

class _ParcelBottomView extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final double totalPrice;
  final double subtotal;
  final BillingValues billing;
  final bool isCashOnDeliveryActive;
  final double? maxCodOrderAmount;
  final String? contactNumber;
  final VoidCallback onTrackOrder;

  const _ParcelBottomView({
    required this.orderController,
    required this.order,
    required this.totalPrice,
    required this.subtotal,
    required this.billing,
    required this.isCashOnDeliveryActive,
    required this.maxCodOrderAmount,
    required this.contactNumber,
    required this.onTrackOrder,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveHelper.isDesktop(context);
    final showCancelButton = _ButtonVisibilityHelper.shouldShowParcelCancelButton(order, orderController);
    final showReturnOtp = _ButtonVisibilityHelper.shouldShowParcelReturnOtp(order);
    final showReviewButton = _ButtonVisibilityHelper.shouldShowParcelReviewButton(order);
    final showSwitchToCodButton = _ButtonVisibilityHelper.shouldShowSwitchToCodButton(order, isCashOnDeliveryActive);
    final showAnything = orderController.showCancelled
        || showCancelButton
        || showReturnOtp
        || showReviewButton
        || showSwitchToCodButton;

    if (!showAnything) return const SizedBox.shrink();

    return _StickyBottomBar(
      child: Column(children: [
        if (!orderController.showCancelled) ...[

          if (showCancelButton)
            _CancelButtonRow(
              parcel: true,
              onCancelPressed: () {
                final isBeforePickup = ['pending', 'accepted', 'confirmed'].contains(order.orderStatus);
                final cancellationSheet = CancellationReasonBottomSheet(
                  isBeforePickup: isBeforePickup,
                  orderId: order.id,
                  contactNumber: contactNumber,
                  chargePayerSender: order.chargePayer == 'sender',
                  orderAmount: order.orderAmount ?? 0,
                  dmTips: order.dmTips ?? 0,
                );
                if (isDesktop) {
                  Get.dialog(Dialog(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Dimensions.radiusSmall)),
                    insetPadding: const EdgeInsets.all(Dimensions.paddingSizeLarge),
                    clipBehavior: Clip.antiAliasWithSaveLayer,
                    child: cancellationSheet,
                  ));
                } else {
                  showCustomBottomSheet(child: cancellationSheet);
                }
              },
            ),

          if (showSwitchToCodButton)
            _SwitchToCodButton(
              orderController: orderController,
              order: order,
              parcel: true,
              totalPrice: totalPrice,
              maxCodOrderAmount: maxCodOrderAmount,
            ),
        ] else
          const _CancelledOrderView(),

        if (showReturnOtp) ...[
          _ParcelReturnOtpDisplay(order: order),
          const SizedBox(height: Dimensions.paddingSizeSmall),

          _ParcelReturnSlider(
            orderController: orderController,
            order: order,
            contactNumber: contactNumber,
          ),
        ],

        if (showReviewButton)
          _ReviewButton(orderController: orderController, order: order),
      ]),
    );
  }
}

class _StickyBottomBar extends StatelessWidget {
  final Widget child;

  const _StickyBottomBar({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5, spreadRadius: 1)],
      ),
      padding: const EdgeInsets.symmetric(
        horizontal: Dimensions.paddingSizeDefault,
        vertical: Dimensions.paddingSizeSmall,
      ),
      child: child,
    );
  }
}

class _CancelButtonRow extends StatelessWidget {
  final bool parcel;
  final VoidCallback onCancelPressed;

  const _CancelButtonRow({required this.parcel, required this.onCancelPressed});

  @override
  Widget build(BuildContext context) {
    final errorColor = Theme.of(context).colorScheme.error;
    return Padding(
      padding: const EdgeInsets.only(top: Dimensions.paddingSizeSmall),
      child: Row(children: [
        Expanded(
          child: CustomButton(
            color: errorColor.withValues(alpha: 0.10),
            onPressed: onCancelPressed,
            buttonText: parcel ? 'cancel_delivery'.tr : 'cancel_order'.tr,
            textColor: errorColor,
          ),
        ),
      ]),
    );
  }
}

class _SwitchToCodButton extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;
  final bool parcel;
  final double totalPrice;
  final double? maxCodOrderAmount;

  const _SwitchToCodButton({
    required this.orderController,
    required this.order,
    required this.parcel,
    required this.totalPrice,
    required this.maxCodOrderAmount,
  });

  bool _canSwitchToCashOnDelivery() {
    if (parcel) return true;
    return (maxCodOrderAmount != null && totalPrice < maxCodOrderAmount!) || maxCodOrderAmount == null || maxCodOrderAmount == 0;
  }

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      buttonText: 'switch_to_cod'.tr,
      margin: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      onPressed: () {
        Get.dialog(ConfirmationDialog(
          icon: Images.warning,
          description: 'are_you_sure_to_switch'.tr,
          onYesPressed: () {
            if (_canSwitchToCashOnDelivery()) {
              orderController.switchToCOD(order.id.toString());
            } else {
              if (Get.isDialogOpen!) Get.back();
              showCustomSnackBar('${'you_cant_order_more_then'.tr} ${PriceConverter.convertPrice(maxCodOrderAmount)} ${'in_cash_on_delivery'.tr}');
            }
          },
        ));
      },
    );
  }
}

class _CancelledOrderView extends StatelessWidget {
  const _CancelledOrderView();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 50,
      margin: const EdgeInsets.symmetric(vertical: Dimensions.paddingSizeSmall),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(width: 2, color: Theme.of(context).primaryColor),
        borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
      ),
      child: Text(
        'order_cancelled'.tr,
        style: robotoMedium.copyWith(color: Theme.of(context).primaryColor),
      ),
    );
  }
}

class _ReviewButton extends StatelessWidget {
  final OrderController orderController;
  final OrderModel order;

  const _ReviewButton({required this.orderController, required this.order});

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      buttonText: 'review'.tr,
      onPressed: () {
        if(order.moduleType == AppConstants.pharmacy) {
          _reviewPharmacyOrder(context);
          return;
        }
        if(order.orderType != 'parcel') {
          _reviewOrderItems(context);
          return;
        }
        // A bundle or BOGO line is unfolded into the items it delivered, each rated on its
        // own; both used to be skipped entirely, so nothing inside them could be reviewed.
        final List<OrderDetailsModel> orderDetailsList =
            ReviewableItemsHelper.from(orderController.orderDetails);

        Get.toNamed(RouteHelper.getReviewRoute(), arguments: RateReviewScreen(
          orderDetailsList: orderDetailsList,
          deliveryMan: order.deliveryMan,
          orderID: order.id,
          reviews: order.reviews,
        ));
      },
    );
  }

  // Each sheet can be skipped, so the order is reloaded once at the end for the button to reflect both.
  Future<void> _reviewPharmacyOrder(BuildContext context) async {
    final ReviewController reviewController = Get.find<ReviewController>();
    final String orderId = order.id.toString();

    if(!_ButtonVisibilityHelper.isStoreReviewed(order)) {
      await RateSheet.show(context,
        title: 'rate_the_pharmacy'.tr,
        heading: 'how_was_your_experience_with_this_pharmacy'.tr,
        subheading: 'your_feedback_helps_this_pharmacy_improve_its_service'.tr,
        image: order.store?.logoFullUrl ?? '', name: order.store?.name ?? '', subtitle: order.store?.address ?? '',
        onSubmit: (int rating, String comment) => reviewController.submitOrderReview(ReviewBodyModel(
          rating: rating.toString(), comment: comment, orderId: orderId, isStoreReview: true,
        )),
      );
    }

    if(context.mounted) {
      await _rateDeliveryMan(context);
    }
    orderController.trackOrder(orderId, null, true);
  }

  // Walking out of the item sheet ends the review; only finishing every item moves on to the deliveryman.
  Future<void> _reviewOrderItems(BuildContext context) async {
    final ReviewController reviewController = Get.find<ReviewController>();
    final List<OrderDetailsModel> items = ReviewableItemsHelper.unreviewed(orderController.orderDetails, order.reviews);
    bool itemsDone = items.isEmpty;

    if(!itemsDone) {
      await RateSheet.showItems(context,
        items: items.map((OrderDetailsModel item) => RateSubject(
          image: item.imageFullUrl ?? item.itemDetails?.imageFullUrl ?? '',
          name: item.itemDetails?.name ?? '',
          subtitle: PriceConverter.convertPrice(item.itemDetails?.price),
          onSubmit: (int rating, String comment) => reviewController.submitOrderReview(ReviewBodyModel(
            productId: item.itemDetails!.id.toString(), rating: rating.toString(), comment: comment, orderId: order.id.toString(),
          )),
        )).toList(),
        onCompleted: () => itemsDone = true,
      );
    }

    if(itemsDone && context.mounted) {
      await _rateDeliveryMan(context);
    }
    orderController.trackOrder(order.id.toString(), null, true);
  }

  Future<void> _rateDeliveryMan(BuildContext context) async {
    if(!_ButtonVisibilityHelper.isDeliveryManPending(order)) {
      return;
    }
    final DeliveryMan deliveryMan = order.deliveryMan!;
    await RateSheet.show(context,
      title: 'rate_your_deliveryman'.tr,
      heading: 'how_was_your_experience_with_this_deliveryman'.tr,
      subheading: 'your_feedback_helps_this_deliveryman_improve_their_service'.tr,
      image: deliveryMan.imageFullUrl ?? '', name: '${deliveryMan.fName ?? ''} ${deliveryMan.lName ?? ''}'.trim(),
      subtitle: deliveryMan.phone ?? '',
      onSubmit: (int rating, String comment) => Get.find<ReviewController>().submitDeliveryManReview(ReviewBodyModel(
        deliveryManId: deliveryMan.id.toString(), rating: rating.toString(), comment: comment, orderId: order.id.toString(),
      )),
    );
  }
}

class _ParcelReturnOtpDisplay extends StatelessWidget {
  final OrderModel order;

  const _ParcelReturnOtpDisplay({required this.order});

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(
        'parcel_returned_otp'.tr,
        style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeSmall),
      ),

      Container(
        decoration: BoxDecoration(
          color: Theme.of(context).disabledColor.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(Dimensions.radiusSmall),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: Dimensions.paddingSizeExtraSmall,
            vertical: 2,
          ),
          child: Text(
            order.parcelCancellation!.returnOtp.toString(),
            style: robotoBold.copyWith(fontSize: Dimensions.fontSizeLarge),
          ),
        ),
      ),
    ]);
  }
}

class _ParcelReturnSlider extends StatefulWidget {
  final OrderController orderController;
  final OrderModel order;
  final String? contactNumber;

  const _ParcelReturnSlider({
    required this.orderController,
    required this.order,
    required this.contactNumber,
  });

  @override
  State<_ParcelReturnSlider> createState() => _ParcelReturnSliderState();
}

class _ParcelReturnSliderState extends State<_ParcelReturnSlider> {
  static const double _sliderHeight = 60;
  static const double _sliderButtonSize = 50;
  static const double _sliderRadius = 10;
  static const double _sliderIconSize = 20.0;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width - (Dimensions.paddingSizeDefault * 2);
    return SliderButton(
      label: Text(
        'parcel_received'.tr,
        style: robotoMedium.copyWith(fontSize: Dimensions.fontSizeLarge, color: Theme.of(context).primaryColor),
      ),
      dismissThresholds: 0.5,
      dismissible: false,
      shimmer: true,
      width: width,
      height: _sliderHeight,
      buttonSize: _sliderButtonSize,
      radius: _sliderRadius,
      icon: Center(
        child: Icon(
          Get.find<LocalizationController>().isLtr ? Icons.double_arrow_sharp : Icons.keyboard_arrow_left,
          color: Theme.of(context).cardColor,
          size: _sliderIconSize,
        ),
      ),
      isLtr: Get.find<LocalizationController>().isLtr,
      boxShadow: const BoxShadow(blurRadius: 0),
      buttonColor: Theme.of(context).primaryColor,
      backgroundColor: Theme.of(context).disabledColor.withValues(alpha: 0.1),
      baseColor: Theme.of(context).primaryColor,
      action: () async {
        final isSuccess = await widget.orderController.submitParcelReturn(
          orderId: widget.order.id!,
          returnOtp: widget.order.parcelCancellation!.returnOtp!,
          contactNumber: widget.contactNumber,
        );

        if (mounted && isSuccess) {
          showCustomSnackBar('parcel_returned_successfully'.tr, isError: false);
        }
      },
    );
  }
}

class _ButtonVisibilityHelper {
  static bool shouldShowCancelButton(OrderModel order, OrderController orderController) {
    final isUserLoggedIn = Get.find<AuthController>().isLoggedIn();
    final hasGuestOrderDetails = orderController.orderDetails != null && orderController.orderDetails!.isNotEmpty && orderController.orderDetails![0].isGuest == 1;

    final canCancel = isUserLoggedIn || hasGuestOrderDetails;

    // A parent stays pending after its orders are confirmed, so the series says whether anything is left to cancel.
    if (order.isRepeatParent) {
      return canCancel && (orderController.orderDetails?.firstOrNull?.repeatLog?.canCancel ?? false);
    }

    return (order.orderStatus == 'pending' || order.orderStatus == 'failed') && canCancel;
  }

  static bool shouldShowParcelCancelButton(OrderModel order, OrderController orderController) {
    final isUserLoggedIn = Get.find<AuthController>().isLoggedIn();
    final isGuestLoggedIn = Get.find<AuthController>().isGuestLoggedIn();
    final hasGuestOrderDetails = orderController.orderDetails != null && orderController.orderDetails!.isNotEmpty && orderController.orderDetails![0].isGuest == 1;

    final canCancel = isUserLoggedIn || hasGuestOrderDetails;
    final cancellableStatuses = ['pending', 'accepted', 'confirmed', 'processing', 'handover', 'picked_up', 'failed'];

    if (isGuestLoggedIn) {
      return (order.orderStatus == 'pending' || order.orderStatus == 'failed') && canCancel;
    } else {
      return cancellableStatuses.contains(order.orderStatus) && canCancel;
    }
  }

  static bool shouldShowReviewButton(OrderModel order, OrderController orderController) {
    if (AuthHelper.isGuestLoggedIn()) return false;
    if (order.orderStatus != 'delivered') return false;
    // A repeat series is reviewed through each delivered child order, never through its root.
    if (order.isRepeatParent) return false;
    // Until the order says whether its deliveryman was reviewed, the store review alone decides.
    final bool pharmacy = order.moduleType == AppConstants.pharmacy;
    if (pharmacy && isStoreReviewed(order) && !isDeliveryManPending(order)) return false;
    final List<OrderDetailsModel> details = orderController.orderDetails!;
    if (details.isEmpty || details[0].itemCampaignId != null) return false;
    if (pharmacy) return _canReview(order.reviews, orderController);
    // An item left unrated, or a deliveryman not yet rated, keeps the button on.
    return ReviewableItemsHelper.unreviewed(details, order.reviews).isNotEmpty || isDeliveryManPending(order);
  }

  // The order says so itself; a missing flag reads as unknown, not as pending, so nothing is asked twice.
  static bool isDeliveryManPending(OrderModel order) => order.deliveryMan != null && order.isDmReviewed == false;

  // Until the order sends is_store_reviewed, the store review is the one in reviews that carries no item.
  static bool isStoreReviewed(OrderModel order) {
    return order.isStoreReviewed ?? order.reviews?.any((Reviews review) => review.itemId == null) ?? false;
  }

  static bool shouldShowParcelReviewButton(OrderModel order) {
    if (AuthHelper.isGuestLoggedIn()) return false;
    final canReview = order.orderStatus == 'delivered' || order.orderStatus == 'returned';
    if (!canReview) return false;
    return order.deliveryMan != null;
  }

  static bool _canReview(List<Reviews>? reviews, OrderController orderController) {
    if (AuthHelper.isLoggedIn()) {
      if (reviews != null && reviews.isNotEmpty) {
        for (int i = 0; i < orderController.orderDetails!.length; i++) {
          for (int j = 0; j < reviews.length; j++) {
            if (orderController.orderDetails![i].itemId == reviews[j].itemId) {
              return false;
            }
          }
        }
      }
    }
    return true;
  }

  static bool shouldShowSwitchToCodButton(OrderModel order, bool isCashOnDeliveryActive) {
    return order.orderStatus == 'pending' && order.paymentStatus == 'unpaid' && order.paymentMethod == 'digital_payment' && isCashOnDeliveryActive;
  }

  static bool shouldShowParcelReturnOtp(OrderModel order) {
    return order.orderStatus != 'returned' && order.parcelCancellation != null && order.parcelCancellation!.beforePickup == 0 && order.parcelCancellation!.returnOtp != null;
  }
}

// SUMMARY
// Body and bottom bar of the order details screen. Lays out the delivery status, a repeat order's dates and orders, addresses, notes,
// prescription, items, payment and billing summary, and renders the sticky
// bottom bar holding cancel, switch-to-COD, parcel return and review actions with their visibility rules.
