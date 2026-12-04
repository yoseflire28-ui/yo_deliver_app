part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 97 — ORDER COMPLETED & RATING
// ═══════════════════════════════════════════════════════════════════════════════

class OrderCompletedScreen extends StatefulWidget {
  const OrderCompletedScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  State<OrderCompletedScreen> createState() => _OrderCompletedScreenState();
}

class _OrderCompletedScreenState extends State<OrderCompletedScreen> {
  int _foodRating = 5;
  int _deliveryRating = 5;
  int _selectedTip = 0;
  bool _submitted = false;

  void _submitReview() {
    OrdersService.instance.rateOrder(
      widget.order.id,
      food: _foodRating,
      delivery: _deliveryRating,
      tip: _selectedTip,
    );
    setState(() => _submitted = true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Thank you for rating your YO Deliver experience! 🌟'),
        backgroundColor: Color(0xFF2E7D32),
      ),
    );
  }

  void _openReorder() {
    Navigator.push(
      context,
      AppRoutes.feature(ReorderScreen(order: widget.order)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ord = widget.order;
    final isDineIn = ord.orderType == OrderTypeOption.dineIn;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
          children: [
            // Celebration Header
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Color(0xFF4CAF50), Color(0xFF2E7D32)],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x352E7D32),
                      blurRadius: 20,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.check_rounded,
                  size: 58,
                  color: AppColors.primaryTextColor,
                ),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                isDineIn ? 'Meal Served! 🍽️' : 'Order Delivered! 🎉',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryText,
                ),
              ),
            ),
            const SizedBox(height: 4),
            Center(
              child: Text(
                'Thank you for ordering with YO Deliver in Hossana.',
                style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
              ),
            ),
            const SizedBox(height: 20),

            // Order Summary Receipt Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        ord.restaurant.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryText,
                        ),
                      ),
                      Text(
                        '${ord.total} ETB',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ember,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${ord.orderNumber} • ${ord.items.length} items',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      Text(
                        ord.paymentMethod.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Rating Section Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'How was your experience?',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Food Rating
                  Text(
                    'Rate the Food',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _starRow(
                    _foodRating,
                    (val) => setState(() => _foodRating = val),
                  ),
                  const SizedBox(height: 14),

                  // Delivery / Service Rating
                  Text(
                    isDineIn
                        ? 'Rate Table Service'
                        : 'Rate Rider (${ord.rider.name})',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 6),
                  _starRow(
                    _deliveryRating,
                    (val) => setState(() => _deliveryRating = val),
                  ),

                  if (!isDineIn && !_submitted) ...[
                    const SizedBox(height: 16),
                    Text(
                      'Tip Your Rider (Optional)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [0, 20, 50, 100].map((tip) {
                        final isSel = _selectedTip == tip;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(tip == 0 ? 'No tip' : '$tip ETB'),
                            selected: isSel,
                            onSelected: (_) =>
                                setState(() => _selectedTip = tip),
                            selectedColor: AppColors.ember,
                            backgroundColor: AppColors.background,
                            labelStyle: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              color: isSel
                                  ? AppColors.primaryTextColor
                                  : AppColors.primaryText,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],

                  const SizedBox(height: 18),
                  if (!_submitted)
                    PrimaryButton(
                      label: 'Submit Rating',
                      onPressed: _submitReview,
                    )
                  else
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.check_circle_rounded,
                            color: Color(0xFF2E7D32),
                            size: 18,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Review submitted! Thank you.',
                            style: TextStyle(
                              color: Color(0xFF2E7D32),
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => Navigator.push(
                            context,
                            AppRoutes.feature(RateRestaurantScreen(order: ord)),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: AppColors.ember),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                          ),
                          child: const Text(
                            'Write Review',
                            style: TextStyle(
                              color: AppColors.ember,
                              fontWeight: FontWeight.w800,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      if (!isDineIn) ...[
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.push(
                              context,
                              AppRoutes.feature(RateRiderScreen(order: ord)),
                            ),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: AppColors.ember),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                            ),
                            child: const Text(
                              'Rate Rider',
                              style: TextStyle(
                                color: AppColors.ember,
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Action Buttons
            OutlinedButton.icon(
              onPressed: _openReorder,
              icon: const Icon(Icons.replay_rounded, color: AppColors.ember),
              label: const Text(
                'Reorder This Meal',
                style: TextStyle(
                  color: AppColors.ember,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.ember, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => _selectMainTabFromInnerFlow(context, 2),
              child: Text(
                'Back to Orders Home',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _starRow(int rating, ValueChanged<int> onSelect) {
    return Row(
      children: List.generate(5, (i) {
        final star = i + 1;
        return GestureDetector(
          onTap: () => onSelect(star),
          child: Padding(
            padding: const EdgeInsets.only(right: 6),
            child: Icon(
              star <= rating ? Icons.star_rounded : Icons.star_outline_rounded,
              color: AppColors.rating,
              size: 32,
            ),
          ),
        );
      }),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 98 — REORDER SCREEN
// ═══════════════════════════════════════════════════════════════════════════════

class ReorderScreen extends StatefulWidget {
  const ReorderScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  State<ReorderScreen> createState() => _ReorderScreenState();
}

class _ReorderScreenState extends State<ReorderScreen> {
  late List<bool> _selectedItems;

  @override
  void initState() {
    super.initState();
    _selectedItems = widget.order.items
        .map((item) => item.food.available && widget.order.restaurant.open)
        .toList();
  }

  void _proceedToCart() {
    final cart = CartService.instance;
    final itemsToAdd = <CartItem>[];
    for (int i = 0; i < widget.order.items.length; i++) {
      if (_selectedItems[i]) {
        itemsToAdd.add(widget.order.items[i]);
      }
    }

    if (itemsToAdd.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Select at least one available item to reorder.'),
        ),
      );
      return;
    }

    cart.clearCart();
    for (final item in itemsToAdd) {
      cart.addItem(item);
    }
    cart.setOrderType(widget.order.orderType);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Added ${itemsToAdd.length} items to cart!'),
        backgroundColor: const Color(0xFF2E7D32),
      ),
    );

    Navigator.push(context, AppRoutes.feature(const CartScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final ord = widget.order;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Reorder Meal',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: AppColors.primaryText,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          // Restaurant Header
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0C000000),
                  blurRadius: 10,
                  offset: Offset(0, 3),
                ),
              ],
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
                  child: const Icon(
                    Icons.restaurant_rounded,
                    color: AppColors.ember,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ord.restaurant.name,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryText,
                        ),
                      ),
                      Text(
                        'Reordering from previous order ${ord.orderNumber}',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
                _OrderTypeChip(type: ord.orderType),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Selectable Items Card
          _CheckoutSectionCard(
            title: 'Select Items to Add to Cart',
            icon: Icons.checklist_rounded,
            child: Column(
              children: List.generate(ord.items.length, (i) {
                final item = ord.items[i];
                final isChecked = _selectedItems[i];
                final available = item.food.available && ord.restaurant.open;

                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: isChecked,
                  activeColor: AppColors.ember,
                  onChanged: available
                      ? (val) {
                          if (val != null)
                            setState(() => _selectedItems[i] = val);
                        }
                      : null,
                  title: Text(
                    item.food.name,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: available
                          ? AppColors.primaryText
                          : AppColors.secondaryText,
                    ),
                  ),
                  subtitle: Text(
                    available
                        ? 'Qty: ${item.quantity} • ${item.unitPrice} ETB each'
                        : !item.food.available
                        ? 'Currently unavailable'
                        : 'Restaurant closed',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  secondary: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${item.lineTotal} ETB',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ember,
                      ),
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 16,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: PrimaryButton(
          label: 'Add Selected to Cart & Checkout',
          onPressed: _proceedToCart,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 99 — ORDER NOT FOUND
// ═══════════════════════════════════════════════════════════════════════════════

class OrderNotFoundScreen extends StatefulWidget {
  const OrderNotFoundScreen({super.key, this.query = ''});
  final String query;

  @override
  State<OrderNotFoundScreen> createState() => _OrderNotFoundScreenState();
}

class _OrderNotFoundScreenState extends State<OrderNotFoundScreen> {
  late final TextEditingController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.query);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _searchAgain() {
    final q = _ctrl.text.trim();
    if (q.isEmpty) return;
    final match = OrdersService.instance.findOrderById(q);
    if (match != null) {
      Navigator.pushReplacement(
        context,
        AppRoutes.feature(OrderDetailsScreen(order: match)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'No order found matching "$q". Please verify your order number.',
          ),
        ),
      );
    }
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
          'Search Order',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: AppColors.primaryText,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
          children: [
            // Error Illustration
            Center(
              child: Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  color: AppColors.ember.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  size: 52,
                  color: AppColors.ember,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: Text(
                'Order Not Found',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryText,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.query.isNotEmpty
                  ? 'We couldn\'t find any active or past order matching "${widget.query}".'
                  : 'We couldn\'t find any order matching your query.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: AppColors.secondaryText,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 28),

            // Search input card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Try Searching Again',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryText,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _ctrl,
                    decoration: yoInput(
                      'Enter order number',
                      hint: 'e.g. YO-2026-88412',
                    ),
                    onSubmitted: (_) => _searchAgain(),
                  ),
                  const SizedBox(height: 14),
                  PrimaryButton(label: 'Search Order', onPressed: _searchAgain),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Tips
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '💡 Tips to find your order:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryText,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '• Check your SMS or Telebirr confirmation message for the order code.',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  SizedBox(height: 4),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Back to Orders Home CTA
            OutlinedButton(
              onPressed: () => _selectMainTabFromInnerFlow(context, 2),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.ember, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Return to Orders Home',
                style: TextStyle(
                  color: AppColors.ember,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
