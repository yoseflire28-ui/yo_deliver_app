part of '../../../app/app.dart';

class PromotionOfferCard extends StatelessWidget {
  const PromotionOfferCard({
    super.key,
    required this.offer,
    required this.onTap,
    this.showRestaurant = true,
  });

  final PromotionOffer offer;
  final VoidCallback onTap;
  final bool showRestaurant;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 10,
              offset: Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 142,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    offer.image,
                    fit: BoxFit.cover,
                    color: offer.isExpired
                        ? AppColors.mutedText.withValues(alpha: 0.53)
                        : null,
                    colorBlendMode: offer.isExpired
                        ? BlendMode.saturation
                        : null,
                    errorBuilder: (_, _, _) => ColoredBox(
                      color: AppColors.lightOrange,
                      child: Icon(
                        Icons.local_offer_rounded,
                        color: AppColors.primaryTextColor,
                        size: 40,
                      ),
                    ),
                  ),
                  Positioned(
                    left: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: offer.isExpired
                            ? AppColors.secondaryText
                            : AppColors.ember,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        offer.isExpired ? 'Expired' : offer.discount,
                        style: TextStyle(
                          color: AppColors.primaryTextColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    right: 12,
                    top: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Text(
                        offer.expires,
                        style: const TextStyle(
                          color: AppColors.lightText,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    offer.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (showRestaurant) ...[
                    const SizedBox(height: 4),
                    Text(
                      offer.restaurant.name,
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                  const SizedBox(height: 7),
                  Text(
                    offer.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    offer.isExpired ? 'Offer ended' : 'View details  →',
                    style: TextStyle(
                      color: offer.isExpired
                          ? AppColors.secondaryText
                          : AppColors.deepOrange,
                      fontWeight: FontWeight.w800,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PromotionCouponCard extends StatelessWidget {
  const PromotionCouponCard({
    super.key,
    required this.coupon,
    required this.onDetails,
    required this.onCopy,
    this.onApply,
    this.status,
  });

  final PromotionCoupon coupon;
  final VoidCallback onDetails;
  final VoidCallback onCopy;
  final VoidCallback? onApply;
  final String? status;

  @override
  Widget build(BuildContext context) {
    final inactive = coupon.isExpired || coupon.isUsed;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x10000000),
            blurRadius: 9,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 104,
            constraints: const BoxConstraints(minHeight: 128),
            decoration: BoxDecoration(
              color: inactive ? AppColors.secondaryText : AppColors.cardSurface,
              borderRadius: const BorderRadius.horizontal(
                left: Radius.circular(18),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.confirmation_number_outlined,
                  color: AppColors.lightOrange,
                  size: 26,
                ),
                const SizedBox(height: 7),
                Text(
                  coupon.discountLabel,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.primaryTextColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          coupon.code,
                          style: TextStyle(
                            color: inactive
                                ? AppColors.secondaryText
                                : AppColors.deepOrange,
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.6,
                          ),
                        ),
                      ),
                      if (status != null)
                        Text(
                          status!,
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    coupon.title,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    coupon.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Min. ${coupon.minimumOrder} ETB • Expires ${coupon.expires}',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    children: [
                      _CouponAction(label: 'Copy code', onTap: onCopy),
                      _CouponAction(label: 'Details', onTap: onDetails),
                      if (onApply != null && !inactive)
                        _CouponAction(
                          label: 'Apply',
                          onTap: onApply!,
                          primary: true,
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CouponAction extends StatelessWidget {
  const _CouponAction({
    required this.label,
    required this.onTap,
    this.primary = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: primary ? AppColors.ember : AppColors.background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: primary ? AppColors.primaryTextColor : AppColors.deepOrange,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}

class DiscountedFoodCard extends StatelessWidget {
  const DiscountedFoodCard({
    super.key,
    required this.discount,
    required this.onTap,
  });

  final DiscountedFood discount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final food = discount.food;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 132,
        margin: const EdgeInsets.only(bottom: 12),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x10000000),
              blurRadius: 9,
              offset: Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            SizedBox(
              width: 122,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    food.image,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) =>
                        const ColoredBox(color: AppColors.lightOrange),
                  ),
                  Positioned(
                    left: 7,
                    top: 7,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.ember,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '${discount.discountPercent}% OFF',
                        style: TextStyle(
                          color: AppColors.primaryTextColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      food.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      discount.restaurant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          '${discount.discountedPrice} ETB',
                          style: const TextStyle(
                            color: AppColors.deepOrange,
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${discount.originalPrice}',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 11,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.rating,
                        ),
                        Text(
                          food.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      discount.restaurant.open
                          ? 'Available • View food  →'
                          : 'Currently unavailable',
                      style: TextStyle(
                        color: discount.restaurant.open
                            ? AppColors.deepOrange
                            : AppColors.secondaryText,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class OfferSectionHeader extends StatelessWidget {
  const OfferSectionHeader({
    super.key,
    required this.title,
    required this.actionLabel,
    required this.onAction,
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
        ),
        TextButton(
          onPressed: onAction,
          child: Text(
            actionLabel,
            style: const TextStyle(
              color: AppColors.ember,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    );
  }
}
