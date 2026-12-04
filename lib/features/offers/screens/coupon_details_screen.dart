part of '../../../app/app.dart';

class CouponDetailsScreen extends StatelessWidget {
  const CouponDetailsScreen({super.key, required this.coupon});
  final PromotionCoupon coupon;

  @override
  Widget build(BuildContext context) {
    final inactive = coupon.isExpired || coupon.isUsed;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupon Details'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.discountLabel,
                  style: const TextStyle(
                    color: AppColors.lightOrange,
                    fontSize: 25,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        coupon.code,
                        style: TextStyle(
                          color: AppColors.primaryTextColor,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Copy coupon code',
                      onPressed: () => _copyCoupon(context, coupon),
                      color: AppColors.cardSurface,
                      icon: const Icon(Icons.copy_rounded),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Text(
            coupon.title,
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 7),
          Text(
            coupon.description,
            style: TextStyle(color: AppColors.secondaryText, height: 1.5),
          ),
          const SizedBox(height: 18),
          _OfferDetailRow(
            icon: Icons.storefront_outlined,
            title: 'Where to use',
            value: coupon.eligibility,
          ),
          _OfferDetailRow(
            icon: Icons.shopping_basket_outlined,
            title: 'Minimum order',
            value: '${coupon.minimumOrder} ETB',
          ),
          _OfferDetailRow(
            icon: Icons.event_outlined,
            title: 'Expires',
            value: coupon.expires,
          ),
          if (coupon.isExpired || coupon.isUsed)
            Padding(
              padding: const EdgeInsets.only(top: 14),
              child: Text(
                coupon.isExpired
                    ? 'This coupon has expired.'
                    : 'This coupon has already been used.',
                style: TextStyle(
                  color: AppColors.secondaryText,
                  fontWeight: FontWeight.w700,
                ),
              ),
            )
          else ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: inactive
                  ? null
                  : () => Navigator.push(
                      context,
                      AppRoutes.feature(
                        ApplyCouponScreen(initialCoupon: coupon),
                      ),
                    ),
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ember,
                foregroundColor: AppColors.primaryTextColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text('Apply coupon'),
            ),
          ],
        ],
      ),
    );
  }
}
