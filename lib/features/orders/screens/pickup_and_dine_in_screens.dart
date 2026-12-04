part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 92 — PICKUP TRACKING
// ═══════════════════════════════════════════════════════════════════════════════

class PickupTrackingScreen extends StatelessWidget {
  const PickupTrackingScreen({super.key, required this.order});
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
          'Pickup Tracking',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: OrdersService.instance,
        builder: (ctx, _) {
          final liveOrder = OrdersService.instance.findOrderById(order.id) ?? order;
          final isReady = liveOrder.status == OrderStatus.readyForPickup;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [

              // Status Hero Card
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isReady
                        ? [const Color(0xFF2E7D32), const Color(0xFF1B5E20)]
                        : [AppColors.ember, AppColors.deepOrange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: (isReady ? const Color(0xFF2E7D32) : AppColors.ember).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isReady ? 'READY FOR COLLECTION' : 'PREPARING IN KITCHEN',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryTextColor,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        Text(
                          liveOrder.orderNumber,
                          style: TextStyle(fontSize: 11, color: AppColors.primaryTextColor, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isReady ? 'Your Food is Ready! 🛍️' : 'Food Being Packed',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.primaryTextColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      liveOrder.status.subtitle,
                      style: TextStyle(fontSize: 13, color: AppColors.primaryTextColor.withValues(alpha: 0.9)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Pickup Code Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Pickup Order Code',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.secondaryText),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '#${liveOrder.orderNumber.replaceAll('YO-2026-', 'PK-')}',
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ember,
                        letterSpacing: 2,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Show this code to the restaurant counter upon arrival',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Restaurant Location Card
              _CheckoutSectionCard(
                title: 'Pickup Location',
                icon: Icons.storefront_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      liveOrder.restaurant.name,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${liveOrder.restaurant.cuisine} • Hossana Town Center',
                      style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Distance: ${liveOrder.restaurant.distance} away',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ember),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Opening map directions to restaurant...')),
                              );
                            },
                            icon: const Icon(Icons.directions_rounded, size: 16, color: AppColors.ember),
                            label: const Text('Get Directions', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w800)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.ember, width: 1.2),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => Navigator.push(
                              context,
                              AppRoutes.feature(ContactRestaurantScreen(order: liveOrder)),
                            ),
                            icon: const Icon(Icons.phone_rounded, size: 16, color: AppColors.ember),
                            label: const Text('Call Store', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w800)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.ember, width: 1.2),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Items Ordered
              _CheckoutSectionCard(
                title: 'Order Items (${liveOrder.itemCount})',
                icon: Icons.fastfood_rounded,
                child: Column(
                  children: liveOrder.items.map((i) => _OrderReviewItemRow(item: i)).toList(),
                ),
              ),

              const SizedBox(height: 8),

              // "I Have Arrived" CTA
              PrimaryButton(
                label: 'I Have Arrived at Restaurant',
                onPressed: () {
                  OrdersService.instance.completeOrder(liveOrder.id);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Pickup completed! Thank you for picking up your order.'),
                      backgroundColor: Color(0xFF2E7D32),
                    ),
                  );
                  Navigator.pushReplacement(
                    context,
                    AppRoutes.feature(OrderCompletedScreen(order: liveOrder)),
                  );
                },
              ),
            ],
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 93 — DINE-IN TRACKING
// ═══════════════════════════════════════════════════════════════════════════════

class DineInTrackingScreen extends StatelessWidget {
  const DineInTrackingScreen({super.key, required this.order});
  final TrackedOrder order;

  void _callWaiter(BuildContext context, String request) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Notification sent to server: "$request" 🛎️'),
        backgroundColor: AppColors.dark,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Dine-in Tracking',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: OrdersService.instance,
        builder: (ctx, _) {
          final liveOrder = OrdersService.instance.findOrderById(order.id) ?? order;
          final isServed = liveOrder.status == OrderStatus.served;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [

              // Status Hero Card
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: isServed
                        ? [const Color(0xFF2E7D32), const Color(0xFF1B5E20)]
                        : [AppColors.ember, AppColors.deepOrange],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: [
                    BoxShadow(
                      color: (isServed ? const Color(0xFF2E7D32) : AppColors.ember).withValues(alpha: 0.35),
                      blurRadius: 16,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            isServed ? 'SERVED AT TABLE' : 'PREPARING IN KITCHEN',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryTextColor,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                        Text(
                          liveOrder.tableNumber ?? 'Table 04',
                          style: TextStyle(fontSize: 13, color: AppColors.primaryTextColor, fontWeight: FontWeight.w900),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      isServed ? 'Meal Served! 🍽️' : 'Food Being Prepared',
                      style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.primaryTextColor),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      liveOrder.status.subtitle,
                      style: TextStyle(fontSize: 13, color: AppColors.primaryTextColor.withValues(alpha: 0.9)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Table & Restaurant Details Card
              _CheckoutSectionCard(
                title: 'Table Information',
                icon: Icons.table_restaurant_rounded,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          liveOrder.restaurant.name,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.ember.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            liveOrder.tableNumber ?? 'Table 04',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ember),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Main Dining Hall (Indoor) • Ground Floor',
                      style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                    ),
                  ],
                ),
              ),

              // Waiter Service Call Card
              _CheckoutSectionCard(
                title: 'Table Service Assistance',
                icon: Icons.room_service_rounded,
                child: Column(
                  children: [
                    _serviceActionBtn(
                      context,
                      icon: Icons.waving_hand_rounded,
                      label: 'Call Waiter to Table',
                      onTap: () => _callWaiter(context, 'Customer calling waiter to Table 04'),
                    ),
                    const SizedBox(height: 8),
                    _serviceActionBtn(
                      context,
                      icon: Icons.local_drink_rounded,
                      label: 'Request Water / Extra Napkins',
                      onTap: () => _callWaiter(context, 'Extra water & napkins requested'),
                    ),
                    const SizedBox(height: 8),
                    _serviceActionBtn(
                      context,
                      icon: Icons.receipt_long_rounded,
                      label: 'Request Table Bill / Receipt',
                      onTap: () => _callWaiter(context, 'Bill requested for Table 04'),
                    ),
                  ],
                ),
              ),

              // Order Items
              _CheckoutSectionCard(
                title: 'Items Being Prepared',
                icon: Icons.restaurant_menu_rounded,
                child: Column(
                  children: liveOrder.items.map((i) => _OrderReviewItemRow(item: i)).toList(),
                ),
              ),
              const SizedBox(height: 8),

            ],
          );
        },
      ),
    );
  }

  Widget _serviceActionBtn(BuildContext context, {required IconData icon, required String label, required VoidCallback onTap}) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: ListTile(
        leading: Icon(icon, color: AppColors.ember, size: 22),
        title: Text(label, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800)),
        trailing: Icon(Icons.chevron_right_rounded, color: AppColors.secondaryText, size: 20),
        onTap: onTap,
      ),
    );
  }
}
