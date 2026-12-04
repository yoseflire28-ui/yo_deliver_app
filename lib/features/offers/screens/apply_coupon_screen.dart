part of '../../../app/app.dart';

class ApplyCouponScreen extends StatefulWidget {
  const ApplyCouponScreen({super.key, this.initialCoupon});
  final PromotionCoupon? initialCoupon;

  @override
  State<ApplyCouponScreen> createState() => _ApplyCouponScreenState();
}

class _ApplyCouponScreenState extends State<ApplyCouponScreen> {
  late final TextEditingController _codeController;
  PromotionCoupon? _coupon;
  String? _message;
  bool _isError = false;

  @override
  void initState() {
    super.initState();
    _coupon = widget.initialCoupon;
    _codeController = TextEditingController(
      text: widget.initialCoupon?.code ?? '',
    );
  }

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final coupon = _coupon;
    final currentEligibility = coupon == null
        ? null
        : _eligibilityMessage(coupon);
    final eligible = coupon != null && currentEligibility == null;
    final isCurrentlyApplied =
        coupon != null && _appliedCouponCode == coupon.code;
    final discount = coupon == null
        ? 0
        : coupon.type == CouponType.freeDelivery
        ? 0
        : coupon.discountFor(_cartTotal);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Apply Coupon'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Enter a coupon code',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          Text(
            'Your coupon will be checked against the current cart.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 18),
          TextField(
            controller: _codeController,
            textCapitalization: TextCapitalization.characters,
            onChanged: (_) => setState(() {
              _message = null;
              _coupon = null;
            }),
            decoration: yoInput(
              'Enter code',
              prefix: Icon(
                Icons.confirmation_number_outlined,
                color: AppColors.secondaryText,
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _checkCoupon,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.cardSurface,
              foregroundColor: AppColors.primaryTextColor,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text('Check coupon'),
          ),
          if (_message != null ||
              currentEligibility != null ||
              isCurrentlyApplied) ...[
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                _message ??
                    (isCurrentlyApplied
                        ? 'This coupon is applied to your order.'
                        : currentEligibility!),
                style: TextStyle(
                  color:
                      _isError ||
                          currentEligibility != null &&
                              !eligible &&
                              !isCurrentlyApplied
                      ? AppColors.deepOrange
                      : AppColors.primaryTextColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
          if (coupon != null) ...[
            const SizedBox(height: 18),
            PromotionCouponCard(
              coupon: coupon,
              onCopy: () => _copyCoupon(context, coupon),
              onDetails: () => Navigator.push(
                context,
                AppRoutes.feature(CouponDetailsScreen(coupon: coupon)),
              ),
              status: isCurrentlyApplied
                  ? 'Applied'
                  : eligible
                  ? 'Ready to apply'
                  : 'Not eligible',
            ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  _CouponPriceRow(label: 'Cart subtotal', amount: _cartTotal),
                  const SizedBox(height: 9),
                  _CouponPriceRow(
                    label: coupon.type == CouponType.freeDelivery
                        ? 'Delivery discount'
                        : 'Coupon savings',
                    amount: coupon.type == CouponType.freeDelivery
                        ? 0
                        : discount,
                    isDiscount: true,
                  ),
                ],
              ),
            ),
            if (isCurrentlyApplied) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: _removeCoupon,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.deepOrange,
                  side: const BorderSide(color: AppColors.lightOrange),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Remove coupon'),
              ),
            ] else if (eligible) ...[
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _applyCoupon,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.ember,
                  foregroundColor: AppColors.primaryTextColor,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Apply to order'),
              ),
            ],
          ],
        ],
      ),
    );
  }

  String? _eligibilityMessage(PromotionCoupon coupon) {
    if (coupon.isExpired) return 'This coupon has expired.';
    if (coupon.isUsed) return 'This coupon has already been used.';
    if (_cartTotal < coupon.minimumOrder) {
      return 'Add ${coupon.minimumOrder - _cartTotal} ETB more to meet the minimum order.';
    }
    if (coupon.restaurantIndex != null &&
        _cartRestaurantName != _restaurants[coupon.restaurantIndex!].name) {
      return 'This coupon is only valid at ${_restaurants[coupon.restaurantIndex!].name}.';
    }
    return null;
  }

  void _checkCoupon() {
    final code = _codeController.text.trim().toUpperCase();
    final matches = _promotionCoupons.where(
      (coupon) => coupon.code.toUpperCase() == code,
    );
    if (matches.isEmpty) {
      setState(() {
        _coupon = null;
        _isError = true;
        _message =
            'We could not find that coupon code. Please check and try again.';
      });
      return;
    }
    final coupon = matches.first;
    final eligibilityMessage = _eligibilityMessage(coupon);
    final isCurrentlyApplied = _appliedCouponCode == coupon.code;
    setState(() {
      _coupon = coupon;
      _isError = eligibilityMessage != null;
      _message =
          eligibilityMessage ??
          (isCurrentlyApplied
              ? 'This coupon is applied to your order.'
              : 'Coupon is valid for this order.');
    });
  }

  void _applyCoupon() {
    final coupon = _coupon;
    if (coupon == null) return;
    final eligibilityMessage = _eligibilityMessage(coupon);
    if (eligibilityMessage != null) {
      setState(() {
        _isError = true;
        _message = eligibilityMessage;
      });
      return;
    }
    setState(() {
      _appliedCouponCode = coupon.code;
      _appliedCouponDiscount = coupon.type == CouponType.freeDelivery
          ? 0
          : coupon.discountFor(_cartTotal);
      _appliedFreeDelivery = coupon.type == CouponType.freeDelivery;
      _isError = false;
      _message = '${coupon.code} has been applied to your order.';
    });
  }

  void _removeCoupon() {
    setState(() {
      _appliedCouponCode = null;
      _appliedCouponDiscount = 0;
      _appliedFreeDelivery = false;
      _isError = false;
      _message = 'Coupon removed from your order.';
    });
  }
}

class _CouponPriceRow extends StatelessWidget {
  const _CouponPriceRow({
    required this.label,
    required this.amount,
    this.isDiscount = false,
  });
  final String label;
  final int amount;
  final bool isDiscount;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: AppColors.secondaryText),
          ),
        ),
        Text(
          '${isDiscount ? '−' : ''}$amount ETB',
          style: TextStyle(
            color: isDiscount ? AppColors.deepOrange : AppColors.primaryText,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
