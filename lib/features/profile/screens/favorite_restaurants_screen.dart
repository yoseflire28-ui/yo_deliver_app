part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 111 — MY FAVORITE RESTAURANTS
// ═══════════════════════════════════════════════════════════════════════════════

class MyFavoriteRestaurantsScreen extends StatelessWidget {
  const MyFavoriteRestaurantsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProfileService.instance,
      builder: (context, _) {
        final profile = ProfileService.instance;
        final favorites = profile.favoriteRestaurants;
        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.ember,
            foregroundColor: AppColors.pureWhite,
            title: Text(
              profile.tr('fav_restaurants'),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: AppColors.pureWhite,
              ),
            ),
            centerTitle: true,
            elevation: 0,
          ),
          body: favorites.isEmpty
              ? _EmptyFavRestaurants()
              : ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    Text(
                      '${favorites.length} Saved Restaurant${favorites.length != 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...favorites.map((r) => _FavRestaurantCard(restaurant: r)),
                  ],
                ),
        );
      },
    );
  }
}

class _EmptyFavRestaurants extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.favorite_border_rounded,
              size: 72,
              color: AppColors.ember,
            ),
            const SizedBox(height: 18),
            const Text(
              'No Favorite Restaurants Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Browse restaurants and tap the heart to save your favorites here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Browse restaurants',
              onPressed: () => _selectMainTabFromInnerFlow(context, 0),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavRestaurantCard extends StatelessWidget {
  const _FavRestaurantCard({required this.restaurant});
  final PhaseRestaurant restaurant;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
            child: Image.network(
              restaurant.image,
              height: 140,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 140,
                color: AppColors.ember.withValues(alpha: 0.12),
                child: Center(
                  child: Icon(
                    Icons.restaurant_rounded,
                    size: 48,
                    color: AppColors.ember,
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        restaurant.name,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        restaurant.cuisine,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.rating,
                            size: 15,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${restaurant.rating}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryText,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Icon(
                            Icons.access_time_rounded,
                            color: AppColors.secondaryText,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            restaurant.time,
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.secondaryText,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Column(
                  children: [
                    IconButton(
                      onPressed: () {
                        ProfileService.instance.toggleFavoriteRestaurant(
                          restaurant,
                        );
                      },
                      icon: const Icon(
                        Icons.favorite_rounded,
                        color: AppColors.ember,
                        size: 26,
                      ),
                      tooltip: 'Remove from favorites',
                    ),
                    Text(
                      'Remove',
                      style: TextStyle(
                        fontSize: 10,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
