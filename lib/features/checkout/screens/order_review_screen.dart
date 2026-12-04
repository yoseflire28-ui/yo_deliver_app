part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 78 — ORDER REVIEW
// ═══════════════════════════════════════════════════════════════════════════════

class OrderReviewScreen extends StatelessWidget {
  const OrderReviewScreen({super.key, this.paymentRef});
  final String? paymentRef;

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;
    final checkout = CheckoutService.instance;
    final orderType = cart.orderType;
    final isDelivery = orderType == OrderTypeOption.delivery;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Review Order',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            margin: const EdgeInsets.only(bottom: 16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd]),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                Icon(Icons.receipt_rounded, color: AppColors.primaryTextColor, size: 28),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Final Order Summary',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: AppColors.primaryTextColor),
                    ),
                    Text('${cart.itemCount} items · ${orderType.title}', style: const TextStyle(fontSize: 12, color: AppColors.lightText)),
                  ],
                ),
              ],
            ),
          ),
          // Restaurant
          if (cart.restaurant != null)
            _CheckoutSectionCard(
              title: 'Restaurant',
              icon: Icons.storefront_rounded,
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cart.restaurant!.name,
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.primaryText),
                        ),
                        Text(cart.restaurant!.cuisine, style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(color: AppColors.ember.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(
                      orderType.title,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.ember),
                    ),
                  ),
                ],
              ),
            ),
          // Delivery address
          if (isDelivery && checkout.selectedAddress != null)
            _CheckoutSectionCard(
              title: 'Delivery Address',
              icon: Icons.location_on_rounded,
              child: _SelectedAddressSummary(address: checkout.selectedAddress!),
            ),
          // Order items
          _CheckoutSectionCard(
            title: 'Items Ordered',
            icon: Icons.shopping_bag_rounded,
            child: Column(children: cart.items.map((item) => _OrderReviewItemRow(item: item)).toList()),
          ),
          // Payment method
          _CheckoutSectionCard(
            title: 'Payment Method',
            icon: checkout.paymentMethod.icon,
            child: Row(
              children: [
                Text(
                  checkout.paymentMethod.label,
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14, color: AppColors.primaryText),
                ),
                if (paymentRef != null) ...[
                  const Spacer(),
                  Text(
                    'Ref: $paymentRef',
                    style: TextStyle(fontSize: 11, color: AppColors.secondaryText, fontFamily: 'monospace'),
                  ),
                ],
              ],
            ),
          ),
          // Price breakdown
          _CheckoutSectionCard(
            title: 'Price Breakdown',
            icon: Icons.receipt_long_rounded,
            child: Column(
              children: [
                _PriceRow(label: 'Subtotal', value: '${cart.subtotal} ETB'),
                if (isDelivery) _PriceRow(label: 'Delivery Fee', value: cart.deliveryFee == 0 ? 'FREE' : '${cart.deliveryFee} ETB', isFree: cart.deliveryFee == 0 && cart.freeDelivery),
                _PriceRow(label: 'Service Fee', value: '${cart.serviceFee} ETB'),
                if (cart.couponDiscount > 0) _PriceRow(label: 'Coupon Discount', value: '-${cart.couponDiscount} ETB', isDiscount: true),
                const Divider(height: 20),
                _PriceRow(label: 'Grand Total', value: '${cart.total} ETB', isTotal: true),
              ],
            ),
          ),
          // Order instructions
          if (cart.orderInstructions.isNotEmpty)
            _CheckoutSectionCard(
              title: 'Order Instructions',
              icon: Icons.note_rounded,
              child: Text(cart.orderInstructions, style: TextStyle(fontSize: 13, color: AppColors.secondaryText, height: 1.4)),
            ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          boxShadow: [BoxShadow(color: AppColors.primaryText.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: Row(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Total',
                  style: TextStyle(fontSize: 11, color: AppColors.secondaryText, fontWeight: FontWeight.w600),
                ),
                Text(
                  '${cart.total} ETB',
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.ember),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: PrimaryButton(
                label: 'Place Order',
                onPressed: () =>
                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Order placement is unavailable until the Customer orders API is configured. No order was placed.'))),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderReviewItemRow extends StatelessWidget {
  const _OrderReviewItemRow({required this.item});
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.background, borderRadius: BorderRadius.circular(10)),
            child: Center(
              child: Text(
                '×${item.quantity}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: AppColors.ember),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.food.name,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryText),
                ),
                if (item.size != 'Regular') Text(item.size, style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                if (item.extraInjera || item.extraSauce || item.extraCheese)
                  Text([if (item.extraInjera) '+Injera', if (item.extraSauce) '+Sauce', if (item.extraCheese) '+Cheese'].join(', '), style: TextStyle(fontSize: 10, color: AppColors.secondaryText)),
              ],
            ),
          ),
          Text(
            '${item.lineTotal} ETB',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.primaryText),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 79 — PLACE ORDER (Loading)
// ═══════════════════════════════════════════════════════════════════════════════

class PlaceOrderScreen extends StatefulWidget {
  const PlaceOrderScreen({super.key, required this.paymentRef});
  final String paymentRef;

  @override
  State<PlaceOrderScreen> createState() => _PlaceOrderScreenState();
}

class _PlaceOrderScreenState extends State<PlaceOrderScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _scaleCtrl;
  late final Animation<double> _scaleAnim;
  String _statusMsg = 'Sending your order...';

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..repeat(reverse: true);
    _scaleAnim = Tween<double>(begin: 0.95, end: 1.05).animate(CurvedAnimation(parent: _scaleCtrl, curve: Curves.easeInOut));
    _placeOrder();
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final cart = CartService.instance;
    final checkout = CheckoutService.instance;

    if (cart.isEmpty || cart.restaurant == null) {
      if (!mounted) return;
      Navigator.pop(context);
      return;
    }

    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (!mounted) return;
    setState(() {
      _statusMsg = 'Confirming with restaurant...';
    });

    try {
      final order = await checkout.placeOrder(
        restaurant: cart.restaurant!,
        orderType: cart.orderType,
        paymentMethod: checkout.paymentMethod,
        address: checkout.selectedAddress,
        items: cart.items,
        subtotal: cart.subtotal,
        deliveryFee: cart.deliveryFee,
        serviceFee: cart.serviceFee,
        discount: cart.couponDiscount,
        total: cart.total,
        paymentRef: widget.paymentRef,
      );

      final trackedOrder = OrdersService.instance.addOrderFromCheckout(order);
      try {
        await NotificationsService.instance.addNotification(
          category: NotificationCategory.orders,
          title: 'Your order has been received',
          message: 'Your order at ${trackedOrder.restaurant.name} is being sent to the restaurant.',
          relatedOrderId: trackedOrder.id,
          relatedOrderNumber: trackedOrder.orderNumber,
          restaurantName: trackedOrder.restaurant.name,
        );
      } on Exception catch (error, stackTrace) {
        FlutterError.reportError(FlutterErrorDetails(exception: error, stack: stackTrace, library: 'notifications', context: ErrorDescription('while saving an order notification')));
      }
      if (trackedOrder.paymentMethod == PaymentMethod.telebirr) {
        try {
          await NotificationsService.instance.addNotification(
            category: NotificationCategory.payments,
            title: 'Payment successful',
            message: 'Your Telebirr payment for order ${trackedOrder.orderNumber} was confirmed.',
            relatedOrderId: trackedOrder.id,
            relatedOrderNumber: trackedOrder.orderNumber,
            restaurantName: trackedOrder.restaurant.name,
          );
        } on Exception catch (error, stackTrace) {
          FlutterError.reportError(FlutterErrorDetails(exception: error, stack: stackTrace, library: 'notifications', context: ErrorDescription('while saving a payment notification')));
        }
      }

      if (!mounted) return;
      setState(() {
        _statusMsg = 'Order placed! Redirecting...';
      });
      await Future<void>.delayed(const Duration(milliseconds: 400));

      // Clear cart
      cart.clearCart();

      if (!mounted) return;
      Navigator.pushReplacement(context, AppRoutes.feature(OrderSuccessScreen(order: order)));
    } catch (e) {
      if (!mounted) return;
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed to place order: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: _scaleAnim,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd]),
                  shape: BoxShape.circle,
                  boxShadow: [BoxShadow(color: AppColors.ember.withOpacity(0.4), blurRadius: 24, spreadRadius: 4)],
                ),
                child: Icon(Icons.delivery_dining_rounded, size: 60, color: AppColors.primaryTextColor),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              'Placing Your Order',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primaryText),
            ),
            const SizedBox(height: 10),
            Text(_statusMsg, style: TextStyle(fontSize: 14, color: AppColors.secondaryText)),
            const SizedBox(height: 20),
            SizedBox(
              width: 180,
              child: LinearProgressIndicator(valueColor: AlwaysStoppedAnimation<Color>(AppColors.ember), backgroundColor: AppColors.background, borderRadius: BorderRadius.all(Radius.circular(10))),
            ),
          ],
        ),
      ),
    );
  }
}
