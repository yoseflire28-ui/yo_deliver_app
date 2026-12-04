part of '../../../app/app.dart';

class ExpiredOffersScreen extends StatelessWidget {
  const ExpiredOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final expiredOffers = _promotionOffers.where((offer) => offer.isExpired);
    final expiredCoupons = _promotionCoupons.where(
      (coupon) => coupon.isExpired,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text('Expired Offers'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'These promotions have ended. Their details are here for reference only.',
            style: TextStyle(color: AppColors.secondaryText, height: 1.4),
          ),
          const SizedBox(height: 16),
          for (final offer in expiredOffers)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: PromotionOfferCard(
                offer: offer,
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(OfferDetailsScreen(offer: offer)),
                ),
              ),
            ),
          for (final coupon in expiredCoupons)
            PromotionCouponCard(
              coupon: coupon,
              status: 'Expired',
              onCopy: () => _copyCoupon(context, coupon),
              onDetails: () => Navigator.push(
                context,
                AppRoutes.feature(CouponDetailsScreen(coupon: coupon)),
              ),
            ),
        ],
      ),
    );
  }
}
