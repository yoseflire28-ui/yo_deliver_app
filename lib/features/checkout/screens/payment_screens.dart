part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 72 — PAYMENT METHOD SELECTION
// ═══════════════════════════════════════════════════════════════════════════════

class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({super.key});

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreenState();
}

class _PaymentMethodScreenState extends State<PaymentMethodScreen> {
  final _cart = CartService.instance;
  final _checkout = CheckoutService.instance;

  void _confirm() {
    final method = _checkout.paymentMethod;
    final orderType = _cart.orderType;
    Widget screen;
    switch (method) {
      case PaymentMethod.cashOnDelivery:
        screen = const CashOnDeliveryScreen();
        break;
      case PaymentMethod.cashAtRestaurant:
        screen = const CashAtRestaurantScreen();
        break;
      case PaymentMethod.telebirr:
        screen = const TelebirrPaymentScreen();
        break;
    }
    // Validate delivery address for delivery orders
    if (orderType == OrderTypeOption.delivery && _checkout.selectedAddress == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please add a delivery address first.')),
      );
      return;
    }
    Navigator.push(context, AppRoutes.feature(screen));
  }

  @override
  Widget build(BuildContext context) {
    final orderType = _cart.orderType;
    final available = _checkout.availablePaymentMethods(orderType);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text('Payment Method', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText)),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: _checkout,
        builder: (ctx, _) => ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
          children: [
            // Order type info
            Container(
              margin: const EdgeInsets.only(bottom: 20),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.ember.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  Icon(orderType.icon, size: 20, color: AppColors.ember),
                  const SizedBox(width: 10),
                  Text('${orderType.title} Order', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: AppColors.primaryText)),
                  const Spacer(),
                  Text('${_cart.total} ETB', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: AppColors.ember)),
                ],
              ),
            ),
            Text('Choose how to pay', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: AppColors.primaryText)),
            const SizedBox(height: 14),
            // Payment options
            if (available.contains(PaymentMethod.cashOnDelivery))
              _PaymentOptionTile(
                method: PaymentMethod.cashOnDelivery,
                isSelected: _checkout.paymentMethod == PaymentMethod.cashOnDelivery,
                onTap: () => _checkout.setPaymentMethod(PaymentMethod.cashOnDelivery),
                subtitle: 'Pay the rider when your food arrives',
              ),
            if (available.contains(PaymentMethod.cashAtRestaurant))
              _PaymentOptionTile(
                method: PaymentMethod.cashAtRestaurant,
                isSelected: _checkout.paymentMethod == PaymentMethod.cashAtRestaurant,
                onTap: () => _checkout.setPaymentMethod(PaymentMethod.cashAtRestaurant),
                subtitle: 'Pay at the counter when you arrive/collect',
              ),
            if (available.contains(PaymentMethod.telebirr))
              _PaymentOptionTile(
                method: PaymentMethod.telebirr,
                isSelected: _checkout.paymentMethod == PaymentMethod.telebirr,
                onTap: () => _checkout.setPaymentMethod(PaymentMethod.telebirr),
                subtitle: 'Pay securely with Telebirr mobile money',
              ),
            const SizedBox(height: 20),
            // Security note
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  Icon(Icons.shield_rounded, size: 18, color: AppColors.ember),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Your payment information is secure. YO Deliver uses end-to-end encryption for all transactions.',
                      style: TextStyle(fontSize: 11, color: AppColors.secondaryText, height: 1.4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          boxShadow: [BoxShadow(color: AppColors.primaryText.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: PrimaryButton(
          label: 'Confirm Payment Method',
          onPressed: _confirm,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 73 — CASH ON DELIVERY
// ═══════════════════════════════════════════════════════════════════════════════

class CashOnDeliveryScreen extends StatelessWidget {
  const CashOnDeliveryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;
    final checkout = CheckoutService.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text('Cash on Delivery', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          // Illustration
          Center(
            child: Container(
              width: 100,
              height: 100,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.ember.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.payments_rounded, size: 52, color: AppColors.ember),
            ),
          ),
          Center(
            child: Text('Pay the Rider', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primaryText)),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Have the exact cash ready when your food arrives.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText, height: 1.4),
            ),
          ),
          const SizedBox(height: 24),
          // Amount card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text('Amount to Pay', style: TextStyle(color: AppColors.lightText, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('${cart.total} ETB', style: TextStyle(color: AppColors.primaryTextColor, fontSize: 36, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (checkout.selectedAddress != null)
            _CheckoutSectionCard(
              title: 'Delivery To',
              icon: Icons.location_on_rounded,
              child: _SelectedAddressSummary(address: checkout.selectedAddress!),
            ),
          _CheckoutSectionCard(
            title: 'Price Breakdown',
            icon: Icons.receipt_long_rounded,
            child: Column(
              children: [
                _PriceRow(label: 'Subtotal', value: '${cart.subtotal} ETB'),
                _PriceRow(label: 'Delivery Fee', value: cart.deliveryFee == 0 ? 'FREE' : '${cart.deliveryFee} ETB', isFree: cart.deliveryFee == 0),
                _PriceRow(label: 'Service Fee', value: '${cart.serviceFee} ETB'),
                if (cart.couponDiscount > 0)
                  _PriceRow(label: 'Coupon Discount', value: '-${cart.couponDiscount} ETB', isDiscount: true),
                const Divider(height: 20),
                _PriceRow(label: 'Total', value: '${cart.total} ETB', isTotal: true),
              ],
            ),
          ),
          // Tips
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('💡 Tips', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: AppColors.primaryText)),
                SizedBox(height: 8),
                _TipRow(icon: Icons.check_circle_outline, text: 'Have the exact amount ready to make it easier.'),
                _TipRow(icon: Icons.check_circle_outline, text: 'Your rider will carry a receipt for the order.'),
                _TipRow(icon: Icons.check_circle_outline, text: 'You can verify your order before paying.'),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          boxShadow: [BoxShadow(color: AppColors.primaryText.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: PrimaryButton(
          label: 'Review Order',
          onPressed: () => Navigator.push(context, AppRoutes.feature(const OrderReviewScreen())),
        ),
      ),
    );
  }
}

class _TipRow extends StatelessWidget {
  const _TipRow({required this.icon, required this.text});
  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.ember),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: TextStyle(fontSize: 12, color: AppColors.secondaryText, height: 1.4))),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 74 — CASH AT RESTAURANT
// ═══════════════════════════════════════════════════════════════════════════════

class CashAtRestaurantScreen extends StatelessWidget {
  const CashAtRestaurantScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text('Cash at Restaurant', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          Center(
            child: Container(
              width: 100,
              height: 100,
              margin: const EdgeInsets.only(bottom: 20),
              decoration: BoxDecoration(
                color: AppColors.ember.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.storefront_rounded, size: 52, color: AppColors.ember),
            ),
          ),
          Center(
            child: Text('Pay at the Counter', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primaryText)),
          ),
          const SizedBox(height: 6),
          Center(
            child: Text(
              'Your order will be ready. Pay when you arrive or collect.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: AppColors.secondaryText, height: 1.4),
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd]),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                const Text('Amount to Pay', style: TextStyle(color: AppColors.lightText, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('${cart.total} ETB', style: TextStyle(color: AppColors.primaryTextColor, fontSize: 36, fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          if (cart.restaurant != null)
            _CheckoutSectionCard(
              title: 'Restaurant',
              icon: Icons.restaurant_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cart.restaurant!.name, style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.primaryText)),
                  const SizedBox(height: 4),
                  Text(cart.restaurant!.cuisine, style: TextStyle(fontSize: 12, color: AppColors.secondaryText)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(cart.orderType.icon, size: 14, color: AppColors.ember),
                      const SizedBox(width: 6),
                      Text(cart.orderType.title, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.ember)),
                    ],
                  ),
                ],
              ),
            ),
          _CheckoutSectionCard(
            title: 'Price Breakdown',
            icon: Icons.receipt_long_rounded,
            child: Column(
              children: [
                _PriceRow(label: 'Subtotal', value: '${cart.subtotal} ETB'),
                _PriceRow(label: 'Service Fee', value: '${cart.serviceFee} ETB'),
                if (cart.couponDiscount > 0)
                  _PriceRow(label: 'Coupon Discount', value: '-${cart.couponDiscount} ETB', isDiscount: true),
                const Divider(height: 20),
                _PriceRow(label: 'Total', value: '${cart.total} ETB', isTotal: true),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          boxShadow: [BoxShadow(color: AppColors.primaryText.withOpacity(0.08), blurRadius: 16, offset: const Offset(0, -4))],
        ),
        child: PrimaryButton(
          label: 'Review Order',
          onPressed: () => Navigator.push(context, AppRoutes.feature(const OrderReviewScreen())),
        ),
      ),
    );
  }
}
