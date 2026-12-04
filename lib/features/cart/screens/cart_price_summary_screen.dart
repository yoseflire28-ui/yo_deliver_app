part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 64 — CART PRICE SUMMARY
// ═══════════════════════════════════════════════════════════════════════════════

class CartPriceSummaryScreen extends StatefulWidget {
  const CartPriceSummaryScreen({super.key});

  @override
  State<CartPriceSummaryScreen> createState() => _CartPriceSummaryScreenState();
}

class _CartPriceSummaryScreenState extends State<CartPriceSummaryScreen> {
  final _cart = CartService.instance;

  @override
  void initState() {
    super.initState();
    _cart.addListener(_rebuild);
  }

  @override
  void dispose() {
    _cart.removeListener(_rebuild);
    super.dispose();
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(
          color: AppColors.primaryText,
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Price Breakdown',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
        children: [
          // Order Type Selector for Fee Preview
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Color(0x0C000000), blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Order Receiving Method',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Fees adjust transparently based on your order type:',
                  style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildTypeChip(
                      type: OrderTypeOption.delivery,
                      label: 'Delivery',
                      feeText: _cart.freeDelivery ? 'Free' : '40 ETB',
                    ),
                    const SizedBox(width: 8),
                    _buildTypeChip(
                      type: OrderTypeOption.dineIn,
                      label: 'Dine-in',
                      feeText: '0 ETB',
                    ),
                    const SizedBox(width: 8),
                    _buildTypeChip(
                      type: OrderTypeOption.pickup,
                      label: 'Pickup',
                      feeText: '0 ETB',
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Items Itemized List Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Color(0x0C000000), blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Text(
                        'Itemized Breakdown',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                      ),
                    ),
                    Text(
                      '${_cart.itemCount} items',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (final item in _cart.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '${item.quantity}×',
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                              color: AppColors.ember,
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
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (item.selectedOptions.isNotEmpty)
                                Text(
                                  item.selectedOptions.join(', '),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        Text(
                          '${item.lineTotal} ETB',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                  ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Items Subtotal',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                    ),
                    Text(
                      '${_cart.subtotal} ETB',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Transparent Fees & Discounts Card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Color(0x0C000000), blurRadius: 8, offset: Offset(0, 2)),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Taxes, Fees & Discounts',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 12),

                // Delivery fee
                _PriceBreakdownRow(
                  label: 'Delivery Fee (${_cart.orderType.title})',
                  value: _cart.orderType == OrderTypeOption.delivery
                      ? (_cart.freeDelivery ? '0 ETB (FREESHIP Applied)' : '${_cart.deliveryFee} ETB')
                      : '0 ETB (${_cart.orderType.title} has no delivery fee)',
                  isGreen: _cart.orderType != OrderTypeOption.delivery || _cart.freeDelivery,
                ),

                // Service fee
                _PriceBreakdownRow(
                  label: 'Service & Platform Fee',
                  value: '${_cart.serviceFee} ETB',
                ),

                // Coupon Discount
                if (_cart.couponDiscount > 0)
                  _PriceBreakdownRow(
                    label: 'Coupon Discount (${_cart.couponCode})',
                    value: '−${_cart.couponDiscount} ETB',
                    isGreen: true,
                  ),

                // Free shipping discount line if applicable
                if (_cart.freeDelivery && _cart.orderType == OrderTypeOption.delivery)
                  const _PriceBreakdownRow(
                    label: 'Free Delivery Promo',
                    value: '−40 ETB',
                    isGreen: true,
                  ),

                const Divider(height: 24),

                // Total Row
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Grand Total',
                            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                          ),
                          Text(
                            'Including all transparent fees & discounts',
                            style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${_cart.total} ETB',
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ember,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          child: PrimaryButton(
            label: 'Back to Cart',
            onPressed: () => Navigator.pop(context),
          ),
        ),
      ),
    );
  }

  Widget _buildTypeChip({
    required OrderTypeOption type,
    required String label,
    required String feeText,
  }) {
    final selected = _cart.orderType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => _cart.setOrderType(type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.ember : AppColors.background,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected ? AppColors.ember : AppColors.border,
            ),
          ),
          child: Column(
            children: [
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: selected ? AppColors.primaryTextColor : AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                feeText,
                style: TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w700,
                  color: selected ? AppColors.lightText : AppColors.secondaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriceBreakdownRow extends StatelessWidget {
  const _PriceBreakdownRow({
    required this.label,
    required this.value,
    this.isGreen = false,
  });

  final String label;
  final String value;
  final bool isGreen;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: isGreen ? Colors.green.shade700 : AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}
