part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 80 — ORDER SUCCESS
// ═══════════════════════════════════════════════════════════════════════════════

class OrderSuccessScreen extends StatefulWidget {
  const OrderSuccessScreen({super.key, required this.order});
  final MockOrder order;

  @override
  State<OrderSuccessScreen> createState() => _OrderSuccessScreenState();
}

class _OrderSuccessScreenState extends State<OrderSuccessScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;
  late final Animation<double> _fadeIn;
  late final Animation<double> _scaleIn;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fadeIn = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scaleIn = Tween<double>(begin: 0.7, end: 1.0).animate(CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut));
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;
    final isDelivery = order.orderType == OrderTypeOption.delivery;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
          children: [
            // Success animation
            FadeTransition(
              opacity: _fadeIn,
              child: ScaleTransition(
                scale: _scaleIn,
                child: Column(
                  children: [
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)]),
                        shape: BoxShape.circle,
                        boxShadow: [BoxShadow(color: const Color(0xFF4CAF50).withOpacity(0.4), blurRadius: 24, spreadRadius: 4)],
                      ),
                      child: Icon(Icons.check_rounded, size: 68, color: AppColors.primaryTextColor),
                    ),
                    const SizedBox(height: 20),
                    Text('Order Placed! 🎉', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.primaryText)),
                    const SizedBox(height: 8),
                    Text(
                      'Your order has been confirmed and is being prepared.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: AppColors.secondaryText, height: 1.4),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
            // Order number card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd]),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                children: [
                  const Text('Order Number', style: TextStyle(color: AppColors.lightText, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Text(
                    order.orderNumber,
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.primaryTextColor, letterSpacing: 2),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 1,
                    color: AppColors.cardSurface.withOpacity(0.3),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _OrderInfoChip(icon: order.orderType.icon, label: order.orderType.title),
                      _OrderInfoChip(icon: Icons.payments_rounded, label: order.paymentMethod.label),
                      _OrderInfoChip(
                        icon: Icons.schedule_rounded,
                        label: isDelivery ? '~${order.estimatedMinutes} min' : '~${order.estimatedMinutes} min',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            // Order details card
            _CheckoutSectionCard(
              title: 'Order Details',
              icon: Icons.info_outline_rounded,
              child: Column(
                children: [
                  _SuccessDetailRow(label: 'Restaurant', value: order.restaurant.name),
                  _SuccessDetailRow(label: 'Order Type', value: order.orderType.title),
                  _SuccessDetailRow(label: 'Payment', value: order.paymentMethod.label),
                  if (order.paymentRef.isNotEmpty)
                    _SuccessDetailRow(label: 'Payment Ref', value: order.paymentRef),
                  _SuccessDetailRow(label: 'Items', value: '${order.items.length} items'),
                  _SuccessDetailRow(label: 'Total Paid', value: '${order.total} ETB', isHighlight: true),
                  if (isDelivery && order.address != null)
                    _SuccessDetailRow(label: 'Deliver To', value: '${order.address!.label} · ${order.address!.area}'),
                ],
              ),
            ),
            // Estimated time
            if (isDelivery)
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.ember.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.ember.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: AppColors.ember, borderRadius: BorderRadius.circular(10)),
                      child: Icon(Icons.delivery_dining_rounded, color: AppColors.primaryTextColor, size: 24),
                    ),
                    const SizedBox(width: 14),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Estimated Delivery Time', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondaryText)),
                        Text(
                          '${order.estimatedMinutes}–${order.estimatedMinutes + 10} minutes',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            // Track order
            OutlinedButton.icon(
              onPressed: () {
                final match = OrdersService.instance.findOrderById(order.orderNumber);
                if (match != null) {
                  Navigator.push(
                    context,
                    AppRoutes.feature(OrderTrackingScreen(order: match)),
                  );
                } else {
                  _selectMainTabFromInnerFlow(context, 2);
                }
              },
              icon: const Icon(Icons.gps_fixed_rounded, color: AppColors.ember, size: 18),
              label: const Text('Track Order', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w700)),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.ember, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                minimumSize: const Size(double.infinity, 52),
              ),
            ),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Back to Home',
              onPressed: () => _selectMainTabFromInnerFlow(context, 0),
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                final match = OrdersService.instance.findOrderById(order.orderNumber);
                if (match != null) {
                  Navigator.push(
                    context,
                    AppRoutes.feature(OrderDetailsScreen(order: match)),
                  );
                } else {
                  _selectMainTabFromInnerFlow(context, 2);
                }
              },
              child: Text('View Order Details', style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w700)),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderInfoChip extends StatelessWidget {
  const _OrderInfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.lightText, size: 20),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.lightText)),
      ],
    );
  }
}

class _SuccessDetailRow extends StatelessWidget {
  const _SuccessDetailRow({required this.label, required this.value, this.isHighlight = false});
  final String label;
  final String value;
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label, style: TextStyle(fontSize: 12, color: AppColors.secondaryText, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: isHighlight ? 14 : 12,
                fontWeight: isHighlight ? FontWeight.w900 : FontWeight.w700,
                color: isHighlight ? AppColors.ember : AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
