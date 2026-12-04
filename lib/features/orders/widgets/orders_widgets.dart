part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ORDERS SHARED WIDGETS — Phase 8
// ═══════════════════════════════════════════════════════════════════════════════

class _OrderStatusBadge extends StatelessWidget {
  const _OrderStatusBadge({required this.status});
  final OrderStatus status;

  @override
  Widget build(BuildContext context) {
    Color bg;
    Color fg;
    IconData icon;

    switch (status) {
      case OrderStatus.placed:
      case OrderStatus.confirmed:
        bg = AppColors.lightOrange.withValues(alpha: 0.18);
        fg = AppColors.deepOrange;
        icon = Icons.receipt_rounded;
        break;
      case OrderStatus.preparing:
        bg = AppColors.ember.withValues(alpha: 0.15);
        fg = AppColors.ember;
        icon = Icons.soup_kitchen_rounded;
        break;
      case OrderStatus.riderAssigned:
      case OrderStatus.pickedUp:
      case OrderStatus.onTheWay:
        bg = AppColors.ember.withValues(alpha: 0.2);
        fg = AppColors.ember;
        icon = Icons.delivery_dining_rounded;
        break;
      case OrderStatus.readyForPickup:
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        icon = Icons.shopping_bag_rounded;
        break;
      case OrderStatus.readyToServe:
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        icon = Icons.table_restaurant_rounded;
        break;
      case OrderStatus.delivered:
      case OrderStatus.served:
        bg = const Color(0xFFE8F5E9);
        fg = const Color(0xFF2E7D32);
        icon = Icons.check_circle_rounded;
        break;
      case OrderStatus.cancelled:
        bg = const Color(0xFFFFEBEE);
        fg = const Color(0xFFC62828);
        icon = Icons.cancel_rounded;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: fg.withValues(alpha: 0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: fg),
          const SizedBox(width: 5),
          Text(
            status.title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderTypeChip extends StatelessWidget {
  const _OrderTypeChip({required this.type});
  final OrderTypeOption type;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(type.icon, size: 13, color: AppColors.secondaryText),
          const SizedBox(width: 4),
          Text(
            type.title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.secondaryText,
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderCard extends StatelessWidget {
  const _OrderCard({
    required this.order,
    required this.onTap,
    this.onTrack,
    this.onReorder,
  });

  final TrackedOrder order;
  final VoidCallback onTap;
  final VoidCallback? onTrack;
  final VoidCallback? onReorder;

  @override
  Widget build(BuildContext context) {
    final isActive = order.status.isActive;

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        border: isActive
            ? Border.all(color: AppColors.ember.withValues(alpha: 0.4), width: 1.5)
            : Border.all(color: AppColors.background, width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0x0C000000),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header row: Restaurant + Status
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.background,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.restaurant_rounded,
                        color: AppColors.ember,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            order.restaurant.name,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              _OrderTypeChip(type: order.orderType),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  order.orderNumber,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.secondaryText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    _OrderStatusBadge(status: order.status),
                  ],
                ),
                const SizedBox(height: 14),

                // Items summary
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.background.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.fastfood_rounded, size: 14, color: AppColors.secondaryText),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          order.items.map((i) => '${i.quantity}× ${i.food.name}').join(', '),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ),
                      Text(
                        '${order.total} ETB',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ember,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Footer row: Timestamp & Action button
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _formatDate(order.placedAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.secondaryText,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isActive && onTrack != null)
                          ElevatedButton.icon(
                            onPressed: onTrack,
                            icon: const Icon(Icons.gps_fixed_rounded, size: 14),
                            label: const Text('Track Order'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.ember,
                              foregroundColor: AppColors.primaryTextColor,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          )
                        else if (!isActive && onReorder != null)
                          OutlinedButton.icon(
                            onPressed: onReorder,
                            icon: const Icon(Icons.replay_rounded, size: 14, color: AppColors.ember),
                            label: const Text('Reorder', style: TextStyle(color: AppColors.ember)),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.ember, width: 1.2),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                            ),
                          ),
                        const SizedBox(width: 8),
                        Icon(Icons.chevron_right_rounded, color: AppColors.secondaryText, size: 20),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes} mins ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}

class _RiderCard extends StatelessWidget {
  const _RiderCard({
    required this.rider,
    required this.onCall,
    required this.onMessage,
    this.onViewProfile,
  });

  final RiderProfile rider;
  final VoidCallback onCall;
  final VoidCallback onMessage;
  final VoidCallback? onViewProfile;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Row(
        children: [
          // Rider Avatar
          GestureDetector(
            onTap: onViewProfile,
            child: Stack(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.ember.withValues(alpha: 0.15),
                  backgroundImage: rider.photoUrl.isNotEmpty
                      ? NetworkImage(rider.photoUrl)
                      : null,
                  child: rider.photoUrl.isEmpty
                      ? const Icon(Icons.person_rounded, size: 32, color: AppColors.ember)
                      : null,
                ),
                Positioned(
                  bottom: 0,
                  right: 0,
                  child: Container(
                    padding: const EdgeInsets.all(2),
                    decoration: const BoxDecoration(
                      color: Color(0xFF2E7D32),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(Icons.check, size: 10, color: AppColors.primaryTextColor),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: GestureDetector(
              onTap: onViewProfile,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          rider.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryText,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                        decoration: BoxDecoration(
                          color: AppColors.rating.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.star_rounded, size: 11, color: AppColors.rating),
                            const SizedBox(width: 2),
                            Text(
                              '${rider.rating}',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primaryText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    rider.vehicle,
                    style: TextStyle(fontSize: 11, color: AppColors.secondaryText),
                  ),
                  Text(
                    rider.plateNumber,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Call & Message actions
          IconButton(
            onPressed: onMessage,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.background,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: AppColors.ember),
            ),
          ),
          IconButton(
            onPressed: onCall,
            icon: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.ember,
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.phone_rounded, size: 18, color: AppColors.primaryTextColor),
            ),
          ),
        ],
      ),
    );
  }
}

class _InteractiveMapPreview extends StatelessWidget {
  const _InteractiveMapPreview({
    required this.riderLat,
    required this.riderLng,
    required this.restaurantName,
    required this.destinationName,
    this.height = 200,
    this.onTapMap,
  });

  final double riderLat;
  final double riderLng;
  final String restaurantName;
  final String destinationName;
  final double height;
  final VoidCallback? onTapMap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTapMap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              CustomPaint(
                painter: _DeliveryRoutePainter(
                  riderLat: riderLat,
                  riderLng: riderLng,
                ),
                size: Size.infinite,
              ),
              // Restaurant marker
              Positioned(
                top: 28,
                left: 36,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: AppColors.deepOrange,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.storefront_rounded, size: 16, color: AppColors.primaryTextColor),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.dark.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        restaurantName,
                        style: TextStyle(fontSize: 9, color: AppColors.primaryTextColor, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              // Customer Destination marker
              Positioned(
                bottom: 28,
                right: 36,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Color(0xFF2E7D32),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.home_rounded, size: 16, color: AppColors.primaryTextColor),
                    ),
                    const SizedBox(height: 2),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: AppColors.dark.withValues(alpha: 0.8),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        destinationName,
                        style: TextStyle(fontSize: 9, color: AppColors.primaryTextColor, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
              ),
              // Live Rider scooter marker
              Center(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.ember,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.ember.withValues(alpha: 0.5),
                        blurRadius: 16,
                        spreadRadius: 4,
                      ),
                    ],
                  ),
                  child: Icon(Icons.delivery_dining_rounded, size: 22, color: AppColors.primaryTextColor),
                ),
              ),
              // Tap to expand overlay
              if (onTapMap != null)
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.dark.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.fullscreen_rounded, size: 12, color: AppColors.primaryTextColor),
                        SizedBox(width: 4),
                        Text(
                          'Tap for full map',
                          style: TextStyle(fontSize: 10, color: AppColors.primaryTextColor, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeliveryRoutePainter extends CustomPainter {
  const _DeliveryRoutePainter({required this.riderLat, required this.riderLng});
  final double riderLat;
  final double riderLng;

  @override
  void paint(Canvas canvas, Size size) {
    // Map ground
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF1E2822));

    // Roads
    final roadPaint = Paint()
      ..color = const Color(0xFF2E3D34)
      ..strokeWidth = 6;
    final minorRoadPaint = Paint()
      ..color = const Color(0xFF27342C)
      ..strokeWidth = 2;

    for (double i = 0.1; i < 1.0; i += 0.2) {
      final p = (i > 0.4 && i < 0.6) ? roadPaint : minorRoadPaint;
      canvas.drawLine(Offset(0, size.height * i), Offset(size.width, size.height * i), p);
      canvas.drawLine(Offset(size.width * i, 0), Offset(size.width * i, size.height), p);
    }

    // Curved delivery route
    final path = Path();
    path.moveTo(size.width * 0.18, size.height * 0.22);
    path.cubicTo(
      size.width * 0.35,
      size.height * 0.22,
      size.width * 0.40,
      size.height * 0.50,
      size.width * 0.50,
      size.height * 0.50,
    );
    path.cubicTo(
      size.width * 0.60,
      size.height * 0.50,
      size.width * 0.70,
      size.height * 0.78,
      size.width * 0.82,
      size.height * 0.78,
    );

    // Route shadow / halo
    final routeGlow = Paint()
      ..color = AppColors.ember.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8;
    canvas.drawPath(path, routeGlow);

    // Dashed route line
    final routePaint = Paint()
      ..color = AppColors.ember
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.5;
    canvas.drawPath(path, routePaint);
  }

  @override
  bool shouldRepaint(_DeliveryRoutePainter old) =>
      old.riderLat != riderLat || old.riderLng != riderLng;
}
