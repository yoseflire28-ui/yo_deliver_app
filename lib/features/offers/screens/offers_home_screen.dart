part of '../../../app/app.dart';

class OffersHomeScreen extends StatelessWidget {
  const OffersHomeScreen({super.key, required this.isGuest});
  final bool isGuest;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Offers & Promotions',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
        ),
        backgroundColor: AppColors.background,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: () => Navigator.push(
              context,
              AppRoutes.feature(const PromotionHistoryScreen()),
            ),
            icon: const Icon(Icons.notifications_none_rounded),
          ),
        ],
      ),
      body: ListView(
        key: const PageStorageKey<String>('offers-home-scroll'),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          _FeaturedPromotionBanner(
            onTap: () => Navigator.push(
              context,
              AppRoutes.feature(
                OfferDetailsScreen(offer: _promotionOffers.first),
              ),
            ),
            onExplore: () => Navigator.push(
              context,
              AppRoutes.feature(const FeaturedOffersScreen()),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Save on your next favorite',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 12),
          GridView(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisExtent: 96,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _OfferQuickLink(
                title: 'Featured offers',
                icon: Icons.local_fire_department_outlined,
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(const FeaturedOffersScreen()),
                ),
              ),
              _OfferQuickLink(
                title: 'Restaurants',
                icon: Icons.storefront_outlined,
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(const Phase4RestaurantOffersScreen()),
                ),
              ),
              _OfferQuickLink(
                title: 'Food discounts',
                icon: Icons.restaurant_menu_rounded,
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(const FoodDiscountsScreen()),
                ),
              ),
              _OfferQuickLink(
                title: 'Coupons',
                icon: Icons.confirmation_number_outlined,
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(const CouponsListScreen()),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          OfferSectionHeader(
            title: 'Featured Offers',
            actionLabel: 'See all',
            onAction: () => Navigator.push(
              context,
              AppRoutes.feature(const FeaturedOffersScreen()),
            ),
          ),
          PromotionOfferCard(
            offer: _promotionOffers[0],
            onTap: () => Navigator.push(
              context,
              AppRoutes.feature(OfferDetailsScreen(offer: _promotionOffers[0])),
            ),
          ),
          const SizedBox(height: 16),
          OfferSectionHeader(
            title: 'Restaurant Offers',
            actionLabel: 'View all',
            onAction: () => Navigator.push(
              context,
              AppRoutes.feature(const Phase4RestaurantOffersScreen()),
            ),
          ),
          PromotionOfferCard(
            offer: _promotionOffers[2],
            onTap: () => Navigator.push(
              context,
              AppRoutes.feature(OfferDetailsScreen(offer: _promotionOffers[2])),
            ),
          ),
          const SizedBox(height: 16),
          OfferSectionHeader(
            title: 'Food Discounts',
            actionLabel: 'View all',
            onAction: () => Navigator.push(
              context,
              AppRoutes.feature(const FoodDiscountsScreen()),
            ),
          ),
          DiscountedFoodCard(
            discount: _discountedFoods[0],
            onTap: () => _openDiscountedFood(context, _discountedFoods[0]),
          ),
          OfferSectionHeader(
            title: 'Coupons for you',
            actionLabel: 'All coupons',
            onAction: () => Navigator.push(
              context,
              AppRoutes.feature(const CouponsListScreen()),
            ),
          ),
          PromotionCouponCard(
            coupon: _promotionCoupons.first,
            onCopy: () => _copyCoupon(context, _promotionCoupons.first),
            onDetails: () => Navigator.push(
              context,
              AppRoutes.feature(
                CouponDetailsScreen(coupon: _promotionCoupons.first),
              ),
            ),
            onApply: () => Navigator.push(
              context,
              AppRoutes.feature(
                ApplyCouponScreen(initialCoupon: _promotionCoupons.first),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: _OfferShortcut(
                  title: 'My Coupons',
                  icon: Icons.confirmation_number_outlined,
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(MyCouponsScreen(isGuest: isGuest)),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _OfferShortcut(
                  title: 'Promotion history',
                  icon: Icons.history_rounded,
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const PromotionHistoryScreen()),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              AppRoutes.feature(const ExpiredOffersScreen()),
            ),
            child: Text(
              'View expired offers',
              style: TextStyle(
                color: AppColors.secondaryText,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FeaturedPromotionBanner extends StatelessWidget {
  const _FeaturedPromotionBanner({
    required this.onTap,
    required this.onExplore,
  });
  final VoidCallback onTap;
  final VoidCallback onExplore;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 214,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                'https://images.unsplash.com/photo-1555939594-58d7cb561ad1?w=800&fit=crop&auto=format',
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: AppColors.lightOrange),
              ),
              const ColoredBox(color: Color(0x88000000)),
              Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.ember,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'LIMITED-TIME DEAL',
                        style: TextStyle(
                          color: AppColors.primaryTextColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Text(
                      'Enjoy Your Favorite\nFood for Less!',
                      style: TextStyle(
                        color: AppColors.primaryTextColor,
                        fontSize: 22,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Up to 40% OFF',
                      style: TextStyle(
                        color: AppColors.lightOrange,
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: onExplore,
                        child: Text(
                          'Explore offers  →',
                          style: TextStyle(
                            color: AppColors.primaryTextColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferQuickLink extends StatelessWidget {
  const _OfferQuickLink({
    required this.title,
    required this.icon,
    required this.onTap,
  });
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: AppColors.ember, size: 23),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OfferShortcut extends StatelessWidget {
  const _OfferShortcut({
    required this.title,
    required this.icon,
    required this.onTap,
  });
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.deepOrange,
        side: const BorderSide(color: AppColors.lightOrange),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      icon: Icon(icon, size: 18),
      label: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800),
      ),
    );
  }
}

void _openDiscountedFood(BuildContext context, DiscountedFood discount) {
  Navigator.push(
    context,
    AppRoutes.feature(
      FoodDetailsScreen(food: discount.food, restaurant: discount.restaurant),
    ),
  );
}

void _copyCoupon(BuildContext context, PromotionCoupon coupon) {
  Clipboard.setData(ClipboardData(text: coupon.code));
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text('${coupon.code} copied'),
      backgroundColor: AppColors.cardSurface,
    ),
  );
}
