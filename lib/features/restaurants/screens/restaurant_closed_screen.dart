part of '../../../app/app.dart';

class RestaurantClosedScreen extends StatelessWidget {
  const RestaurantClosedScreen({super.key, required this.restaurant});
  final PhaseRestaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.network(
                restaurant.image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const ColoredBox(color: AppColors.lightOrange),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            restaurant.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Currently closed',
                  style: TextStyle(
                    color: AppColors.deepOrange,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Opening hours are not available right now.',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                SizedBox(height: 5),
                Text(
                  'You can browse the menu, but ordering is unavailable while the restaurant is closed.',
                  style: TextStyle(color: AppColors.secondaryText),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Other available restaurants',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          for (final r in _restaurants.where((r) => r.open).take(3)) ...[
            _PhaseRestaurantListTile(
              r,
              onTap: () => openRestaurant(context, r),
            ),
            const SizedBox(height: 12),
          ],
          PrimaryButton(
            label: 'Browse this menu',
            onPressed: () => Navigator.push(
              context,
              AppRoutes.feature(RestaurantMenuScreen(restaurant: restaurant)),
            ),
          ),
          const SizedBox(height: 8),
          OutlinedButton(
            onPressed: () => _selectMainTabFromInnerFlow(context, 0),
            child: const Text('Browse other restaurants'),
          ),
        ],
      ),
    );
  }
}

class SearchFilterScreen extends StatelessWidget {
  const SearchFilterScreen({super.key});
  @override
  Widget build(BuildContext context) =>
      const Scaffold(body: SafeArea(child: RestaurantFilterSheet()));
}
