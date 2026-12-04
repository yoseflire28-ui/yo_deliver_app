part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 112 — MY FAVORITE FOODS
// ═══════════════════════════════════════════════════════════════════════════════

class MyFavoriteFoodsScreen extends StatelessWidget {
  const MyFavoriteFoodsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProfileService.instance,
      builder: (context, _) {
        final profile = ProfileService.instance;
        final favorites = profile.favoriteFoods;
        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.ember,
            foregroundColor: AppColors.pureWhite,
            title: Text(
              profile.tr('fav_foods'),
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
              ? _EmptyFavFoods()
              : ListView(
                  padding: const EdgeInsets.all(18),
                  children: [
                    Text(
                      '${favorites.length} Saved Food${favorites.length != 1 ? 's' : ''}',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...favorites.map((f) => _FavFoodCard(food: f)),
                  ],
                ),
        );
      },
    );
  }
}

class _EmptyFavFoods extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FoodDishIllustration(size: 150),
            const SizedBox(height: 18),
            const Text(
              'No Favorite Foods Yet',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w900,
                color: AppColors.primaryText,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Browse menus and tap the heart to save your favorite dishes here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: AppColors.secondaryText),
            ),
            const SizedBox(height: 20),
            PrimaryButton(
              label: 'Browse food',
              onPressed: () => Navigator.push(
                context,
                AppRoutes.feature(
                  RestaurantMenuScreen(restaurant: _restaurants.first),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FavFoodCard extends StatelessWidget {
  const _FavFoodCard({required this.food});
  final MenuFood food;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x12000000),
            blurRadius: 10,
            offset: Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(18),
            ),
            child: Image.network(
              food.image,
              height: 100,
              width: 100,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 100,
                width: 100,
                color: AppColors.ember.withValues(alpha: 0.12),
                child: Center(
                  child: Icon(
                    Icons.fastfood_rounded,
                    size: 36,
                    color: AppColors.ember,
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w900,
                      color: AppColors.primaryText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    food.description,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.secondaryText,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (!food.available) ...[
                    const SizedBox(height: 4),
                    const Text(
                      'Currently unavailable',
                      style: TextStyle(
                        color: AppColors.secondaryTextColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Text(
                        '${food.price.toStringAsFixed(0)} ETB',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppColors.ember,
                        ),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () =>
                            ProfileService.instance.toggleFavoriteFood(food),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: AppColors.ember,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 10),
                      IconButton(
                        tooltip: food.available
                            ? 'Add ${food.name} to cart'
                            : 'Food unavailable',
                        onPressed: food.available
                            ? () {
                                CartService.instance.addItem(
                                  CartItem(
                                    food: food,
                                    restaurant: _restaurants.first,
                                  ),
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('${food.name} added to cart'),
                                    backgroundColor: AppColors.ember,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              }
                            : null,
                        icon: const Icon(Icons.add_rounded),
                        style: IconButton.styleFrom(
                          foregroundColor: AppColors.pureWhite,
                          backgroundColor: AppColors.ember,
                        ),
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
