part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 66 — CHECKOUT MAIN SCREEN
// ═══════════════════════════════════════════════════════════════════════════════

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _cart = CartService.instance;
  final _checkout = CheckoutService.instance;

  @override
  void initState() {
    super.initState();
    _cart.addListener(_rebuild);
    _checkout.addListener(_rebuild);
    // Sync order type defaults
    _syncDefaultPaymentMethod();
  }

  @override
  void dispose() {
    _cart.removeListener(_rebuild);
    _checkout.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() { if (mounted) setState(() {}); }

  void _syncDefaultPaymentMethod() {
    final type = _cart.orderType;
    final available = _checkout.availablePaymentMethods(type);
    if (!available.contains(_checkout.paymentMethod)) {
      _checkout.setPaymentMethod(available.first);
    }
  }

  void _openAddressSelection() {
    Navigator.push(
      context,
      AppRoutes.feature(const SelectDeliveryAddressScreen()),
    );
  }

  void _continueToPayment() {
    if (_cart.isEmpty) return;
    if (_cart.orderType == OrderTypeOption.delivery &&
        _checkout.selectedAddress == null) {
      _openAddressSelection();
      return;
    }
    Navigator.push(
      context,
      AppRoutes.feature(const PaymentMethodScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final orderType = _cart.orderType;
    final isDelivery = orderType == OrderTypeOption.delivery;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text('Checkout', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          // Order type banner
          _OrderTypeBanner(orderType: orderType),
          const SizedBox(height: 16),

          // Delivery address section (only for delivery)
          if (isDelivery) ...[
            _CheckoutSectionCard(
              title: 'Delivery Address',
              icon: Icons.location_on_rounded,
              trailing: TextButton(
                onPressed: _openAddressSelection,
                child: const Text('Change', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w700)),
              ),
              child: _checkout.selectedAddress != null
                  ? _SelectedAddressSummary(address: _checkout.selectedAddress!)
                  : _NoAddressPrompt(onAdd: _openAddressSelection),
            ),
          ],

          // Cart items section
          _CheckoutSectionCard(
            title: 'Your Order (${_cart.itemCount} items)',
            icon: Icons.shopping_bag_rounded,
            child: Column(
              children: [
                ..._cart.items.map((item) => _CheckoutItemRow(item: item)),
              ],
            ),
          ),

          // Restaurant & order info
          if (_cart.restaurant != null)
            _CheckoutSectionCard(
              title: 'Restaurant',
              icon: Icons.storefront_rounded,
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
                          _cart.restaurant!.name,
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.primaryText),
                        ),
                        Text(
                          _cart.restaurant!.cuisine,
                          style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: AppColors.ember.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      orderType.title,
                      style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.ember),
                    ),
                  ),
                ],
              ),
            ),

          // Price summary
          _CheckoutSectionCard(
            title: 'Price Summary',
            icon: Icons.receipt_long_rounded,
            child: Column(
              children: [
                _PriceRow(label: 'Subtotal', value: '${_cart.subtotal} ETB'),
                if (isDelivery)
                  _PriceRow(
                    label: 'Delivery Fee',
                    value: _cart.deliveryFee == 0 ? 'FREE' : '${_cart.deliveryFee} ETB',
                    isFree: _cart.deliveryFee == 0 && _cart.freeDelivery,
                  ),
                _PriceRow(label: 'Service Fee', value: '${_cart.serviceFee} ETB'),
                if (_cart.couponDiscount > 0)
                  _PriceRow(label: 'Coupon Discount', value: '-${_cart.couponDiscount} ETB', isDiscount: true),
                const Divider(height: 20),
                _PriceRow(label: 'Total', value: '${_cart.total} ETB', isTotal: true),
              ],
            ),
          ),

          // Instructions
          if (_cart.orderInstructions.isNotEmpty)
            _CheckoutSectionCard(
              title: 'Order Instructions',
              icon: Icons.note_rounded,
              child: Text(
                _cart.orderInstructions,
                style: TextStyle(fontSize: 13, color: AppColors.secondaryText, height: 1.4),
              ),
            ),
        ],
      ),
      bottomNavigationBar: _CheckoutBottomBar(
        total: _cart.total,
        onContinue: _continueToPayment,
        isDisabled: _cart.isEmpty || (isDelivery && _checkout.selectedAddress == null),
      ),
    );
  }
}

// ── Supporting widgets for Screen 66 ──────────────────────────────────────────

class _OrderTypeBanner extends StatelessWidget {
  const _OrderTypeBanner({required this.orderType});
  final OrderTypeOption orderType;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.ember.withOpacity(0.12), AppColors.ember.withOpacity(0.04)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.ember.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(orderType.icon, color: AppColors.ember, size: 28),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(orderType.title,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.primaryText)),
              Text(orderType.description,
                  style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
            ],
          ),
        ],
      ),
    );
  }
}

class _SelectedAddressSummary extends StatelessWidget {
  const _SelectedAddressSummary({required this.address});
  final DeliveryAddress address;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(Icons.location_on_rounded, size: 16, color: AppColors.ember),
            const SizedBox(width: 6),
            Text(
              address.label,
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.primaryText),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(address.recipientName, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.secondaryText)),
        Text(address.fullAddress, style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
        if (address.landmark.isNotEmpty)
          Text('📍 ${address.landmark}', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
      ],
    );
  }
}

class _NoAddressPrompt extends StatelessWidget {
  const _NoAddressPrompt({required this.onAdd});
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Icon(Icons.add_location_alt_rounded, size: 36, color: AppColors.ember),
        const SizedBox(height: 8),
        Text('No delivery address selected', style: TextStyle(fontWeight: FontWeight.w700, color: AppColors.primaryText)),
        const SizedBox(height: 6),
        TextButton(onPressed: onAdd, child: const Text('+ Add Address', style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w700))),
      ],
    );
  }
}

class _CheckoutItemRow extends StatelessWidget {
  const _CheckoutItemRow({required this.item});
  final CartItem item;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '×${item.quantity}',
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: AppColors.ember),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.food.name, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.primaryText)),
                if (item.size != 'Regular')
                  Text(item.size, style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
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

class _CheckoutBottomBar extends StatelessWidget {
  const _CheckoutBottomBar({required this.total, required this.onContinue, this.isDisabled = false});
  final int total;
  final VoidCallback onContinue;
  final bool isDisabled;

  @override
  Widget build(BuildContext context) {
    return Container(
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
              Text('Total', style: TextStyle(fontSize: 11, color: AppColors.secondaryText, fontWeight: FontWeight.w600)),
              Text('$total ETB', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: AppColors.ember)),
            ],
          ),
          const SizedBox(width: 16),
          Expanded(
            child: PrimaryButton(
              label: 'Continue to Payment',
              onPressed: isDisabled ? null : onContinue,
            ),
          ),
        ],
      ),
    );
  }
}
