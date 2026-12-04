part of '../../../app/app.dart';

class SearchResultsScreen extends StatelessWidget {
  const SearchResultsScreen({super.key, required this.query});
  final String query;

  @override
  Widget build(BuildContext context) {
    final normalizedQuery = query.trim().toLowerCase();
    final results = normalizedQuery.isEmpty
        ? _restaurants
        : _restaurants
              .where(
                (r) =>
                    r.name.toLowerCase().contains(normalizedQuery) ||
                    r.cuisine.toLowerCase().contains(normalizedQuery),
              )
              .toList();
    final matchingFood = normalizedQuery.isEmpty
        ? const <MenuFood>[]
        : _menuFoods
              .where(
                (food) =>
                    food.name.toLowerCase().contains(normalizedQuery) ||
                    food.description.toLowerCase().contains(normalizedQuery),
              )
              .toList();

    if (results.isNotEmpty) {
      return RestaurantListScreen(
        title: 'Search results',
        subtitle: '$query • ${results.length} restaurants',
        restaurants: results,
        canSearch: true,
      );
    }

    if (matchingFood.isNotEmpty) {
      final restaurant = _restaurants.first;
      return Scaffold(
        appBar: AppBar(
          title: const Text('Search results'),
          backgroundColor: AppColors.background,
        ),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Food matching “$query”',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            for (final food in matchingFood)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MenuFoodCard(
                  food: food,
                  canOrder: restaurant.open,
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(
                      FoodDetailsScreen(food: food, restaurant: restaurant),
                    ),
                  ),
                  onAdd: () => Navigator.push(
                    context,
                    AppRoutes.feature(
                      FoodCustomizationScreen(
                        food: food,
                        restaurant: restaurant,
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Search results'),
        backgroundColor: AppColors.background,
      ),
      body: NoSearchResultsView(
        query: query,
        onClear: () => Navigator.push(
          context,
          AppRoutes.feature(const RestaurantSearchScreen()),
        ),
        onSearchSuggestion: (suggestion) => Navigator.push(
          context,
          AppRoutes.feature(SearchResultsScreen(query: suggestion)),
        ),
      ),
    );
  }
}

class AllRestaurantsScreen extends StatelessWidget {
  const AllRestaurantsScreen({super.key});
  @override
  Widget build(BuildContext context) => const RestaurantListScreen(
    title: 'All Restaurants',
    subtitle: 'Hossana',
    restaurants: _restaurants,
  );
}

class PopularRestaurantsScreen extends StatelessWidget {
  const PopularRestaurantsScreen({super.key});
  @override
  Widget build(BuildContext context) => const RestaurantListScreen(
    title: 'Popular Restaurants',
    subtitle: 'Most loved around Hossana',
    restaurants: _restaurants,
  );
}

class RecommendedRestaurantsScreen extends StatelessWidget {
  const RecommendedRestaurantsScreen({super.key});
  @override
  Widget build(BuildContext context) => const RestaurantListScreen(
    title: 'Recommended',
    subtitle: 'Personalized restaurant suggestions',
    restaurants: _restaurants,
  );
}

class NearbyRestaurantsScreen extends StatelessWidget {
  const NearbyRestaurantsScreen({super.key});
  @override
  Widget build(BuildContext context) => const RestaurantListScreen(
    title: 'Nearby Restaurants',
    subtitle: 'Hossana • nearest first',
    restaurants: _restaurants,
  );
}

class TopRatedRestaurantsScreen extends StatelessWidget {
  const TopRatedRestaurantsScreen({super.key});
  @override
  Widget build(BuildContext context) => RestaurantListScreen(
    title: 'Top-Rated Restaurants',
    subtitle: 'Highest-rated in Hossana',
    restaurants: [..._restaurants]
      ..sort((a, b) => b.rating.compareTo(a.rating)),
  );
}

class RecentlyViewedScreen extends StatelessWidget {
  const RecentlyViewedScreen({super.key});
  @override
  Widget build(BuildContext context) => RestaurantListScreen(
    title: 'Recently Viewed',
    subtitle: 'Continue browsing',
    restaurants: _restaurants.take(3).toList(),
  );
}

class FavoriteRestaurantsScreen extends StatelessWidget {
  const FavoriteRestaurantsScreen({super.key});
  @override
  Widget build(BuildContext context) => RestaurantListScreen(
    title: 'Favorite Restaurants',
    subtitle: 'Your saved places',
    restaurants: _restaurants.take(4).toList(),
  );
}

class RestaurantListScreen extends StatelessWidget {
  const RestaurantListScreen({
    super.key,
    required this.title,
    required this.subtitle,
    required this.restaurants,
    this.canSearch = false,
  });

  final String title;
  final String subtitle;
  final List<PhaseRestaurant> restaurants;
  final bool canSearch;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const YoLogo(size: 38),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite_border_rounded),
            onPressed: () => Navigator.push(
              context,
              AppRoutes.feature(const FavoriteRestaurantsScreen()),
            ),
          ),
        ],
      ),
      body: restaurants.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.storefront_outlined,
                      size: 72,
                      color: AppColors.lightOrange,
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'No restaurants found',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Try another search or adjust your filters.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.secondaryText),
                    ),
                    const SizedBox(height: 18),
                    PrimaryButton(
                      label: 'Browse restaurants',
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              children: [
                Text(title, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(color: AppColors.secondaryText),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const RestaurantFilterSheet(),
                        ),
                        icon: const Icon(Icons.tune_rounded, size: 18),
                        label: const Text('Filter'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => showModalBottomSheet(
                          context: context,
                          isScrollControlled: true,
                          backgroundColor: Colors.transparent,
                          builder: (_) => const RestaurantSortSheet(),
                        ),
                        icon: const Icon(Icons.swap_vert_rounded, size: 18),
                        label: const Text('Sort'),
                      ),
                    ),
                  ],
                ),
                if (canSearch) ...[
                  const SizedBox(height: 12),
                  GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      AppRoutes.feature(const RestaurantSearchScreen()),
                    ),
                    child: Container(
                      height: 48,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.search_rounded, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Search restaurants...',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: AppColors.secondaryText),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                for (final restaurant in restaurants) ...[
                  _PhaseRestaurantListTile(
                    restaurant,
                    onTap: () => openRestaurant(context, restaurant),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }
}
