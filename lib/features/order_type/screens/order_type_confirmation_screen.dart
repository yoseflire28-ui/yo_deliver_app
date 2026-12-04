part of '../../../app/app.dart';

class OrderTypeConfirmationScreen extends StatelessWidget {
  const OrderTypeConfirmationScreen({
    super.key,
    required this.selectionState,
  });

  final OrderTypeSelectionState selectionState;

  void _onChangeOrderType(BuildContext context) {
    Navigator.of(context).popUntil((route) {
      return route.settings.name == 'choose_order_type' || route.isFirst;
    });

    Navigator.pushReplacement(
      context,
      AppRoutes.feature(
        ChooseOrderTypeScreen(
          restaurant: selectionState.restaurant,
          initialType: selectionState.type,
        ),
      ),
    );
  }

  void _onContinueToOrder(BuildContext context) {
    // Sync order type into CartService before navigating to checkout
    CartService.instance.setOrderType(selectionState.type);
    Navigator.push(
      context,
      AppRoutes.feature(const CheckoutScreen()),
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
        title: const YoLogo(size: 34),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    'Order Type Confirmation',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Please review your choices before proceeding.',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Success Confirmation Header Card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: AppColors.ember, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.ember.withValues(alpha: 0.12),
                          blurRadius: 18,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Success Badge
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.ember.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            selectionState.type.icon,
                            color: AppColors.ember,
                            size: 36,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDEF7EC),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.verified_rounded,
                                size: 14,
                                color: Color(0xFF0E9F6E),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${selectionState.type.title} Selected',
                                style: const TextStyle(
                                  color: Color(0xFF03543F),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          selectionState.restaurant.name,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${selectionState.restaurant.cuisine} • Hossana',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Dynamic Confirmation Content based on Order Type
                  if (selectionState.type == OrderTypeOption.delivery)
                    _buildDeliveryConfirmationSection(context),

                  if (selectionState.type == OrderTypeOption.dineIn)
                    _buildDineInConfirmationSection(context),

                  if (selectionState.type == OrderTypeOption.pickup)
                    _buildPickupConfirmationSection(context),

                  const SizedBox(height: 20),

                  // Order Items Preview Box (from Cart)
                  _buildOrderItemsSummary(),
                ],
              ),
            ),

            // Sticky Bottom CTA (Primary: Continue to Order, Secondary: Change Order Type)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: AppColors.background,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PrimaryButton(
                    key: const Key('continue-to-order-button'),
                    label: 'Continue to Order',
                    onPressed: () => _onContinueToOrder(context),
                  ),
                  const SizedBox(height: 8),
                  SecondaryButton(
                    key: const Key('change-order-type-button'),
                    label: 'Change Order Type',
                    onPressed: () => _onChangeOrderType(context),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeliveryConfirmationSection(BuildContext context) {
    final data = selectionState.deliveryDetails ??
        const DeliveryDetailsData(
          recipientName: 'Abebe Kebede',
          phoneNumber: '+251 91 234 5678',
          address: 'House 452, Near Hossana Hospital',
          landmark: 'Opposite Central Commercial Bank',
          instructions: 'Call when you arrive',
          locationName: 'Hossana Central Area, Kebele 02',
        );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.location_on_outlined, color: AppColors.ember, size: 20),
              SizedBox(width: 8),
              Text(
                'Delivery Information',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.border),
          _DetailRow(label: 'Recipient', value: data.recipientName),
          _DetailRow(label: 'Phone Number', value: data.phoneNumber),
          _DetailRow(label: 'Delivery Address', value: data.address),
          if (data.landmark.isNotEmpty)
            _DetailRow(label: 'Landmark', value: data.landmark),
          _DetailRow(label: 'Instructions', value: data.instructions),
          _DetailRow(label: 'Estimated Time', value: '25–35 min (Rider assigned upon prep)'),
          _DetailRow(
            label: 'Delivery Fee',
            value: selectionState.restaurant.fee.toLowerCase().contains('free')
                ? 'Free delivery'
                : '40 ETB',
            isHighlight: true,
          ),
        ],
      ),
    );
  }

  Widget _buildDineInConfirmationSection(BuildContext context) {
    final data = selectionState.dineInDetails ??
        DineInDetailsData(
          restaurantName: selectionState.restaurant.name,
          tableNumber: 'Table 08',
          location: 'Hossana, Main Avenue',
          qrPayload: 'YODELIVER:REST_HABESHA:TABLE_08',
        );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.table_restaurant_outlined, color: AppColors.ember, size: 20),
              SizedBox(width: 8),
              Text(
                'Dine-in Details',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.border),
          _DetailRow(label: 'Restaurant', value: data.restaurantName),
          _DetailRow(label: 'Assigned Table', value: data.tableNumber, isHighlight: true),
          _DetailRow(label: 'Dining Zone', value: data.zone),
          _DetailRow(label: 'Guests', value: '${data.guestCount} guests'),
          _DetailRow(
            label: 'QR Verification',
            value: data.isVerified ? 'Verified via Table QR' : 'Unverified',
          ),
          _DetailRow(label: 'Service Protocol', value: 'Staff serves food directly to your table'),
        ],
      ),
    );
  }

  Widget _buildPickupConfirmationSection(BuildContext context) {
    final data = selectionState.pickupDetails ??
        PickupDetailsData(
          customerName: 'Abebe Kebede',
          phoneNumber: '+251 91 234 5678',
          pickupTime: 'Ready in 20 min (ASAP)',
          restaurantName: selectionState.restaurant.name,
          restaurantAddress: 'Hossana Center, Road 04, Hossana',
        );

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.shopping_bag_outlined, color: AppColors.ember, size: 20),
              SizedBox(width: 8),
              Text(
                'Pickup Information',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ],
          ),
          const Divider(height: 20, color: AppColors.border),
          _DetailRow(label: 'Restaurant', value: data.restaurantName),
          _DetailRow(label: 'Pickup Address', value: data.restaurantAddress),
          _DetailRow(label: 'Collector Name', value: data.customerName),
          _DetailRow(label: 'Phone', value: data.phoneNumber),
          _DetailRow(label: 'Pickup Time', value: data.pickupTime, isHighlight: true),
          _DetailRow(label: 'Counter Note', value: data.instructions),
          _DetailRow(label: 'Delivery Fee', value: '0 ETB (Free Self Pickup)'),
        ],
      ),
    );
  }

  Widget _buildOrderItemsSummary() {
    final total = _cartTotal > 0 ? _cartTotal : 465;
    final count = _cartCount > 0 ? _cartCount : 2;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.ember,
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              color: AppColors.primaryTextColor,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count items in cart',
                  style: TextStyle(
                    color: AppColors.primaryTextColor,
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Special Beyaynet, Awaze Tibs',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.lightText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '$total ETB',
            style: const TextStyle(
              color: AppColors.lightOrange,
              fontSize: 16,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.label,
    required this.value,
    this.isHighlight = false,
  });

  final String label;
  final String value;
  final bool isHighlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 115,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isHighlight ? FontWeight.w900 : FontWeight.w700,
                color: isHighlight ? AppColors.deepOrange : AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
