part of '../../../app/app.dart';

class RestaurantInformationScreen extends StatefulWidget {
  const RestaurantInformationScreen(this.restaurant, {super.key});
  final PhaseRestaurant restaurant;

  @override
  State<RestaurantInformationScreen> createState() =>
      _RestaurantInformationScreenState();
}

class _RestaurantInformationScreenState
    extends State<RestaurantInformationScreen> {
  bool _favorite = false;

  @override
  Widget build(BuildContext context) {
    final restaurant = widget.restaurant;
    if (!restaurant.isAvailable) {
      return RestaurantUnavailableView(restaurant: restaurant);
    }
    if (!restaurant.open) {
      return RestaurantClosedScreen(restaurant: restaurant);
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 250,
            pinned: true,
            backgroundColor: AppColors.background,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: CircleAvatar(
                backgroundColor: AppColors.cardSurface,
                child: BackButton(onPressed: () => Navigator.pop(context)),
              ),
            ),
            actions: [
              Padding(
                padding: const EdgeInsets.all(6),
                child: CircleAvatar(
                  backgroundColor: AppColors.cardSurface,
                  child: IconButton(
                    icon: Icon(
                      _favorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: AppColors.ember,
                    ),
                    onPressed: () => setState(() => _favorite = !_favorite),
                  ),
                ),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                restaurant.image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: AppColors.lightOrange),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          restaurant.name,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.ember),
                        ),
                        child: const Text(
                          'Open',
                          style: TextStyle(
                            color: AppColors.deepOrange,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    restaurant.cuisine,
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.rating,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${restaurant.rating}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        ' (${restaurant.reviews} reviews)',
                        style: TextStyle(color: AppColors.secondaryText),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _RestaurantInfoItem(
                            icon: Icons.schedule_rounded,
                            label: 'Delivery',
                            value: restaurant.time,
                          ),
                        ),
                        Expanded(
                          child: _RestaurantInfoItem(
                            icon: Icons.delivery_dining_rounded,
                            label: 'Fee',
                            value: restaurant.fee,
                          ),
                        ),
                        Expanded(
                          child: _RestaurantInfoItem(
                            icon: Icons.near_me_rounded,
                            label: 'Distance',
                            value: restaurant.distance,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'About',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'A welcoming Hossana restaurant serving fresh local flavors and traditional Ethiopian dishes with warm, friendly service.',
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      height: 1.55,
                    ),
                  ),
                  const SizedBox(height: 18),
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
                  const SizedBox(height: 10),
                  const Text(
                    'Services',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _ServiceChip('Delivery'),
                      _ServiceChip('Dine-in'),
                      _ServiceChip('Pickup'),
                    ],
                  ),
                  const SizedBox(height: 24),
                  PrimaryButton(
                    label: 'Continue to Restaurant Menu',
                    onPressed: () {
                      Navigator.push(
                        context,
                        AppRoutes.feature(
                          RestaurantMenuScreen(restaurant: restaurant),
                        ),
                      );
                    },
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

class _RestaurantInfoItem extends StatelessWidget {
  const _RestaurantInfoItem({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: AppColors.ember, size: 22),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}
