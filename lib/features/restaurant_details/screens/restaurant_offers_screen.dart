part of '../../../app/app.dart';

class RestaurantOffersScreen extends StatelessWidget {
  const RestaurantOffersScreen({super.key, required this.restaurant});
  final PhaseRestaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text('${restaurant.name} offers'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          for (final offer in const [
            (
              '15% off',
              'Save on your first order from this restaurant.',
              'Valid until Nov 30',
            ),
            (
              'Free delivery',
              'No delivery fee for orders above 300 ETB.',
              'Valid until Dec 15',
            ),
          ])
            Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.ember,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      offer.$1,
                      style: TextStyle(
                        color: AppColors.primaryTextColor,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    offer.$2,
                    style: TextStyle(
                      color: AppColors.primaryTextColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    offer.$3,
                    style: const TextStyle(
                      color: AppColors.lightText,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      AppRoutes.feature(
                        RestaurantMenuScreen(restaurant: restaurant),
                      ),
                    ),
                    child: const Text(
                      'Browse menu',
                      style: TextStyle(
                        color: AppColors.lightOrange,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
