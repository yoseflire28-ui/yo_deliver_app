part of '../../../app/app.dart';

class MyCouponsScreen extends StatelessWidget {
  const MyCouponsScreen({super.key, required this.isGuest});
  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    if (isGuest) {
      return Scaffold(
        appBar: AppBar(title: const Text('My Coupons')),
        body: SafeArea(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.confirmation_number_outlined,
                    color: AppColors.ember,
                    size: 58,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Sign in to save your coupons',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your saved, used, and expired coupons will be here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                      AppRoutes.onboarding(const SignInScreen()),
                      (_) => false,
                    ),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.ember,
                      foregroundColor: AppColors.primaryTextColor,
                    ),
                    child: const Text('Sign In'),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Coupons'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Your coupon collection',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 6),
          Text(
            'Available, used, and expired coupons.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 16),
          for (final coupon in _promotionCoupons)
            PromotionCouponCard(
              coupon: coupon,
              onCopy: () => _copyCoupon(context, coupon),
              onDetails: () => Navigator.push(
                context,
                AppRoutes.feature(CouponDetailsScreen(coupon: coupon)),
              ),
              onApply: coupon.isExpired || coupon.isUsed
                  ? null
                  : () => Navigator.push(
                      context,
                      AppRoutes.feature(
                        ApplyCouponScreen(initialCoupon: coupon),
                      ),
                    ),
              status: coupon.isExpired
                  ? 'Expired'
                  : coupon.isUsed
                  ? 'Used'
                  : 'Available',
            ),
        ],
      ),
    );
  }
}
