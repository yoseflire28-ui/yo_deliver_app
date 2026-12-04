part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 58 — CART
// ═══════════════════════════════════════════════════════════════════════════════

class CartScreen extends StatefulWidget {
  const CartScreen({super.key, this.isTab = false});

  final bool isTab;

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final _cart = CartService.instance;

  @override
  void initState() {
    super.initState();
    _cart.addListener(_onCartChanged);
  }

  @override
  void dispose() {
    _cart.removeListener(_onCartChanged);
    super.dispose();
  }

  void _onCartChanged() {
    if (mounted) setState(() {});
  }

  void _openInstructions() {
    Navigator.push(context, AppRoutes.feature(const OrderInstructionsScreen()));
  }

  void _openPriceSummary() {
    Navigator.push(context, AppRoutes.feature(const CartPriceSummaryScreen()));
  }

  void _showCouponSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.background,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _CartCouponSheet(cart: _cart),
    );
  }

  void _continueToOrderType() {
    if (!_cart.canContinueToOrder) return;
    final rest = _cart.restaurant!;
    Navigator.push(
      context,
      AppRoutes.feature(ChooseOrderTypeScreen(restaurant: rest)),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_cart.isEmpty) {
      return EmptyCartScreen(isTab: widget.isTab);
    }

    final restaurant = _cart.restaurant!;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: !widget.isTab,
        leading: widget.isTab
            ? null
            : BackButton(
                color: AppColors.primaryText,
                onPressed: () => Navigator.pop(context),
              ),
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 120),
        children: [
          // Restaurant Header Card
          _CartRestaurantCard(restaurant: restaurant),
          const SizedBox(height: 16),

          // Items Header
          Row(
            children: [
              Expanded(
                child: Text(
                  'Order Items (${_cart.itemCount})',
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: () => widget.isTab
                    ? _selectMainTabFromInnerFlow(context, 0)
                    : Navigator.pop(context),
                icon: const Icon(
                  Icons.add_rounded,
                  size: 16,
                  color: AppColors.ember,
                ),
                label: const Text(
                  'Add More Food',
                  style: TextStyle(
                    color: AppColors.ember,
                    fontWeight: FontWeight.w800,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (_cart.unavailableItems.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.primary),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      '${_cart.unavailableItems.length} item(s) are unavailable. Remove them to continue.',
                      style: const TextStyle(
                        color: AppColors.primaryTextColor,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: _cart.removeUnavailableItems,
                    child: const Text('Remove'),
                  ),
                ],
              ),
            ),

          // Vertically Stacked Cart Items Cards
          for (final item in _cart.items)
            CartItemCard(
              key: ValueKey(item.id),
              item: item,
              onTap: () => Navigator.push(
                context,
                AppRoutes.feature(CartItemDetailsScreen(item: item)),
              ),
              onEdit: () => Navigator.push(
                context,
                AppRoutes.feature(EditCartItemScreen(item: item)),
              ),
              onRemove: () => Navigator.push(
                context,
                AppRoutes.feature(RemoveItemConfirmationScreen(item: item)),
              ),
              onIncrease: () => _cart.increaseQty(item.id),
              onDecrease: () => _cart.decreaseQty(item.id),
            ),

          const SizedBox(height: 12),

          // Order Instructions Shortcut
          _CartActionTile(
            icon: Icons.note_alt_outlined,
            title: _cart.orderInstructions.isEmpty
                ? 'Order Instructions'
                : 'Instructions: ${_cart.orderInstructions}',
            subtitle: _cart.orderInstructions.isEmpty
                ? 'Tell the restaurant how to prepare your food'
                : 'Tap to edit preparation notes',
            trailingText: _cart.orderInstructions.isEmpty ? 'Add' : 'Edit',
            highlight: _cart.orderInstructions.isNotEmpty,
            onTap: _openInstructions,
          ),
          const SizedBox(height: 10),

          // Coupon / Discount Info Tile
          _CartActionTile(
            icon: Icons.confirmation_number_outlined,
            title: _cart.couponCode == null
                ? 'Apply Coupon / Promo'
                : 'Coupon "${_cart.couponCode}" Applied 🎉',
            subtitle: _cart.couponCode == null
                ? 'Enter a promo code if you have one'
                : (_cart.freeDelivery
                      ? 'Free delivery discount applied'
                      : 'Saved ${_cart.couponDiscount} ETB on this order'),
            trailingText: _cart.couponCode == null ? 'Apply' : 'Change',
            highlight: _cart.couponCode != null,
            onTap: _showCouponSheet,
          ),
          const SizedBox(height: 16),

          // Cart Price Summary Card
          _CartSummaryCard(cart: _cart, onViewFullBreakdown: _openPriceSummary),
          const SizedBox(height: 16),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            boxShadow: [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 10,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Total Payable',
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 12,
                        ),
                      ),
                      Text(
                        '${_cart.total} ETB',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ember,
                        ),
                      ),
                    ],
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(left: 20),
                      child: PrimaryButton(
                        label: _cart.unavailableItems.isNotEmpty
                            ? 'Update cart'
                            : !restaurant.open
                            ? 'Restaurant closed'
                            : 'Continue to Order Type',
                        onPressed: _cart.unavailableItems.isNotEmpty
                            ? _cart.removeUnavailableItems
                            : _cart.canContinueToOrder
                            ? _continueToOrderType
                            : null,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ── Restaurant Card Header ──────────────────────────────────────────────────
class _CartRestaurantCard extends StatelessWidget {
  const _CartRestaurantCard({required this.restaurant});
  final PhaseRestaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C000000),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              restaurant.image,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 56,
                height: 56,
                color: AppColors.lightOrange,
                child: Icon(
                  Icons.restaurant_rounded,
                  color: AppColors.primaryTextColor,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        restaurant.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.verified_rounded,
                      color: AppColors.ember,
                      size: 16,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  restaurant.cuisine,
                  style: TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: AppColors.rating,
                      size: 14,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      '${restaurant.rating} (${restaurant.reviews}) • ${restaurant.distance}',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ── Cart Action Tile ────────────────────────────────────────────────────────
class _CartActionTile extends StatelessWidget {
  const _CartActionTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailingText,
    required this.onTap,
    this.highlight = false,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String trailingText;
  final VoidCallback onTap;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: highlight
              ? AppColors.ember.withAlpha(15)
              : AppColors.cardSurface,
          borderRadius: BorderRadius.circular(16),
          border: highlight
              ? Border.all(color: AppColors.ember.withAlpha(60))
              : null,
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 6,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: highlight ? AppColors.ember : AppColors.background,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: highlight ? AppColors.primaryTextColor : AppColors.ember,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: highlight
                          ? AppColors.ember
                          : AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(
              trailingText,
              style: const TextStyle(
                color: AppColors.ember,
                fontWeight: FontWeight.w800,
                fontSize: 13,
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.ember,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}

// ── Price Summary Card in Cart ──────────────────────────────────────────────
class _CartSummaryCard extends StatelessWidget {
  const _CartSummaryCard({
    required this.cart,
    required this.onViewFullBreakdown,
  });

  final CartService cart;
  final VoidCallback onViewFullBreakdown;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Price Summary',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          _SummaryLine(
            label: 'Subtotal (${cart.itemCount} items)',
            value: '${cart.subtotal} ETB',
          ),
          if (cart.orderType == OrderTypeOption.delivery)
            _SummaryLine(
              label: 'Delivery Fee',
              value: cart.freeDelivery
                  ? 'FREE (0 ETB)'
                  : '${cart.deliveryFee} ETB',
              isGreen: cart.freeDelivery,
            )
          else
            _SummaryLine(
              label: cart.orderType == OrderTypeOption.dineIn
                  ? 'Dine-in Fee'
                  : 'Pickup Fee',
              value: '0 ETB (No delivery fee)',
              isGreen: true,
            ),
          _SummaryLine(label: 'Service Fee', value: '${cart.serviceFee} ETB'),
          if (cart.couponDiscount > 0)
            _SummaryLine(
              label: 'Coupon Discount (${cart.couponCode})',
              value: '−${cart.couponDiscount} ETB',
              isGreen: true,
            ),
          const Divider(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  'Estimated Total',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${cart.total} ETB',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                  color: AppColors.ember,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: onViewFullBreakdown,
              icon: const Icon(
                Icons.receipt_long_rounded,
                color: AppColors.ember,
                size: 16,
              ),
              label: const Text(
                'View Detailed Price Breakdown',
                style: TextStyle(
                  color: AppColors.ember,
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryLine extends StatelessWidget {
  const _SummaryLine({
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
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: isGreen ? Colors.green.shade700 : AppColors.primaryText,
            ),
          ),
        ],
      ),
    );
  }
}

// ── Coupon Bottom Sheet ─────────────────────────────────────────────────────
class _CartCouponSheet extends StatefulWidget {
  const _CartCouponSheet({required this.cart});
  final CartService cart;

  @override
  State<_CartCouponSheet> createState() => _CartCouponSheetState();
}

class _CartCouponSheetState extends State<_CartCouponSheet> {
  final _controller = TextEditingController();
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.cart.couponCode != null) {
      _controller.text = widget.cart.couponCode!;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply(String code) {
    final err = widget.cart.applyCoupon(code);
    if (err != null) {
      setState(() => _error = err);
    } else {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Coupon "$code" applied successfully!'),
          backgroundColor: AppColors.cardSurface,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Apply Promo Code',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
              ),
              IconButton(
                icon: const Icon(Icons.close_rounded),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            decoration: yoInput(
              'Enter coupon code',
            ).copyWith(errorText: _error),
          ),
          const SizedBox(height: 14),

          Row(
            children: [
              if (widget.cart.couponCode != null) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      widget.cart.removeCoupon();
                      Navigator.pop(context);
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.deepOrange,
                      side: const BorderSide(color: AppColors.deepOrange),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Remove'),
                  ),
                ),
                const SizedBox(width: 10),
              ],
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: 'Apply Code',
                  onPressed: () => _apply(_controller.text),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
