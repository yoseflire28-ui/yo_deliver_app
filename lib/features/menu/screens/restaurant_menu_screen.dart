part of '../../../app/app.dart';

class RestaurantMenuScreen extends StatefulWidget {
  const RestaurantMenuScreen({
    super.key,
    required this.restaurant,
    this.initialCategory = 'All',
  });
  final PhaseRestaurant restaurant;
  final String initialCategory;

  @override
  State<RestaurantMenuScreen> createState() => _RestaurantMenuScreenState();
}

class _RestaurantMenuScreenState extends State<RestaurantMenuScreen> {
  late String _category;
  final _search = TextEditingController();

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  List<MenuFood> get _foods {
    final query = _search.text.trim().toLowerCase();
    return _menuFoods.where((food) {
      final categoryMatch = _category == 'All' || food.category == _category;
      final queryMatch =
          query.isEmpty ||
          food.name.toLowerCase().contains(query) ||
          food.description.toLowerCase().contains(query);
      return categoryMatch && queryMatch;
    }).toList();
  }

  void _addFood(MenuFood food) {
    if (!food.available) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('This food is currently unavailable.')),
      );
      return;
    }
    if (!widget.restaurant.open) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This restaurant is currently closed.'),
          backgroundColor: AppColors.cardSurface,
        ),
      );
      return;
    }
    Navigator.push(
      context,
      AppRoutes.feature(
        FoodCustomizationScreen(food: food, restaurant: widget.restaurant),
      ),
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final discountedCartTotal = (_cartTotal - _appliedCouponDiscount).clamp(
      0,
      _cartTotal,
    );
    final categories = <String>[
      'All',
      'Breakfast',
      'Ethiopian Food',
      'Main Dishes',
      'Burgers',
      'Pizza',
      'Chicken',
      'Snacks',
      'Drinks',
      'Desserts',
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
              child: Row(
                children: [
                  BackButton(onPressed: () => Navigator.pop(context)),
                  Expanded(
                    child: Text(
                      widget.restaurant.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.search_rounded),
                    onPressed: () => Navigator.push(
                      context,
                      AppRoutes.feature(
                        MenuSearchScreen(restaurant: widget.restaurant),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.favorite_border_rounded,
                      color: AppColors.ember,
                    ),
                    onPressed: () => Navigator.push(
                      context,
                      AppRoutes.feature(
                        RestaurantFavoritesScreen(
                          restaurant: widget.restaurant,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.info_outline_rounded),
                    onPressed: () => Navigator.push(
                      context,
                      AppRoutes.feature(
                        RestaurantDetailsScreen(restaurant: widget.restaurant),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              height: 78,
              margin: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      widget.restaurant.image,
                      width: 52,
                      height: 52,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(
                        color: AppColors.lightOrange,
                        child: Icon(
                          Icons.restaurant_rounded,
                          color: AppColors.primaryTextColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.restaurant.cuisine,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              size: 16,
                              color: AppColors.rating,
                            ),
                            Expanded(
                              child: Text(
                                ' ${widget.restaurant.rating}  •  ${widget.restaurant.time}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: widget.restaurant.open
                          ? AppColors.background
                          : AppColors.lightOrange,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      widget.restaurant.open ? 'Open' : 'Closed',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: widget.restaurant.open
                            ? AppColors.deepOrange
                            : AppColors.primaryText,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: yoInput(
                  'Search menu items...',
                  prefix: Icon(
                    Icons.search_rounded,
                    color: AppColors.secondaryText,
                  ),
                  suffix: _search.text.isEmpty
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _search.clear();
                            setState(() {});
                          },
                        ),
                ),
              ),
            ),
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: categories.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (_, index) {
                  final category = categories[index];
                  final selected = category == _category;
                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    selectedColor: AppColors.ember,
                    labelStyle: TextStyle(
                      color: selected
                          ? AppColors.primaryTextColor
                          : AppColors.primaryText,
                      fontWeight: FontWeight.w700,
                    ),
                    onSelected: (_) => setState(() => _category = category),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: _foods.isEmpty
                  ? const Center(
                      child: Text(
                        'No food found',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    )
                  : ListView.builder(
                      key: const PageStorageKey<String>(
                        'restaurant-menu-food-list',
                      ),
                      padding: const EdgeInsets.fromLTRB(20, 4, 20, 96),
                      itemCount: _foods.length,
                      itemBuilder: (_, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: MenuFoodCard(
                          food: _foods[index],
                          canOrder: widget.restaurant.open,
                          onTap: () => Navigator.push(
                            context,
                            AppRoutes.feature(
                              FoodDetailsScreen(
                                food: _foods[index],
                                restaurant: widget.restaurant,
                              ),
                            ),
                          ),
                          onAdd: () => _addFood(_foods[index]),
                        ),
                      ),
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_cartCount > 0)
              Container(
                height: 76,
                margin: const EdgeInsets.fromLTRB(12, 0, 12, 10),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                  leading: Container(
                    width: 36,
                    height: 36,
                    decoration: const BoxDecoration(
                      color: AppColors.ember,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        '$_cartCount',
                        style: TextStyle(
                          color: AppColors.primaryTextColor,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  title: Text(
                    'View cart',
                    style: TextStyle(
                      color: AppColors.primaryTextColor,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  subtitle: _appliedCouponCode == null
                      ? null
                      : Text(
                          '$_appliedCouponCode applied${_appliedFreeDelivery ? ' • free delivery' : ''}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: AppColors.lightText,
                            fontSize: 11,
                          ),
                        ),
                  trailing: Text(
                    '$discountedCartTotal ETB',
                    style: const TextStyle(
                      color: AppColors.lightText,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const CartScreen()),
                  ),
                ),
              ),
            _MainNavigationBar(
              key: const Key('inner-navigation-bar'),
              selectedIndex: _selectedMainTabIndex,
              onSelect: (index) => _selectMainTabFromInnerFlow(context, index),
            ),
          ],
        ),
      ),
    );
  }
}
