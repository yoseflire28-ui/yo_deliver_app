part of '../../../app/app.dart';

class FoodCustomizationScreen extends StatefulWidget {
  const FoodCustomizationScreen({
    super.key,
    required this.food,
    required this.restaurant,
  });
  final MenuFood food;
  final PhaseRestaurant restaurant;

  @override
  State<FoodCustomizationScreen> createState() =>
      _FoodCustomizationScreenState();
}

class _FoodCustomizationScreenState extends State<FoodCustomizationScreen> {
  int _quantity = 1;
  String _spice = 'Mild';
  bool _extraInjera = false;
  bool _extraSauce = false;
  bool _noOnion = false;
  bool _noTomato = false;
  final _instructions = TextEditingController();

  int get _extras => (_extraInjera ? 30 : 0) + (_extraSauce ? 20 : 0);

  @override
  void dispose() {
    _instructions.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = (widget.food.price + _extras) * _quantity;
    return Scaffold(
      appBar: AppBar(
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const Text('Customize'),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 190),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Image.network(
              widget.food.image,
              height: 180,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const ColoredBox(
                color: AppColors.cardSurface,
                child: Center(child: FoodDishIllustration(size: 170)),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            widget.food.name,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          Text(
            widget.food.description,
            style: TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 20),
          const Text(
            'Portion',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          RadioGroup<String>(
            groupValue: 'Regular',
            onChanged: (_) {},
            child: RadioListTile<String>(
              contentPadding: EdgeInsets.zero,
              title: const Text('Regular'),
              subtitle: const Text('Included'),
              value: 'Regular',
              activeColor: AppColors.ember,
            ),
          ),
          const Text(
            'Spice level',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          RadioGroup<String>(
            groupValue: _spice,
            onChanged: (value) {
              if (value != null) {
                setState(() => _spice = value);
              }
            },
            child: Column(
              children: [
                for (final level in const ['Mild', 'Medium', 'Spicy'])
                  RadioListTile<String>(
                    contentPadding: EdgeInsets.zero,
                    title: Text(level),
                    value: level,
                    activeColor: AppColors.ember,
                  ),
              ],
            ),
          ),
          const Text(
            'Extra ingredients',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Extra injera'),
            subtitle: const Text('+30 ETB'),
            value: _extraInjera,
            activeColor: AppColors.ember,
            onChanged: (value) => setState(() => _extraInjera = value ?? false),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Extra sauce'),
            subtitle: const Text('+20 ETB'),
            value: _extraSauce,
            activeColor: AppColors.ember,
            onChanged: (value) => setState(() => _extraSauce = value ?? false),
          ),
          const Text(
            'Remove ingredients',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('No onions'),
            value: _noOnion,
            activeColor: AppColors.ember,
            onChanged: (value) => setState(() => _noOnion = value ?? false),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('No tomato'),
            value: _noTomato,
            activeColor: AppColors.ember,
            onChanged: (value) => setState(() => _noTomato = value ?? false),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _instructions,
            maxLines: 3,
            decoration: yoInput(
              'Special instructions',
              hint: 'Example: Less spice',
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 92,
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
              color: AppColors.background,
              child: Row(
                children: [
                  _QuantityButton(
                    icon: Icons.remove_rounded,
                    onTap: () {
                      if (_quantity > 1) setState(() => _quantity--);
                    },
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      '$_quantity',
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  _QuantityButton(
                    icon: Icons.add_rounded,
                    onTap: () => setState(() => _quantity++),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: PrimaryButton(
                      label: !widget.food.available
                          ? 'Unavailable'
                          : !widget.restaurant.open
                          ? 'Restaurant closed'
                          : 'Add • $total ETB',
                      onPressed: widget.food.available && widget.restaurant.open
                          ? () {
                              final newItem = CartItem(
                                food: widget.food,
                                restaurant: widget.restaurant,
                                quantity: _quantity,
                                size: 'Regular',
                                spiceLevel: _spice,
                                extraInjera: _extraInjera,
                                extraSauce: _extraSauce,
                                noOnion: _noOnion,
                                noTomato: _noTomato,
                                specialInstructions: _instructions.text.trim(),
                              );
                              final added = CartService.instance.addItem(
                                newItem,
                              );
                              if (!added) {
                                Navigator.push(
                                  context,
                                  AppRoutes.feature(
                                    RestaurantChangeConfirmationScreen(
                                      currentRestaurant:
                                          CartService.instance.restaurant!,
                                      newRestaurant: widget.restaurant,
                                      pendingItem: newItem,
                                    ),
                                  ),
                                );
                                return;
                              }
                              final isGuest =
                                  _activeMainShellState?.widget.isGuest ?? true;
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
                              Navigator.pop(context);
                            }
                          : null,
                    ),
                  ),
                ],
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
