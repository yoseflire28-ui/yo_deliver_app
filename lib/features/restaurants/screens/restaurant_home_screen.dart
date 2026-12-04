part of '../../../app/app.dart';

class RestaurantHomeScreen extends StatefulWidget {
  const RestaurantHomeScreen({
    super.key,
    required this.restaurant,
    this.isLoading = false,
  });

  final PhaseRestaurant restaurant;
  final bool isLoading;

  @override
  State<RestaurantHomeScreen> createState() => _RestaurantHomeScreenState();
}

class _RestaurantHomeScreenState extends State<RestaurantHomeScreen> {
  String? _selectedCategory;
  bool _isFavorite = false;
  int _heroPage = 0;
  late final PageController _heroController;

  static const _heroPromotions = <_RestaurantHeroPromotion>[
    _RestaurantHeroPromotion(
      foodIndex: 6,
      tag: 'HOT & FRESH',
      firstLine: 'Fresh Habesha',
      secondLine: 'Flavors',
      description: 'Traditional recipes, made fresh for your table.',
    ),
    _RestaurantHeroPromotion(
      foodIndex: 5,
      tag: 'A LOCAL FAVORITE',
      firstLine: 'Made with',
      secondLine: 'Tradition',
      description: 'Discover the rich taste of Ethiopian cooking.',
    ),
    _RestaurantHeroPromotion(
      foodIndex: 0,
      tag: 'GOOD FOOD, GOOD MOOD',
      firstLine: 'Share a',
      secondLine: 'Beyaynet',
      description: 'Fresh injera and colorful favorites to share.',
    ),
  ];

  static const _categoryItems = <(String, int)>[
    ('All', 0),
    ('Breakfast', 8),
    ('Ethiopian Food', 0),
    ('Burgers', 15),
    ('Pizza', 18),
    ('Drinks', 26),
    ('Desserts', 10),
  ];

  @override
  void initState() {
    super.initState();
    _heroController = PageController();
  }

  @override
  void dispose() {
    _heroController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.restaurant.isAvailable) {
      return RestaurantUnavailableView(restaurant: widget.restaurant);
    }
    return Scaffold(
      body: SafeArea(
        child: ListView(
          key: PageStorageKey<String>(
            'restaurant-home-${widget.restaurant.name}',
          ),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          children: [
            _buildHeader(context),
            const SizedBox(height: 8),
            _buildRestaurantSummary(),
            if (!widget.restaurant.open) ...[
              const SizedBox(height: 12),
              _buildClosedBanner(),
            ],
            const SizedBox(height: 16),
            _buildSearch(context),
            const SizedBox(height: 16),
            if (widget.isLoading)
              const _RestaurantHomeLoadingSkeleton()
            else ...[
              _buildHeroBanner(context),
              const SizedBox(height: 18),
              _buildCategories(context),
              const SizedBox(height: 18),
              _buildMealOfTheDay(context),
              const SizedBox(height: 20),
              _buildFoodMenu(context),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_cartCount > 0) _buildCartBar(context),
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

  Widget _buildHeader(BuildContext context) {
    return SizedBox(
      height: 54,
      child: Row(
        children: [
          _HeaderIconButton(
            icon: Icons.arrow_back_rounded,
            label: 'Back to restaurants',
            onTap: () => Navigator.pop(context),
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const YoLogo(size: 30),
                const SizedBox(width: 7),
                Flexible(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.restaurant.name.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.3,
                        ),
                      ),
                      Text(
                        _restaurantSubtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 8,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.45,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          _HeaderIconButton(
            icon: _isFavorite
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            label: _isFavorite ? 'Remove favorite' : 'Add to favorites',
            iconColor: _isFavorite ? AppColors.ember : AppColors.primaryText,
            onTap: _toggleFavorite,
          ),
          _HeaderIconButton(
            icon: Icons.notifications_none_rounded,
            label: 'Notifications',
            badge: '2',
            onTap: () => Navigator.push(
              context,
              AppRoutes.feature(const PromotionHistoryScreen()),
            ),
          ),
          _HeaderIconButton(
            icon: Icons.shopping_bag_outlined,
            label: 'Cart',
            badge: _cartCount == 0 ? null : '$_cartCount',
            onTap: () {
              Navigator.push(context, AppRoutes.feature(const CartScreen()));
            },
          ),
        ],
      ),
    );
  }

  String get _restaurantSubtitle {
    final cuisine = widget.restaurant.cuisine.toUpperCase();
    return cuisine.contains('ETHIOPIAN')
        ? 'ETHIOPIAN RESTAURANT'
        : '$cuisine RESTAURANT';
  }

  String get _deliveryLabel {
    final fee = widget.restaurant.fee;
    if (fee.toLowerCase().contains('free')) return 'Free delivery';
    final amount = RegExp(r'\d+').firstMatch(fee)?.group(0);
    return amount == null ? fee : 'ETB $amount delivery';
  }

  Widget _buildRestaurantSummary() {
    return Wrap(
      alignment: WrapAlignment.center,
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      runSpacing: 4,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.star_rounded, color: AppColors.rating, size: 17),
            const SizedBox(width: 3),
            Text(
              widget.restaurant.rating.toStringAsFixed(1),
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12),
            ),
          ],
        ),
        _SummaryDivider(),
        Text(
          widget.restaurant.time,
          style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
        ),
        _SummaryDivider(),
        Text(
          _deliveryLabel,
          style: TextStyle(color: AppColors.secondaryText, fontSize: 11),
        ),
        _SummaryDivider(),
        Text(
          widget.restaurant.open ? 'Open' : 'Closed',
          style: TextStyle(
            color: widget.restaurant.open
                ? AppColors.deepOrange
                : AppColors.secondaryText,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildClosedBanner() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Row(
        children: [
          Icon(
            Icons.access_time_rounded,
            color: AppColors.lightOrange,
            size: 21,
          ),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Currently closed',
                  style: TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Browse the menu now; ordering is unavailable while closed.',
                  style: TextStyle(color: AppColors.lightText, fontSize: 10),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 52,
            child: TextField(
              readOnly: true,
              onTap: () => _openSearch(context),
              decoration: InputDecoration(
                hintText: 'Search your favorite meal...',
                hintStyle: TextStyle(
                  color: AppColors.secondaryText,
                  fontSize: 13,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: AppColors.secondaryText,
                ),
                filled: true,
                fillColor: AppColors.inputBackground,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 52,
          height: 52,
          child: Material(
            color: AppColors.ember,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => _showMenuFilters(context),
              child: Icon(
                Icons.tune_rounded,
                color: AppColors.primaryTextColor,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroBanner(BuildContext context) {
    return SizedBox(
      height: 200,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(23),
            child: PageView.builder(
              controller: _heroController,
              itemCount: _heroPromotions.length,
              onPageChanged: (index) => setState(() => _heroPage = index),
              itemBuilder: (context, index) {
                final promotion = _heroPromotions[index];
                return _RestaurantHeroPage(
                  promotion: promotion,
                  food: _menuFoods[promotion.foodIndex],
                  onOrder: widget.restaurant.open
                      ? () => _addFood(_menuFoods[promotion.foodIndex])
                      : null,
                );
              },
            ),
          ),
          Positioned(
            bottom: 10,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List<Widget>.generate(
                _heroPromotions.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: _heroPage == index ? 17 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: _heroPage == index
                        ? AppColors.lightOrange
                        : AppColors.lightText,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategories(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Food Categories',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 11),
        SizedBox(
          height: 100,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _categoryItems.length,
            separatorBuilder: (_, _) => const SizedBox(width: 10),
            itemBuilder: (context, index) {
              final item = _categoryItems[index];
              final name = item.$1;
              final selected =
                  _selectedCategory == name ||
                  (_selectedCategory == null && name == 'All');
              return _FoodCategoryItem(
                name: name,
                food: _menuFoods[item.$2],
                selected: selected,
                onTap: () {
                  setState(() {
                    if (name == 'All' || _selectedCategory == name) {
                      _selectedCategory = null;
                    } else {
                      _selectedCategory = name;
                    }
                  });
                },
              );
            },
          ),
        ),
      ],
    );
  }

  List<MenuFood> get _foods {
    if (_selectedCategory == null || _selectedCategory == 'All') {
      return _menuFoods;
    }
    return _menuFoods
        .where((food) => food.category == _selectedCategory)
        .toList();
  }

  void _addFood(MenuFood food) {
    if (!widget.restaurant.open) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('This restaurant is currently closed.'),
          backgroundColor: AppColors.cardSurface,
        ),
      );
      return;
    }
    _pushAndRefresh(
      context,
      FoodCustomizationScreen(food: food, restaurant: widget.restaurant),
    );
  }

  Widget _buildFoodMenu(BuildContext context) {
    final foods = _foods;
    return Column(
      key: const Key('restaurant-home-food-menu'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                _selectedCategory == null || _selectedCategory == 'All'
                    ? 'Food Menu'
                    : '$_selectedCategory Menu',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (foods.isEmpty)
          Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No food items in this category',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: AppColors.secondaryText,
                ),
              ),
            ),
          )
        else
          for (final food in foods)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MenuFoodCard(
                food: food,
                canOrder: widget.restaurant.open,
                onTap: () => _pushAndRefresh(
                  context,
                  FoodDetailsScreen(food: food, restaurant: widget.restaurant),
                ),
                onAdd: () => _addFood(food),
              ),
            ),
      ],
    );
  }

  Widget _buildCartBar(BuildContext context) {
    final discountedCartTotal = (_cartTotal - _appliedCouponDiscount).clamp(
      0,
      _cartTotal,
    );
    return Container(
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
        onTap: () =>
            Navigator.push(context, AppRoutes.feature(const CartScreen())),
      ),
    );
  }

  Widget _buildOrderTypeSelectorBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _orderTypeQuickButton(
              context,
              icon: Icons.delivery_dining_rounded,
              label: 'Delivery',
              type: OrderTypeOption.delivery,
            ),
          ),
          Container(width: 1, height: 22, color: AppColors.border),
          Expanded(
            child: _orderTypeQuickButton(
              context,
              icon: Icons.table_restaurant_rounded,
              label: 'Dine-in',
              type: OrderTypeOption.dineIn,
            ),
          ),
          Container(width: 1, height: 22, color: AppColors.border),
          Expanded(
            child: _orderTypeQuickButton(
              context,
              icon: Icons.shopping_bag_outlined,
              label: 'Pickup',
              type: OrderTypeOption.pickup,
            ),
          ),
        ],
      ),
    );
  }

  Widget _orderTypeQuickButton(
    BuildContext context, {
    required IconData icon,
    required String label,
    required OrderTypeOption type,
  }) {
    return InkWell(
      onTap: () => Navigator.push(
        context,
        AppRoutes.feature(
          ChooseOrderTypeScreen(
            restaurant: widget.restaurant,
            initialType: type,
          ),
        ),
      ),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: AppColors.ember),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 11,
                  color: AppColors.primaryText,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMealOfTheDay(BuildContext context) {
    return Material(
      color: AppColors.cardSurface,
      borderRadius: BorderRadius.circular(21),
      child: InkWell(
        borderRadius: BorderRadius.circular(21),
        onTap: () => Navigator.push(
          context,
          AppRoutes.feature(
            RestaurantOffersScreen(restaurant: widget.restaurant),
          ),
        ),
        child: SizedBox(
          height: 142,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 14, 14),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        'MEAL OF THE DAY',
                        style: TextStyle(
                          color: AppColors.lightOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.6,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Beyaynet + Injera + Juice',
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.pureWhite,
                          fontSize: 15,
                          height: 1.15,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Limited time offer',
                        style: TextStyle(
                          color: AppColors.lightText,
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 9),
                      Text(
                        'View restaurant offer  →',
                        style: TextStyle(
                          color: AppColors.lightOrange,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 104,
                  height: 104,
                  child: Stack(
                    children: [
                      ClipOval(
                        child: Image.network(
                          _menuFoods[0].image,
                          width: 104,
                          height: 104,
                          fit: BoxFit.cover,
                          loadingBuilder: _restaurantHomeImageLoadingBuilder,
                          errorBuilder: (_, _, _) => ColoredBox(
                            color: AppColors.lightOrange,
                            child: Icon(
                              Icons.restaurant_rounded,
                              color: AppColors.pureWhite,
                              size: 34,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: -2,
                        bottom: -1,
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: const BoxDecoration(
                            color: AppColors.deepOrange,
                            shape: BoxShape.circle,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            'SAVE\n20%',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.pureWhite,
                              fontSize: 10,
                              height: 1.05,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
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
    );
  }

  // ignore: unused_element
  void _openMenu(BuildContext context, {String category = 'All'}) {
    _pushAndRefresh(
      context,
      RestaurantMenuScreen(
        restaurant: widget.restaurant,
        initialCategory: category,
      ),
    );
  }

  void _openSearch(BuildContext context) {
    _pushAndRefresh(context, MenuSearchScreen(restaurant: widget.restaurant));
  }

  void _pushAndRefresh(BuildContext context, Widget page) {
    unawaited(
      Navigator.push<void>(context, AppRoutes.feature(page)).then((_) {
        if (mounted) setState(() {});
      }),
    );
  }

  void _showMenuFilters(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.background,
      isScrollControlled: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Browse a category',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
              ),
              const SizedBox(height: 8),
              for (final item in _categoryItems)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(
                    Icons.restaurant_menu_rounded,
                    color: AppColors.ember,
                  ),
                  title: Text(item.$1),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    setState(() {
                      _selectedCategory = item.$1 == 'All' ? null : item.$1;
                    });
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _toggleFavorite() {
    final isGuest = _activeMainShellState?.widget.isGuest ?? true;
    if (isGuest) {
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: AppColors.background,
          icon: const Icon(
            Icons.favorite_border_rounded,
            color: AppColors.ember,
          ),
          title: const Text('Save your favorite'),
          content: const Text(
            'Sign in to save restaurants and find them here next time.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Not now'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.of(context).pushAndRemoveUntil(
                  AppRoutes.onboarding(const SignInScreen()),
                  (_) => false,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.ember,
                foregroundColor: AppColors.primaryTextColor,
              ),
              child: const Text('Sign In'),
            ),
          ],
        ),
      );
      return;
    }
    setState(() => _isFavorite = !_isFavorite);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isFavorite
              ? 'Restaurant saved to favorites'
              : 'Restaurant removed from favorites',
        ),
        backgroundColor: AppColors.cardSurface,
      ),
    );
  }
}

class _HeaderIconButton extends StatelessWidget {
  const _HeaderIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
    this.iconColor,
  });

  final IconData icon;
  final String label;
  final String? badge;
  final Color? iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = iconColor ?? AppColors.primaryText;
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            tooltip: label,
            onPressed: onTap,
            padding: EdgeInsets.zero,
            icon: Icon(icon, size: 21, color: effectiveColor),
          ),
          if (badge != null)
            Positioned(
              right: 0,
              top: 0,
              child: Container(
                constraints: const BoxConstraints(minWidth: 16, minHeight: 16),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: const BoxDecoration(
                  color: AppColors.ember,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Text(
                  badge!,
                  style: TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _SummaryDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      const Text('•', style: TextStyle(color: AppColors.lightOrange));
}

class _RestaurantHeroPromotion {
  const _RestaurantHeroPromotion({
    required this.foodIndex,
    required this.tag,
    required this.firstLine,
    required this.secondLine,
    required this.description,
  });

  final int foodIndex;
  final String tag;
  final String firstLine;
  final String secondLine;
  final String description;
}

class _RestaurantHeroPage extends StatelessWidget {
  const _RestaurantHeroPage({
    required this.promotion,
    required this.food,
    required this.onOrder,
  });

  final _RestaurantHeroPromotion promotion;
  final MenuFood food;
  final VoidCallback? onOrder;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.network(
          food.image,
          fit: BoxFit.cover,
          loadingBuilder: _restaurantHomeImageLoadingBuilder,
          errorBuilder: (_, _, _) =>
              const ColoredBox(color: AppColors.cardSurface),
        ),
        const ColoredBox(color: Color(0x66000000)),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 34),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.ember,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  promotion.tag,
                  style: TextStyle(
                    color: AppColors.pureWhite,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const Spacer(),
              Text(
                promotion.firstLine,
                style: TextStyle(
                  color: AppColors.primaryTextColor,
                  fontSize: 23,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                ),
              ),
              Text(
                promotion.secondLine,
                style: const TextStyle(
                  color: AppColors.lightOrange,
                  fontSize: 23,
                  height: 1.05,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                promotion.description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.lightText,
                  fontSize: 10,
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 44,
                child: FilledButton.icon(
                  onPressed: onOrder,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.ember,
                    foregroundColor: AppColors.primaryTextColor,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    textStyle: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                  label: const Text('ORDER NOW'),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _FoodCategoryItem extends StatelessWidget {
  const _FoodCategoryItem({
    required this.name,
    required this.food,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final MenuFood food;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 77,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppColors.ember : AppColors.background,
                  width: selected ? 3 : 1,
                ),
              ),
              child: ClipOval(
                child: Image.network(
                  food.image,
                  fit: BoxFit.cover,
                  loadingBuilder: _restaurantHomeImageLoadingBuilder,
                  errorBuilder: (_, _, _) =>
                      const ColoredBox(color: AppColors.lightOrange),
                ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              name,
              maxLines: 2,
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: selected ? AppColors.deepOrange : AppColors.primaryText,
                fontSize: 10,
                height: 1.1,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RestaurantHomeLoadingSkeleton extends StatelessWidget {
  const _RestaurantHomeLoadingSkeleton();

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const Key('restaurant-home-skeleton'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const _HomeSkeletonBlock(height: 214, radius: 22),
        const SizedBox(height: 20),
        const _HomeSkeletonBlock(height: 20, width: 150, radius: 8),
        const SizedBox(height: 12),
        SizedBox(
          height: 82,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: 6,
            separatorBuilder: (_, _) => const SizedBox(width: 12),
            itemBuilder: (_, _) => const Column(
              children: [
                _HomeSkeletonBlock(height: 62, width: 62, radius: 31),
                SizedBox(height: 6),
                _HomeSkeletonBlock(height: 10, width: 56, radius: 5),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),
        const _HomeSkeletonBlock(height: 20, width: 130, radius: 8),
        const SizedBox(height: 12),
        Row(
          children: const [
            Expanded(child: _HomeSkeletonBlock(height: 212, radius: 17)),
            SizedBox(width: 8),
            Expanded(child: _HomeSkeletonBlock(height: 212, radius: 17)),
            SizedBox(width: 8),
            Expanded(child: _HomeSkeletonBlock(height: 212, radius: 17)),
          ],
        ),
      ],
    );
  }
}

class _HomeSkeletonBlock extends StatelessWidget {
  const _HomeSkeletonBlock({
    required this.height,
    this.width,
    this.radius = 14,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: AppColors.lightText,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

Widget _restaurantHomeImageLoadingBuilder(
  BuildContext context,
  Widget child,
  ImageChunkEvent? loadingProgress,
) {
  return loadingProgress == null
      ? child
      : const ColoredBox(color: AppColors.lightText);
}
