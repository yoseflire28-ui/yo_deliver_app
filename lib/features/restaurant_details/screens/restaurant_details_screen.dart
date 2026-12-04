part of '../../../app/app.dart';

class RestaurantDetailsScreen extends StatelessWidget {
  const RestaurantDetailsScreen({super.key, required this.restaurant});
  final PhaseRestaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(restaurant.name),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.network(
              restaurant.image,
              height: 190,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) =>
                  const ColoredBox(color: AppColors.lightOrange),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            restaurant.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.star_rounded, color: AppColors.rating, size: 20),
              Text(' ${restaurant.rating} (${restaurant.reviews} reviews)'),
              const Spacer(),
              Text(
                restaurant.open ? 'Open' : 'Closed',
                style: TextStyle(
                  color: restaurant.open
                      ? AppColors.deepOrange
                      : AppColors.secondaryText,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Text(
              'A welcoming Hossana restaurant serving fresh local flavors and traditional Ethiopian dishes with warm, friendly service.',
              style: TextStyle(color: AppColors.secondaryText, height: 1.5),
            ),
          ),
          const SizedBox(height: 14),
          const _InfoRow(
            icon: Icons.location_on_outlined,
            label: 'Location',
            value: 'Hossana, Ethiopia',
          ),
          _InfoRow(
            icon: Icons.access_time_rounded,
            label: 'Opening hours',
            value: restaurant.open
                ? 'Hours are not available'
                : 'Currently closed; hours are not available',
          ),
          const _InfoRow(
            icon: Icons.phone_outlined,
            label: 'Contact',
            value: '+251 9XX XXX XXX',
          ),
          const _InfoRow(
            icon: Icons.delivery_dining_rounded,
            label: 'Delivery',
            value: '20–40 minutes',
          ),
          const SizedBox(height: 8),
          const Text(
            'Restaurant services',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 8,
            children: [
              _ServiceChip('Delivery'),
              _ServiceChip('Dine-in'),
              _ServiceChip('Pickup'),
            ],
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'View Menu',
            onPressed: () => Navigator.push(
              context,
              AppRoutes.feature(RestaurantMenuScreen(restaurant: restaurant)),
            ),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Restaurant Reviews',
            onPressed: () => Navigator.push(
              context,
              AppRoutes.feature(
                RestaurantReviewsScreen(restaurant: restaurant),
              ),
            ),
          ),
          const SizedBox(height: 10),
          SecondaryButton(
            label: 'Restaurant Offers',
            onPressed: () => Navigator.push(
              context,
              AppRoutes.feature(RestaurantOffersScreen(restaurant: restaurant)),
            ),
          ),
        ],
      ),
    );
  }
}
