part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 86 — ORDER TRACKING (MAIN LIVE TRACKING SCREEN)
// ═══════════════════════════════════════════════════════════════════════════════

class OrderTrackingScreen extends StatelessWidget {
  const OrderTrackingScreen({super.key, required this.order});
  final TrackedOrder order;

  void _openFullMap(BuildContext context, TrackedOrder ord) {
    Navigator.push(
      context,
      AppRoutes.feature(DeliveryMapScreen(order: ord)),
    );
  }

  void _openRiderDetails(BuildContext context, TrackedOrder ord) {
    Navigator.push(
      context,
      AppRoutes.feature(RiderDetailsScreen(order: ord)),
    );
  }

  void _openContactRider(BuildContext context, TrackedOrder ord, {bool call = false}) {
    Navigator.push(
      context,
      AppRoutes.feature(ContactRiderScreen(order: ord, autoDial: call)),
    );
  }

  void _openDeliveryPin(BuildContext context, TrackedOrder ord) {
    Navigator.push(
      context,
      AppRoutes.feature(DeliveryPinScreen(order: ord)),
    );
  }

  void _openContactRestaurant(BuildContext context, TrackedOrder ord) {
    Navigator.push(
      context,
      AppRoutes.feature(ContactRestaurantScreen(order: ord)),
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
          'Live Tracking',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: OrdersService.instance,
        builder: (ctx, _) {
          final liveOrder = OrdersService.instance.findOrderById(order.id) ?? order;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
            children: [

              // ETA & Status Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.ember.withValues(alpha: 0.35),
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
                        const Text(
                          'ESTIMATED ARRIVAL',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                            color: AppColors.lightText,
                            letterSpacing: 0.8,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            liveOrder.orderNumber,
                            style: TextStyle(fontSize: 11, color: AppColors.primaryTextColor, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      liveOrder.status == OrderStatus.delivered
                          ? 'Delivered 🎉'
                          : '${liveOrder.estimatedArrivalMinutes} Minutes',
                      style: TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      liveOrder.status.subtitle,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.primaryTextColor.withValues(alpha: 0.9),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Progress bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: LinearProgressIndicator(
                        value: _calculateProgress(liveOrder),
                        backgroundColor: AppColors.cardSurface.withValues(alpha: 0.25),
                        valueColor: const AlwaysStoppedAnimation<Color>(AppColors.pureWhite),
                        minHeight: 6,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Interactive Map Preview Card
              _CheckoutSectionCard(
                title: 'Live Delivery Route',
                icon: Icons.map_rounded,
                trailing: TextButton(
                  onPressed: () => _openFullMap(context, liveOrder),
                  child: const Text(
                    'Full Map',
                    style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ember, fontSize: 12),
                  ),
                ),
                child: _InteractiveMapPreview(
                  riderLat: liveOrder.riderLatitude,
                  riderLng: liveOrder.riderLongitude,
                  restaurantName: liveOrder.restaurant.name,
                  destinationName: liveOrder.deliveryAddress?.label ?? 'Delivery Address',
                  height: 190,
                  onTapMap: () => _openFullMap(context, liveOrder),
                ),
              ),

              // Rider Profile & Contact
              _CheckoutSectionCard(
                title: 'Your Delivery Partner',
                icon: Icons.delivery_dining_rounded,
                trailing: TextButton(
                  onPressed: () => _openRiderDetails(context, liveOrder),
                  child: const Text('View Profile', style: TextStyle(fontWeight: FontWeight.w800, color: AppColors.ember, fontSize: 12)),
                ),
                child: _RiderCard(
                  rider: liveOrder.rider,
                  onCall: () => _openContactRider(context, liveOrder, call: true),
                  onMessage: () => _openContactRider(context, liveOrder, call: false),
                  onViewProfile: () => _openRiderDetails(context, liveOrder),
                ),
              ),

              // Secure Delivery PIN Card
              GestureDetector(
                onTap: () => _openDeliveryPin(context, liveOrder),
                child: Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.ember.withValues(alpha: 0.35), width: 1.5),
                    boxShadow: const [
                      BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: AppColors.ember.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.pin_rounded, color: AppColors.ember, size: 24),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Delivery Handover PIN',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Share this 4-digit code with your rider',
                              style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          liveOrder.deliveryPin,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 3,
                            color: AppColors.ember,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Restaurant & Order Details Shortcut
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => _openContactRestaurant(context, liveOrder),
                      icon: const Icon(Icons.storefront_rounded, size: 16, color: AppColors.ember),
                      label: const Text('Restaurant', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w800, fontSize: 12)),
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
                        AppRoutes.feature(OrderDetailsScreen(order: liveOrder)),
                      ),
                      icon: const Icon(Icons.receipt_rounded, size: 16, color: AppColors.ember),
                      label: const Text('Order Info', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w800, fontSize: 12)),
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
          );
        },
      ),
    );
  }

  double _calculateProgress(TrackedOrder ord) {
    final steps = ord.statusSteps;
    final idx = steps.indexOf(ord.status);
    if (idx == -1) return 0.2;
    return ((idx + 1) / steps.length).clamp(0.1, 1.0);
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 87 — DELIVERY MAP (FULL SCREEN INTERACTIVE MAP)
// ═══════════════════════════════════════════════════════════════════════════════

class DeliveryMapScreen extends StatelessWidget {
  const DeliveryMapScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  Widget build(BuildContext context) {
    final service = OrdersService.instance;

    return Scaffold(
      backgroundColor: const Color(0xFF1E2822),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Container(
          margin: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.dark.withValues(alpha: 0.75),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(Icons.arrow_back, color: AppColors.primaryTextColor, size: 20),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.dark.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '${order.estimatedArrivalMinutes} mins to delivery',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: AppColors.primaryTextColor),
          ),
        ),
        centerTitle: true,
      ),
      extendBodyBehindAppBar: true,
      body: ListenableBuilder(
        listenable: service,
        builder: (ctx, _) {
          final liveOrder = service.findOrderById(order.id) ?? order;

          return Stack(
            children: [
              // Full Screen Map Canvas
              Positioned.fill(
                child: CustomPaint(
                  painter: _DeliveryRoutePainter(
                    riderLat: liveOrder.riderLatitude,
                    riderLng: liveOrder.riderLongitude,
                  ),
                ),
              ),

              // Restaurant Pin
              Positioned(
                top: 140,
                left: 50,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: AppColors.deepOrange,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.storefront_rounded, size: 20, color: AppColors.primaryTextColor),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.dark.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        liveOrder.restaurant.name,
                        style: TextStyle(fontSize: 10, color: AppColors.primaryTextColor, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),

              // Destination Pin
              Positioned(
                bottom: 240,
                right: 60,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: const BoxDecoration(
                        color: Color(0xFF2E7D32),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.home_rounded, size: 20, color: AppColors.primaryTextColor),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.dark.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        liveOrder.deliveryAddress?.label ?? 'Your Location',
                        style: TextStyle(fontSize: 10, color: AppColors.primaryTextColor, fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),

              // Live Rider Scooter Marker with pulse halo
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.ember,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.ember.withValues(alpha: 0.6),
                            blurRadius: 24,
                            spreadRadius: 6,
                          ),
                        ],
                      ),
                      child: Icon(Icons.delivery_dining_rounded, size: 30, color: AppColors.primaryTextColor),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.dark.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        liveOrder.rider.name,
                        style: TextStyle(fontSize: 11, color: AppColors.primaryTextColor, fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom Sheet Card
              Positioned(
                left: 16,
                right: 16,
                bottom: 24,
                child: Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: const [
                      BoxShadow(color: Color(0x30000000), blurRadius: 20, offset: Offset(0, 4)),
                    ],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 22,
                            backgroundColor: AppColors.ember.withValues(alpha: 0.15),
                            child: const Icon(Icons.person_rounded, size: 28, color: AppColors.ember),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  liveOrder.rider.name,
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                                ),
                                Text(
                                  liveOrder.rider.vehicle,
                                  style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: AppColors.background,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              children: [
                                Text('PIN', style: TextStyle(fontSize: 9, color: AppColors.secondaryText, fontWeight: FontWeight.w700)),
                                Text(
                                  liveOrder.deliveryPin,
                                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.ember),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                AppRoutes.feature(ContactRiderScreen(order: liveOrder, autoDial: false)),
                              ),
                              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16, color: AppColors.ember),
                              label: const Text('Message', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w800, fontSize: 12)),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.ember, width: 1.2),
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                AppRoutes.feature(ContactRiderScreen(order: liveOrder, autoDial: true)),
                              ),
                              icon: const Icon(Icons.phone_rounded, size: 16),
                              label: const Text('Call Rider', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12)),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.ember,
                                foregroundColor: AppColors.primaryTextColor,
                                elevation: 0,
                                padding: const EdgeInsets.symmetric(vertical: 11),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 88 — RIDER DETAILS
// ═══════════════════════════════════════════════════════════════════════════════

class RiderDetailsScreen extends StatelessWidget {
  const RiderDetailsScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  Widget build(BuildContext context) {
    final rider = order.rider;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Rider Profile',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [

          // Rider Profile Card
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
              ],
            ),
            child: Column(
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    CircleAvatar(
                      radius: 46,
                      backgroundColor: AppColors.ember.withValues(alpha: 0.15),
                      backgroundImage: rider.photoUrl.isNotEmpty
                          ? NetworkImage(rider.photoUrl)
                          : null,
                      child: rider.photoUrl.isEmpty
                          ? const Icon(Icons.person_rounded, size: 54, color: AppColors.ember)
                          : null,
                    ),
                    Positioned(
                      bottom: 0,
                      right: 4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Color(0xFF2E7D32),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(Icons.check, size: 14, color: AppColors.primaryTextColor),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  rider.name,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                ),
                const SizedBox(height: 4),
                Text(
                  'Verified YO Deliver Courier • Hossana',
                  style: TextStyle(fontSize: 12, color: AppColors.secondaryText, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 16),

                // Stats row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _riderStat('Rating', '${rider.rating} ★', AppColors.rating),
                    _riderStat('Deliveries', '${rider.deliveriesCount}+', AppColors.ember),
                    _riderStat('On-Time', '99%', const Color(0xFF2E7D32)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Vehicle Info
          _CheckoutSectionCard(
            title: 'Vehicle & Equipment',
            icon: Icons.two_wheeler_rounded,
            child: Column(
              children: [
                _vehicleRow('Vehicle Model', rider.vehicle),
                _vehicleRow('License Plate', rider.plateNumber),
                _vehicleRow('Thermal Delivery Bag', 'Certified Insulated Bag'),
                _vehicleRow('Payment Handling', 'Telebirr & Exact Cash Ready'),
              ],
            ),
          ),

          // Compliments Badges
          _CheckoutSectionCard(
            title: 'Customer Compliments',
            icon: Icons.thumb_up_rounded,
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: const [
                _ComplimentChip(icon: Icons.flash_on_rounded, label: 'Super Fast'),
                _ComplimentChip(icon: Icons.sentiment_very_satisfied_rounded, label: 'Courteous & Friendly'),
                _ComplimentChip(icon: Icons.takeout_dining_rounded, label: 'Careful with Soup'),
                _ComplimentChip(icon: Icons.shield_rounded, label: 'Safe Driver'),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Direct Actions
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    AppRoutes.feature(ContactRiderScreen(order: order, autoDial: false)),
                  ),
                  icon: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppColors.ember),
                  label: const Text('Send Message', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w800)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.ember, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => Navigator.push(
                    context,
                    AppRoutes.feature(ContactRiderScreen(order: order, autoDial: true)),
                  ),
                  icon: const Icon(Icons.phone_rounded, size: 18),
                  label: const Text('Call Rider', style: TextStyle(fontWeight: FontWeight.w800)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.ember,
                    foregroundColor: AppColors.primaryTextColor,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _riderStat(String label, String value, Color color) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: color),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.secondaryText),
        ),
      ],
    );
  }

  Widget _vehicleRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.secondaryText, fontWeight: FontWeight.w600)),
          Text(value, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.primaryText)),
        ],
      ),
    );
  }
}

class _ComplimentChip extends StatelessWidget {
  const _ComplimentChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: AppColors.ember),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.primaryText),
          ),
        ],
      ),
    );
  }
}
