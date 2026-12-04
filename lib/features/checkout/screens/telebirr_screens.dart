part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 75 — TELEBIRR PAYMENT
// ═══════════════════════════════════════════════════════════════════════════════

class TelebirrPaymentScreen extends StatefulWidget {
  const TelebirrPaymentScreen({super.key});

  @override
  State<TelebirrPaymentScreen> createState() => _TelebirrPaymentScreenState();
}

class _TelebirrPaymentScreenState extends State<TelebirrPaymentScreen> {
  final _phoneCtrl = TextEditingController(text: '+251 912 345 678');
  final _checkout = CheckoutService.instance;
  bool _processing = false;

  @override
  void dispose() {
    _phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    final phone = _phoneCtrl.text.trim();
    if (phone.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Enter your Telebirr phone number.')));
      return;
    }
    _checkout.setTelebirrPhone(phone);
    _checkout.setPaymentStatus(PaymentStatus.processing);
    // Navigate to processing screen
    Navigator.push(context, AppRoutes.feature(const PaymentProcessingScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text('Telebirr Payment', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText)),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 120),
        children: [
          // Telebirr brand card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF1B5E20),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: AppColors.cardSurface.withOpacity(0.15), shape: BoxShape.circle),
                      child: Icon(Icons.phone_android_rounded, color: AppColors.primaryTextColor, size: 28),
                    ),
                    const SizedBox(width: 12),
                    Text('Telebirr', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.primaryTextColor)),
                  ],
                ),
                const SizedBox(height: 14),
                Text('${cart.total} ETB', style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: AppColors.primaryTextColor)),
                const SizedBox(height: 4),
                const Text('Mobile Money Payment', style: TextStyle(fontSize: 12, color: Colors.white70)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          // Phone input
          Text('Telebirr Phone Number', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.secondaryText)),
          const SizedBox(height: 8),
          TextField(
            controller: _phoneCtrl,
            keyboardType: TextInputType.phone,
            decoration: yoInput('Phone number', hint: '+251 9XX XXX XXX').copyWith(
              prefixIcon: const Icon(Icons.phone_android_rounded, color: AppColors.ember),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'You will receive an OTP or push notification from Telebirr to confirm payment.',
            style: TextStyle(fontSize: 11, color: AppColors.secondaryText, height: 1.4),
          ),
          const SizedBox(height: 20),
          // Safety note
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.info_outline_rounded, size: 18, color: AppColors.ember),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Telebirr will send a secure push notification to your phone to authorize payment.',
                    style: TextStyle(fontSize: 11, color: AppColors.secondaryText, height: 1.4),
                  ),
                ),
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
          label: 'Pay with Telebirr',
          onPressed: _processing ? null : _pay,
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 76 — PAYMENT PROCESSING
// ═══════════════════════════════════════════════════════════════════════════════

class PaymentProcessingScreen extends StatefulWidget {
  const PaymentProcessingScreen({super.key});

  @override
  State<PaymentProcessingScreen> createState() => _PaymentProcessingScreenState();
}

class _PaymentProcessingScreenState extends State<PaymentProcessingScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotCtrl;
  String _paymentRef = '';

  @override
  void initState() {
    super.initState();
    _rotCtrl = AnimationController(vsync: this, duration: const Duration(seconds: 2))..repeat();
    _paymentRef = MockPaymentService.instance.generateRef();
    _processPayment();
  }

  @override
  void dispose() {
    _rotCtrl.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    final cart = CartService.instance;
    final checkout = CheckoutService.instance;
    final payment = MockPaymentService.instance;

    final status = await payment.simulatePayment(checkout.paymentMethod, cart.total);
    checkout.setPaymentStatus(status);

    if (!mounted) return;

    await Future<void>.delayed(const Duration(milliseconds: 400));

    if (!mounted) return;
    if (status == PaymentStatus.success) {
      Navigator.pushReplacement(context, AppRoutes.feature(OrderReviewScreen(paymentRef: _paymentRef)));
    } else if (status == PaymentStatus.failed) {
      Navigator.pushReplacement(context, AppRoutes.feature(const PaymentFailedScreen(reason: 'Payment was declined. Please check your Telebirr balance and try again.')));
    } else {
      Navigator.pushReplacement(context, AppRoutes.feature(const PaymentFailedScreen(reason: 'Payment was cancelled. No amount was charged.')));
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = CartService.instance;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            // Animated ring
            SizedBox(
              width: 120,
              height: 120,
              child: AnimatedBuilder(
                animation: _rotCtrl,
                builder: (_, child) => Transform.rotate(
                  angle: _rotCtrl.value * 2 * 3.14159,
                  child: child,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: SweepGradient(
                      colors: [AppColors.ember, AppColors.ember.withOpacity(0.1)],
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Container(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: AppColors.background),
                      child: const Icon(Icons.phone_android_rounded, size: 48, color: AppColors.ember),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text('Processing Payment', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: AppColors.primaryText)),
            const SizedBox(height: 10),
            Text('${cart.total} ETB', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: AppColors.ember)),
            const SizedBox(height: 10),
            Text('Please do not close the app...', style: TextStyle(fontSize: 13, color: AppColors.secondaryText)),
            const SizedBox(height: 20),
            Text('Ref: $_paymentRef', style: TextStyle(fontSize: 11, color: AppColors.secondaryText, fontFamily: 'monospace')),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 77 — PAYMENT FAILED
// ═══════════════════════════════════════════════════════════════════════════════

class PaymentFailedScreen extends StatelessWidget {
  const PaymentFailedScreen({super.key, required this.reason});
  final String reason;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: AppColors.deepOrange.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.error_rounded, size: 56, color: AppColors.deepOrange),
              ),
              const SizedBox(height: 20),
              Text('Payment Failed', style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.primaryText)),
              const SizedBox(height: 12),
              Text(
                reason,
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 14, color: AppColors.secondaryText, height: 1.5),
              ),
              const SizedBox(height: 32),
              PrimaryButton(
                label: 'Try Again',
                onPressed: () => Navigator.pop(context),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: () {
                  // Go back to payment method selection
                  Navigator.popUntil(context, (route) {
                    return route.settings.name == 'payment_method' || route.isFirst;
                  });
                  Navigator.pushReplacement(context, AppRoutes.feature(const PaymentMethodScreen()));
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.ember,
                  side: const BorderSide(color: AppColors.ember, width: 1.5),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  minimumSize: const Size(double.infinity, 52),
                ),
                child: const Text('Change Payment Method', style: TextStyle(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => _selectMainTabFromInnerFlow(context, 0),
                child: Text('Back to Home', style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w700)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
