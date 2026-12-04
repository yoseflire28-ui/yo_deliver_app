part of '../../../app/app.dart';

class FoodDetailsScreen extends StatefulWidget {
  const FoodDetailsScreen({
    super.key,
    required this.food,
    required this.restaurant,
  });
  final MenuFood food;
  final PhaseRestaurant restaurant;

  @override
  State<FoodDetailsScreen> createState() => _FoodDetailsScreenState();
}

class _FoodDetailsScreenState extends State<FoodDetailsScreen> {
  int _quantity = 1;

  @override
  Widget build(BuildContext context) {
    final food = widget.food;
    final total = food.price * _quantity;
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 280,
            backgroundColor: AppColors.background,
            leading: Padding(
              padding: const EdgeInsets.all(6),
              child: CircleAvatar(
                backgroundColor: AppColors.cardSurface,
                child: BackButton(onPressed: () => Navigator.pop(context)),
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.network(
                food.image,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: AppColors.cardSurface,
                  child: Center(child: FoodDishIllustration(size: 240)),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    food.name,
                    style: Theme.of(context).textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        color: AppColors.rating,
                        size: 20,
                      ),
                      Text(
                        ' ${food.rating}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const Spacer(),
                      Text(
                        '$total ETB',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: AppColors.deepOrange,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    food.description,
                    style: TextStyle(
                      color: AppColors.secondaryText,
                      height: 1.5,
                    ),
                  ),
                  if (food.imageCredit != null &&
                      food.imageCreditUrl != null) ...[
                    const SizedBox(height: 8),
                    InkWell(
                      onTap: () async {
                        final opened = await launchUrl(
                          Uri.parse(food.imageCreditUrl!),
                        );
                        if (!opened && context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Unable to open the photo credit.'),
                            ),
                          );
                        }
                      },
                      child: Text(
                        food.imageCredit!,
                        style: TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 11,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                  if (!food.available || !widget.restaurant.open) ...[
                    const SizedBox(height: 12),
                    Text(
                      !food.available
                          ? 'This item is currently unavailable.'
                          : 'This restaurant is currently closed.',
                      style: const TextStyle(
                        color: AppColors.secondaryTextColor,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Text(
                    'Ingredients',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fresh ingredients, Ethiopian spices, and house preparation.',
                    style: TextStyle(color: AppColors.secondaryText),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const Expanded(
                        child: _InfoRow(
                          icon: Icons.restaurant_menu_rounded,
                          label: 'Portion',
                          value: 'Regular serving',
                        ),
                      ),
                      Expanded(
                        child: _InfoRow(
                          icon: Icons.check_circle_outline_rounded,
                          label: 'Availability',
                          value: widget.restaurant.open
                              ? 'Available'
                              : 'Restaurant closed',
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () => Navigator.push(
                      context,
                      AppRoutes.feature(FoodReviewsScreen(food: food)),
                    ),
                    child: const Text(
                      'View food reviews',
                      style: TextStyle(
                        color: AppColors.ember,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _QuantityButton(
                        icon: Icons.remove_rounded,
                        onTap: () {
                          if (_quantity > 1) setState(() => _quantity--);
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(
                          '$_quantity',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                      _QuantityButton(
                        icon: Icons.add_rounded,
                        onTap: () => setState(() => _quantity++),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PrimaryButton(
                          label: !food.available
                              ? 'Unavailable'
                              : !widget.restaurant.open
                              ? 'Restaurant closed'
                              : 'Add to cart',
                          onPressed: food.available && widget.restaurant.open
                              ? () => _addToCart(context)
                              : null,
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
      bottomNavigationBar: _innerFlowNavigationBar(context),
    );
  }

  void _addToCart(BuildContext context) {
    if (!widget.food.available) {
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
    setState(() {});
    _cartCount += _quantity;
    _cartTotal += widget.food.price * _quantity;
    _cartRestaurantName = widget.restaurant.name;
    final isGuest = _activeMainShellState?.widget.isGuest ?? true;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isGuest
              ? 'Sign in to place your order.'
              : '${widget.food.name} added to cart.',
        ),
        backgroundColor: AppColors.cardSurface,
      ),
    );
  }
}
