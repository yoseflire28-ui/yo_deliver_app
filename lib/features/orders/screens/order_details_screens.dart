part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 84 — ORDER DETAILS
// ═══════════════════════════════════════════════════════════════════════════════

class OrderDetailsScreen extends StatelessWidget {
  const OrderDetailsScreen({super.key, required this.order});
  final TrackedOrder order;

  void _openTimeline(BuildContext context) {
    Navigator.push(
      context,
      AppRoutes.feature(OrderStatusTimelineScreen(order: order)),
    );
  }

  void _openTracking(BuildContext context) {
    Widget screen;
    switch (order.orderType) {
      case OrderTypeOption.delivery:
        screen = OrderTrackingScreen(order: order);
        break;
      case OrderTypeOption.pickup:
        screen = PickupTrackingScreen(order: order);
        break;
      case OrderTypeOption.dineIn:
        screen = DineInTrackingScreen(order: order);
        break;
    }
    Navigator.push(context, AppRoutes.feature(screen));
  }

  void _openReorder(BuildContext context) {
    Navigator.push(context, AppRoutes.feature(ReorderScreen(order: order)));
  }

  void _openCancel(BuildContext context) {
    Navigator.push(context, AppRoutes.feature(CancelOrderScreen(order: order)));
  }

  void _contactRestaurant(BuildContext context) {
    Navigator.push(
      context,
      AppRoutes.feature(ContactRestaurantScreen(order: order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDelivery = order.orderType == OrderTypeOption.delivery;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          order.orderNumber,
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 17, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: OrdersService.instance,
        builder: (ctx, _) {
          // Keep live synced
          final liveOrder = OrdersService.instance.findOrderById(order.id) ?? order;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [

              // Status Summary Card
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        _OrderStatusBadge(status: liveOrder.status),
                        Text(
                          _formatFullDate(liveOrder.placedAt),
                          style: TextStyle(fontSize: 12, color: AppColors.secondaryText, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      liveOrder.status.subtitle,
                      style: TextStyle(fontSize: 13, color: AppColors.secondaryText, height: 1.4),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => _openTimeline(context),
                            icon: const Icon(Icons.timeline_rounded, size: 16, color: AppColors.ember),
                            label: const Text('View Timeline', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w800, fontSize: 12)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.ember, width: 1.2),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        ),
                        if (liveOrder.status.isActive) ...[
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _openTracking(context),
                              icon: const Icon(Icons.gps_fixed_rounded, size: 16),
                              label: const Text('Track Live', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.ember,
                                foregroundColor: AppColors.primaryTextColor,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 10),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Restaurant Info Card
              _CheckoutSectionCard(
                title: 'Restaurant',
                icon: Icons.storefront_rounded,
                trailing: TextButton.icon(
                  onPressed: () => _contactRestaurant(context),
                  icon: const Icon(Icons.call_rounded, size: 14, color: AppColors.ember),
                  label: const Text('Contact', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ember)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.restaurant_rounded, color: AppColors.ember),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            liveOrder.restaurant.name,
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.primaryText),
                          ),
                          Text(
                            liveOrder.restaurant.cuisine,
                            style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                          ),
                        ],
                      ),
                    ),
                    _OrderTypeChip(type: liveOrder.orderType),
                  ],
                ),
              ),

              // Delivery Address / Pickup Info / Table details
              if (isDelivery && liveOrder.deliveryAddress != null)
                _CheckoutSectionCard(
                  title: 'Delivery Address & PIN',
                  icon: Icons.location_on_rounded,
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.ember.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'PIN: ${liveOrder.deliveryPin}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ember,
                      ),
                    ),
                  ),
                  child: _SelectedAddressSummary(address: liveOrder.deliveryAddress!),
                )
              else if (liveOrder.orderType == OrderTypeOption.pickup)
                _CheckoutSectionCard(
                  title: 'Pickup Instructions',
                  icon: Icons.shopping_bag_rounded,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Pickup at: ${liveOrder.restaurant.name}',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryText),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        liveOrder.pickupTime ?? 'Ready within 20 mins of ordering',
                        style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                )
              else if (liveOrder.orderType == OrderTypeOption.dineIn)
                _CheckoutSectionCard(
                  title: 'Dine-in Table',
                  icon: Icons.table_restaurant_rounded,
                  child: Text(
                    liveOrder.tableNumber ?? 'Table 04 • Indoor Dining Hall',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: AppColors.primaryText),
                  ),
                ),

              // Itemized Food List
              _CheckoutSectionCard(
                title: 'Order Items (${liveOrder.itemCount})',
                icon: Icons.fastfood_rounded,
                child: Column(
                  children: [
                    ...liveOrder.items.map((item) => _OrderReviewItemRow(item: item)),
                  ],
                ),
              ),

              // Payment & Price Breakdown
              _CheckoutSectionCard(
                title: 'Payment & Price',
                icon: Icons.receipt_long_rounded,
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Payment Method', style: TextStyle(fontSize: 12, color: AppColors.secondaryText, fontWeight: FontWeight.w600)),
                        Row(
                          children: [
                            Icon(liveOrder.paymentMethod.icon, size: 14, color: AppColors.ember),
                            const SizedBox(width: 4),
                            Text(liveOrder.paymentMethod.label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ],
                    ),
                    const Divider(height: 18),
                    _PriceRow(label: 'Subtotal', value: '${liveOrder.subtotal} ETB'),
                    if (isDelivery)
                      _PriceRow(
                        label: 'Delivery Fee',
                        value: liveOrder.deliveryFee == 0 ? 'FREE' : '${liveOrder.deliveryFee} ETB',
                        isFree: liveOrder.deliveryFee == 0,
                      ),
                    _PriceRow(label: 'Service Fee', value: '${liveOrder.serviceFee} ETB'),
                    if (liveOrder.discount > 0)
                      _PriceRow(label: 'Discount', value: '-${liveOrder.discount} ETB', isDiscount: true),
                    const Divider(height: 18),
                    _PriceRow(label: 'Grand Total', value: '${liveOrder.total} ETB', isTotal: true),
                  ],
                ),
              ),

              // Cancellation Info if cancelled
              if (liveOrder.status.isCancelled && liveOrder.cancellationReason != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFEBEE),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFFFCDD2)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.info_outline_rounded, color: Color(0xFFC62828), size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Reason for Cancellation',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFFC62828)),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              liveOrder.cancellationReason!,
                              style: const TextStyle(fontSize: 12, color: Color(0xFFB71C1C)),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

              // Action Buttons
              if (liveOrder.isCancellable) ...[
                OutlinedButton(
                  onPressed: () => _openCancel(context),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.deepOrange, width: 1.2),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: const Text(
                    'Cancel Order',
                    style: TextStyle(color: AppColors.deepOrange, fontWeight: FontWeight.w800),
                  ),
                ),
                const SizedBox(height: 10),
              ],

              if (!liveOrder.status.isActive) ...[
                PrimaryButton(
                  label: 'Reorder All Items',
                  onPressed: () => _openReorder(context),
                ),
                const SizedBox(height: 10),
              ],
            ],
          );
        },
      ),
    );
  }

  String _formatFullDate(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} at ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 85 — ORDER STATUS TIMELINE
// ═══════════════════════════════════════════════════════════════════════════════

class OrderStatusTimelineScreen extends StatelessWidget {
  const OrderStatusTimelineScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Order Timeline',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: OrdersService.instance,
        builder: (ctx, _) {
          final liveOrder = OrdersService.instance.findOrderById(order.id) ?? order;
          final steps = liveOrder.statusSteps;
          final currentIdx = steps.indexOf(liveOrder.status);

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [

              // Order header summary
              Container(
                padding: const EdgeInsets.all(16),
                margin: const EdgeInsets.only(bottom: 20),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.ember.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.receipt_long_rounded, color: AppColors.ember),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            liveOrder.orderNumber,
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.primaryText),
                          ),
                          Text(
                            '${liveOrder.restaurant.name} • ${liveOrder.orderType.title}',
                            style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                          ),
                        ],
                      ),
                    ),
                    _OrderStatusBadge(status: liveOrder.status),
                  ],
                ),
              ),

              // Timeline Steps
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  children: List.generate(steps.length, (i) {
                    final step = steps[i];
                    final isPassed = currentIdx != -1 && i < currentIdx;
                    final isCurrent = currentIdx != -1 && i == currentIdx;
                    final isLast = i == steps.length - 1;

                    return _TimelineStepTile(
                      status: step,
                      isPassed: isPassed,
                      isCurrent: isCurrent,
                      isLast: isLast,
                      index: i + 1,
                    );
                  }),
                ),
              ),

            ],
          );
        },
      ),
    );
  }
}

class _TimelineStepTile extends StatelessWidget {
  const _TimelineStepTile({
    required this.status,
    required this.isPassed,
    required this.isCurrent,
    required this.isLast,
    required this.index,
  });

  final OrderStatus status;
  final bool isPassed;
  final bool isCurrent;
  final bool isLast;
  final int index;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step Circle & Vertical Line
          Column(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isPassed
                      ? const Color(0xFF2E7D32)
                      : isCurrent
                          ? AppColors.ember
                          : AppColors.background,
                  shape: BoxShape.circle,
                  border: isCurrent
                      ? Border.all(color: AppColors.ember.withValues(alpha: 0.35), width: 4)
                      : null,
                ),
                child: Center(
                  child: isPassed
                      ? Icon(Icons.check, size: 16, color: AppColors.primaryTextColor)
                      : Text(
                          '$index',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w900,
                            color: isCurrent ? AppColors.primaryTextColor : AppColors.secondaryText,
                          ),
                        ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 3,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: isPassed ? const Color(0xFF2E7D32) : AppColors.background,
                  ),
                ),
            ],
          ),
          const SizedBox(width: 16),

          // Content
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        status.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isCurrent ? FontWeight.w900 : FontWeight.w700,
                          color: isCurrent
                              ? AppColors.ember
                              : isPassed
                                  ? AppColors.primaryText
                                  : AppColors.secondaryText,
                        ),
                      ),
                      if (isCurrent) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.ember.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'CURRENT',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              color: AppColors.ember,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    status.subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
