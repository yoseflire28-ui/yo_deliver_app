part of '../../../app/app.dart';

class FeaturedOffersScreen extends StatelessWidget {
  const FeaturedOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final offers = _promotionOffers.where((offer) => !offer.isExpired).toList();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Featured Offers'),
        leading: const BackButton(),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            'Handpicked savings from restaurants around Hossana.',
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
