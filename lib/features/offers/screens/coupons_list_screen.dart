part of '../../../app/app.dart';

class CouponsListScreen extends StatelessWidget {
  const CouponsListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final coupons = _promotionCoupons.where(
      (coupon) => !coupon.isExpired && !coupon.isUsed,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Available Coupons'),
        leading: const BackButton(),
        actions: [
          IconButton(
            tooltip: 'My Coupons',
            onPressed: () => Navigator.push(
              context,
              AppRoutes.feature(const MyCouponsScreen(isGuest: false)),
            ),
            icon: const Icon(Icons.bookmark_border_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Text(
              'Choose a coupon and apply it to an eligible order.',
              style: TextStyle(
                color: AppColors.deepOrange,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: 16),
          for (final coupon in coupons)
            PromotionCouponCard(
              coupon: coupon,
              onCopy: () => _copyCoupon(context, coupon),
              onDetails: () => Navigator.push(
                context,
                AppRoutes.feature(CouponDetailsScreen(coupon: coupon)),
              ),
              onApply: () => Navigator.push(
                context,
                AppRoutes.feature(ApplyCouponScreen(initialCoupon: coupon)),
              ),
            ),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              AppRoutes.feature(const MyCouponsScreen(isGuest: false)),
            ),
            child: const Text(
              'View used and expired coupons',
              style: TextStyle(color: AppColors.deepOrange),
            ),
          ),
        ],
      ),
    );
  }
}
