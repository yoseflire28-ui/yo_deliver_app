part of '../../../app/app.dart';

class RestaurantDiscoveryScreen extends StatefulWidget {
  const RestaurantDiscoveryScreen({super.key, this.isGuest = false});

  final bool isGuest;

  @override
  State<RestaurantDiscoveryScreen> createState() =>
      _RestaurantDiscoveryScreenState();
}

class _RestaurantDiscoveryScreenState extends State<RestaurantDiscoveryScreen> {
  RestaurantFilterSelection _filters = const RestaurantFilterSelection();
  String _sortOption = 'Recommended';

  List<PhaseRestaurant> get _visibleRestaurants {
    final restaurants = _restaurants
        .where(
          (restaurant) =>
              restaurant.isAvailable &&
              restaurant.rating >= _filters.minimumRating &&
              (_filters.fee == 'Any' ||
                  (_filters.fee == 'Free'
                      ? _deliveryFee(restaurant.fee) == 0
                      : _deliveryFee(restaurant.fee) < 30)) &&
              (_filters.deliveryTime == 'Any' ||
                  (_filters.deliveryTime == 'Under 30 min'
                      ? _deliveryTime(restaurant.time) < 30
                      : _deliveryTime(restaurant.time) < 45)) &&
              (!_filters.openNow || restaurant.open),
        )
        .toList();

    switch (_sortOption) {
      case 'Most Popular':
        restaurants.sort((a, b) => b.reviews.compareTo(a.reviews));
      case 'Highest Rated':
        restaurants.sort((a, b) => b.rating.compareTo(a.rating));
      case 'Fastest Delivery':
        restaurants.sort(
          (a, b) => _deliveryTime(a.time).compareTo(_deliveryTime(b.time)),
        );
      case 'Lowest Delivery Fee':
        restaurants.sort(
          (a, b) => _deliveryFee(a.fee).compareTo(_deliveryFee(b.fee)),
        );
    }
    return restaurants;
  }

  int _deliveryFee(String fee) {
    if (fee.toLowerCase().contains('free')) return 0;
    return int.tryParse(RegExp(r'\d+').firstMatch(fee)?.group(0) ?? '') ??
        1 << 30;
  }

  int _deliveryTime(String time) {
    final values = RegExp(r'\d+').allMatches(time).toList();
    if (values.isEmpty) return 1 << 30;
    return int.tryParse(values.last.group(0)!) ?? 1 << 30;
  }

  void _showFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RestaurantFilterSheet(
        initialSelection: _filters,
        onApply: (filters) => setState(() => _filters = filters),
      ),
    );
  }

  void _showSortOptions() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => RestaurantSortSheet(
        initialSelection: _sortOption,
        onApply: (sortOption) => setState(() => _sortOption = sortOption),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          key: const PageStorageKey<String>('restaurant-discovery-scroll'),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 10),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    const YoLogo(size: 48),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Delivering to',
                            style: TextStyle(
                              color: AppColors.secondaryText,
                              fontSize: 12,
                            ),
                          ),
                          Row(
                            children: [
                              Icon(
                                Icons.location_on_rounded,
                                size: 17,
                                color: AppColors.ember,
                              ),
                              SizedBox(width: 3),
                              Text(
                                'Hossana',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    AnimatedBuilder(
                      animation: NotificationsService.instance,
                      builder: (context, _) {
                        final unreadCount =
                            NotificationsService.instance.unreadCount;
                        return IconButton(
                          tooltip: unreadCount == 0
                              ? 'Notifications'
                              : '$unreadCount unread notifications',
                          onPressed: () => Navigator.push(
                            context,
                            AppRoutes.feature(
                              NotificationsHomePage(isGuest: widget.isGuest),
                            ),
                          ),
                          icon: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              const Icon(Icons.notifications_none_rounded),
                              if (unreadCount > 0)
                                Positioned(
                                  right: -7,
                                  top: -5,
                                  child: Container(
                                    constraints: const BoxConstraints(
                                      minWidth: 17,
                                      minHeight: 17,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: Color(0xFFFF6B00),
                                      shape: BoxShape.circle,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      unreadCount > 99 ? '99+' : '$unreadCount',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 9,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => Navigator.push(
                          context,
                          AppRoutes.feature(const RestaurantSearchScreen()),
                        ),
                        child: Container(
                          height: 54,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: AppColors.cardSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.search_rounded,
                                color: AppColors.secondaryText,
                              ),
                              SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Search restaurants...',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: AppColors.secondaryText,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    GestureDetector(
                      onTap: _showFilters,
                      child: Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: AppColors.ember,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          color: AppColors.primaryTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 2),
              sliver: SliverToBoxAdapter(
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          AppRoutes.feature(const FavoriteRestaurantsScreen()),
                        ),
                        icon: const Icon(
                          Icons.favorite_border_rounded,
                          size: 18,
                        ),
                        label: const Text('Favorites'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => Navigator.push(
                          context,
                          AppRoutes.feature(const RecentlyViewedScreen()),
                        ),
                        icon: const Icon(Icons.history_rounded, size: 18),
                        label: const Text('Recent'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 6),
              sliver: SliverToBoxAdapter(
                child: Container(
                  height: 158,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.network(
                        'https://images.unsplash.com/photo-1517248135467-4c7edcad34c4?w=800&fit=crop&auto=format',
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: AppColors.cardSurface),
                      ),
                      const ColoredBox(color: Color(0x66000000)),
                      const Padding(
                        padding: EdgeInsets.all(18),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Discover local favorites',
                              style: TextStyle(
                                color: AppColors.pureWhite,
                                fontSize: 20,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Restaurants loved across Hossana',
                              style: TextStyle(
                                color: AppColors.lightText,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            ..._restaurantListSlivers(),
          ],
        ),
      ),
    );
  }

  List<Widget> _restaurantListSlivers() {
    final restaurants = _visibleRestaurants;
    return [
      SliverPadding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 8),
        sliver: SliverToBoxAdapter(
          child: Row(
            children: [
              const Expanded(
                child: Text(
                  'Restaurants',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
                ),
              ),
              TextButton.icon(
                onPressed: _showSortOptions,
                icon: const Icon(Icons.swap_vert_rounded, size: 18),
                label: Text(_sortOption),
              ),
            ],
          ),
        ),
      ),
      if (restaurants.isEmpty)
        const SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No restaurants match these filters.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.secondaryTextColor),
              ),
            ),
          ),
        )
      else
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate((context, index) {
              final restaurant = restaurants[index];
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _PhaseRestaurantListTile(
                  restaurant,
                  key: ValueKey('restaurant-card-${restaurant.name}'),
                  onTap: () => openRestaurant(context, restaurant),
                ),
              );
            }, childCount: restaurants.length),
          ),
        ),
    ];
  }
}
