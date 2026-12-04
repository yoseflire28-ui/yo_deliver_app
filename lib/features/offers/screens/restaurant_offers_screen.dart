part of '../../../app/app.dart';

class Phase4RestaurantOffersScreen extends StatelessWidget {
  const Phase4RestaurantOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final offers = _promotionOffers
        .where(
          (offer) =>
              !offer.isExpired && offer.restaurantIndex < _restaurants.length,
        )
        .toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Restaurant Offers'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Discover deals available at your favorite local restaurants.',
            style: TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 16),
          for (final offer in offers)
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
        ],
      ),
    );
  }
}
