part of '../../../app/app.dart';

class OfferDetailsScreen extends StatelessWidget {
  const OfferDetailsScreen({super.key, required this.offer});
  final PromotionOffer offer;

  @override
  Widget build(BuildContext context) {
    final restaurant = offer.restaurant;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Offer Details'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.network(
              offer.image,
              height: 220,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => SizedBox(
                height: 220,
                child: ColoredBox(
                  color: AppColors.lightOrange,
                  child: Icon(
                    Icons.local_offer_rounded,
                    color: AppColors.primaryTextColor,
                    size: 52,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: offer.isExpired
                  ? AppColors.secondaryText
                  : AppColors.background,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              offer.isExpired ? 'Expired' : offer.discount,
              style: TextStyle(
                color: offer.isExpired ? AppColors.primaryTextColor : AppColors.deepOrange,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            offer.title,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            offer.description,
            style: TextStyle(color: AppColors.secondaryText, height: 1.5),
          ),
          const SizedBox(height: 18),
          _OfferDetailRow(
            icon: Icons.storefront_outlined,
            title: 'Restaurant',
            value: restaurant.name,
          ),
          _OfferDetailRow(
            icon: Icons.shopping_basket_outlined,
            title: 'Minimum order',
            value: '${offer.minimumOrder} ETB',
          ),
          _OfferDetailRow(
            icon: Icons.event_outlined,
            title: 'Valid until',
            value: offer.expires,
          ),
          if (!offer.isExpired) ...[
            const SizedBox(height: 16),
            FilledButton(
              onPressed: restaurant.open
                  ? () => Navigator.push(
                      context,
                      AppRoutes.feature(
                        RestaurantMenuScreen(restaurant: restaurant),
                      ),
                    )
                  : null,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ember,
                foregroundColor: AppColors.primaryTextColor,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                restaurant.open
                    ? 'Order from ${restaurant.name}'
                    : 'Restaurant closed',
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OfferDetailRow extends StatelessWidget {
  const _OfferDetailRow({
    required this.icon,
    required this.title,
    required this.value,
  });
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        children: [
          Icon(icon, color: AppColors.ember, size: 21),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              title,
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
