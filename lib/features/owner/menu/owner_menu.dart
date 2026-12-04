part of '../../../app/app.dart';

enum OwnerFoodAvailability { available, temporarilyUnavailable, soldOut }

extension OwnerFoodAvailabilityLabel on OwnerFoodAvailability {
  String get label => switch (this) {
    OwnerFoodAvailability.available => 'Available',
    OwnerFoodAvailability.temporarilyUnavailable => 'Temporarily unavailable',
    OwnerFoodAvailability.soldOut => 'Sold out',
  };
}

class OwnerFoodCategory {
  const OwnerFoodCategory({
    required this.id,
    required this.name,
    this.active = true,
  });

  final String id;
  final String name;
  final bool active;

  OwnerFoodCategory copyWith({String? name, bool? active}) => OwnerFoodCategory(
    id: id,
    name: name ?? this.name,
    active: active ?? this.active,
  );
}

class OwnerFoodItem {
  const OwnerFoodItem({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.description,
    required this.price,
    required this.prepMinutes,
    required this.availability,
    required this.popular,
    required this.imageStyle,
    required this.popularity,
  });

  final String id;
  final String name;
  final String categoryId;
  final String description;
  final double price;
  final int prepMinutes;
  final OwnerFoodAvailability availability;
  final bool popular;
  final String imageStyle;
  final int popularity;

  OwnerFoodItem copyWith({
    String? name,
    String? categoryId,
    String? description,
    double? price,
    int? prepMinutes,
    OwnerFoodAvailability? availability,
    bool? popular,
    String? imageStyle,
  }) => OwnerFoodItem(
    id: id,
    name: name ?? this.name,
    categoryId: categoryId ?? this.categoryId,
    description: description ?? this.description,
    price: price ?? this.price,
    prepMinutes: prepMinutes ?? this.prepMinutes,
    availability: availability ?? this.availability,
    popular: popular ?? this.popular,
    imageStyle: imageStyle ?? this.imageStyle,
    popularity: popularity,
  );
}

class OwnerFoodService extends ChangeNotifier {
  OwnerFoodService._() {
    _categories.addAll(const [
      OwnerFoodCategory(id: 'main', name: 'Main dishes'),
      OwnerFoodCategory(id: 'traditional', name: 'Traditional'),
      OwnerFoodCategory(id: 'drinks', name: 'Drinks'),
    ]);
    _foods.addAll(const [
      OwnerFoodItem(
        id: 'food-1',
        name: 'Special Kitfo',
        categoryId: 'traditional',
        description: 'Minced beef with mitmita, niter kibbeh and ayib.',
        price: 520,
        prepMinutes: 25,
        availability: OwnerFoodAvailability.available,
        popular: true,
        imageStyle: 'red',
        popularity: 96,
      ),
      OwnerFoodItem(
        id: 'food-2',
        name: 'Doro Wot',
        categoryId: 'traditional',
        description: 'Slow-cooked chicken stew served with injera.',
        price: 460,
        prepMinutes: 45,
        availability: OwnerFoodAvailability.available,
        popular: true,
        imageStyle: 'gold',
        popularity: 88,
      ),
      OwnerFoodItem(
        id: 'food-3',
        name: 'Tibs',
        categoryId: 'main',
        description: 'Sautéed beef with onion, rosemary and green chilli.',
        price: 490,
        prepMinutes: 30,
        availability: OwnerFoodAvailability.available,
        popular: true,
        imageStyle: 'peach',
        popularity: 80,
      ),
      OwnerFoodItem(
        id: 'food-4',
        name: 'Beyaynetu',
        categoryId: 'traditional',
        description: 'A colourful assortment of fasting stews on injera.',
        price: 320,
        prepMinutes: 20,
        availability: OwnerFoodAvailability.available,
        popular: false,
        imageStyle: 'cream',
        popularity: 72,
      ),
      OwnerFoodItem(
        id: 'food-5',
        name: 'Shiro',
        categoryId: 'traditional',
        description: 'Silky chickpea stew with berbere and garlic.',
        price: 250,
        prepMinutes: 20,
        availability: OwnerFoodAvailability.available,
        popular: false,
        imageStyle: 'green',
        popularity: 68,
      ),
      OwnerFoodItem(
        id: 'food-6',
        name: 'Firfir',
        categoryId: 'main',
        description: 'Torn injera tossed with spiced berbere sauce.',
        price: 220,
        prepMinutes: 15,
        availability: OwnerFoodAvailability.temporarilyUnavailable,
        popular: false,
        imageStyle: 'orange',
        popularity: 62,
      ),
      OwnerFoodItem(
        id: 'food-7',
        name: 'Injera with meat',
        categoryId: 'main',
        description: 'Fresh injera with a savoury beef stew.',
        price: 390,
        prepMinutes: 25,
        availability: OwnerFoodAvailability.available,
        popular: false,
        imageStyle: 'brown',
        popularity: 58,
      ),
      OwnerFoodItem(
        id: 'food-8',
        name: 'Fresh juice',
        categoryId: 'drinks',
        description: 'Seasonal fruit juice, freshly prepared.',
        price: 140,
        prepMinutes: 5,
        availability: OwnerFoodAvailability.available,
        popular: false,
        imageStyle: 'yellow',
        popularity: 54,
      ),
      OwnerFoodItem(
        id: 'food-9',
        name: 'Ethiopian coffee',
        categoryId: 'drinks',
        description: 'Traditional coffee brewed fresh to order.',
        price: 110,
        prepMinutes: 10,
        availability: OwnerFoodAvailability.available,
        popular: false,
        imageStyle: 'coffee',
        popularity: 50,
      ),
    ]);
  }

  static final instance = OwnerFoodService._();
  final List<OwnerFoodCategory> _categories = [];
  final List<OwnerFoodItem> _foods = [];
  int _nextFoodId = 10;
  int _nextCategoryId = 1;

  List<OwnerFoodItem> get foods => List.unmodifiable(_foods);
  List<OwnerFoodCategory> get categories => List.unmodifiable(_categories);

  String categoryName(String id) {
    for (final category in _categories) {
      if (category.id == id) return category.name;
    }
    return 'Uncategorised';
  }

  int foodCountForCategory(String id) =>
      _foods.where((food) => food.categoryId == id).length;

  OwnerFoodItem? foodById(String id) {
    for (final food in _foods) {
      if (food.id == id) return food;
    }
    return null;
  }

  void saveFood({
    OwnerFoodItem? editing,
    required String name,
    required String categoryId,
    required String description,
    required double price,
    required int prepMinutes,
    required OwnerFoodAvailability availability,
    required bool popular,
    required String imageStyle,
  }) {
    if (name.trim().isEmpty || price <= 0 || prepMinutes < 1) {
      throw ArgumentError('Complete the required food details.');
    }
    if (!_categories.any((category) => category.id == categoryId)) {
      throw ArgumentError('Choose an active food category.');
    }
    final item = editing == null
        ? OwnerFoodItem(
            id: 'food-${_nextFoodId++}',
            name: name.trim(),
            categoryId: categoryId,
            description: description.trim(),
            price: price,
            prepMinutes: prepMinutes,
            availability: availability,
            popular: popular,
            imageStyle: imageStyle,
            popularity: 0,
          )
        : editing.copyWith(
            name: name.trim(),
            categoryId: categoryId,
            description: description.trim(),
            price: price,
            prepMinutes: prepMinutes,
            availability: availability,
            popular: popular,
            imageStyle: imageStyle,
          );
    if (editing == null) {
      _foods.add(item);
    } else {
      final index = _foods.indexWhere((food) => food.id == editing.id);
      if (index < 0) throw StateError('Food item no longer exists.');
      _foods[index] = item;
    }
    notifyListeners();
  }

  void setAvailability(String id, OwnerFoodAvailability availability) {
    final index = _foods.indexWhere((food) => food.id == id);
    if (index < 0) throw StateError('Food item no longer exists.');
    _foods[index] = _foods[index].copyWith(availability: availability);
    notifyListeners();
  }

  void deleteFood(String id) {
    _foods.removeWhere((food) => food.id == id);
    notifyListeners();
  }

  OwnerFoodCategory addCategory(String name) {
    final cleanName = name.trim();
    if (cleanName.isEmpty || _categoryNameExists(cleanName)) {
      throw ArgumentError('Enter a unique category name.');
    }
    final category = OwnerFoodCategory(
      id: 'category-${_nextCategoryId++}',
      name: cleanName,
    );
    _categories.add(category);
    notifyListeners();
    return category;
  }

  void updateCategory(OwnerFoodCategory category, String name) {
    final cleanName = name.trim();
    if (cleanName.isEmpty ||
        _categoryNameExists(cleanName, except: category.id)) {
      throw ArgumentError('Enter a unique category name.');
    }
    final index = _categories.indexWhere((item) => item.id == category.id);
    if (index < 0) throw StateError('Category no longer exists.');
    _categories[index] = category.copyWith(name: cleanName);
    notifyListeners();
  }

  void setCategoryActive(OwnerFoodCategory category, bool active) {
    final index = _categories.indexWhere((item) => item.id == category.id);
    if (index < 0) throw StateError('Category no longer exists.');
    _categories[index] = category.copyWith(active: active);
    notifyListeners();
  }

  bool deleteCategory(OwnerFoodCategory category) {
    if (foodCountForCategory(category.id) > 0) return false;
    _categories.removeWhere((item) => item.id == category.id);
    notifyListeners();
    return true;
  }

  bool _categoryNameExists(String name, {String? except}) => _categories.any(
    (category) =>
        category.id != except &&
        category.name.toLowerCase() == name.toLowerCase(),
  );
}

class OwnerFoodScreen extends StatefulWidget {
  const OwnerFoodScreen({super.key});

  @override
  State<OwnerFoodScreen> createState() => _OwnerFoodScreenState();
}

class _OwnerFoodScreenState extends State<OwnerFoodScreen> {
  final _service = OwnerFoodService.instance;
  final _search = TextEditingController();
  String _query = '';
  String? _categoryId;
  OwnerFoodAvailability? _availability;
  String _sort = 'popular';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Text('Food Items'),
      actions: [
        IconButton(
          tooltip: 'Food categories',
          onPressed: () =>
              _ownerPush(context, const OwnerFoodCategoriesScreen()),
          icon: const Icon(Icons.category_outlined),
        ),
      ],
    ),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _ownerPush(context, const OwnerFoodFormScreen()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Add Food'),
    ),
    body: AnimatedBuilder(
      animation: _service,
      builder: (context, _) {
        final foods = _service.foods.where((food) {
          final matchesName = food.name.toLowerCase().contains(
            _query.toLowerCase(),
          );
          return matchesName &&
              (_categoryId == null || food.categoryId == _categoryId) &&
              (_availability == null || food.availability == _availability);
        }).toList();
        foods.sort(
          (a, b) => _sort == 'price'
              ? a.price.compareTo(b.price)
              : b.popularity.compareTo(a.popularity),
        );
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search food',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _query.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _search.clear();
                          setState(() => _query = '');
                        },
                        icon: const Icon(Icons.clear_rounded),
                      ),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String?>(
              initialValue: _categoryId,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                const DropdownMenuItem<String?>(
                  value: null,
                  child: Text('All categories'),
                ),
                for (final category in _service.categories.where(
                  (item) => item.active,
                ))
                  DropdownMenuItem(
                    value: category.id,
                    child: Text(category.name),
                  ),
              ],
              onChanged: (value) => setState(() => _categoryId = value),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              children: [
                for (final availability in <OwnerFoodAvailability?>[
                  null,
                  ...OwnerFoodAvailability.values,
                ])
                  ChoiceChip(
                    label: Text(availability?.label ?? 'All availability'),
                    selected: _availability == availability,
                    onSelected: (_) =>
                        setState(() => _availability = availability),
                  ),
              ],
            ),
            Align(
              alignment: Alignment.centerRight,
              child: DropdownButton<String>(
                value: _sort,
                items: const [
                  DropdownMenuItem(
                    value: 'popular',
                    child: Text('Popular first'),
                  ),
                  DropdownMenuItem(
                    value: 'price',
                    child: Text('Price: low to high'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _sort = value);
                },
              ),
            ),
            if (foods.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Column(
                  children: [
                    Icon(Icons.restaurant_menu_rounded, size: 48),
                    SizedBox(height: 10),
                    Text(
                      'No food items found. Add a dish or change your filters.',
                    ),
                  ],
                ),
              )
            else
              for (final food in foods)
                _OwnerFoodCard(
                  food: food,
                  onEdit: () =>
                      _ownerPush(context, OwnerFoodFormScreen(food: food)),
                  onDelete: () => _deleteFood(context, food),
                  onAvailability: () => _ownerPush(
                    context,
                    OwnerFoodAvailabilityScreen(foodId: food.id),
                  ),
                ),
          ],
        );
      },
    ),
  );

  Future<void> _deleteFood(BuildContext context, OwnerFoodItem food) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${food.name}?'),
        content: const Text(
          'This food item will be removed from the local menu.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      _service.deleteFood(food.id);
      if (mounted) {
        ScaffoldMessenger.of(
          this.context,
        ).showSnackBar(SnackBar(content: Text('${food.name} deleted.')));
      }
    }
  }
}

class _OwnerFoodCard extends StatelessWidget {
  const _OwnerFoodCard({
    required this.food,
    required this.onEdit,
    required this.onDelete,
    required this.onAvailability,
  });

  final OwnerFoodItem food;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAvailability;

  @override
  Widget build(BuildContext context) => Card(
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: _OwnerFoodArtwork(style: food.imageStyle, height: 118),
            ),
            SizedBox(
              width: 120,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  children: [
                    IconButton(
                      tooltip: 'Edit ${food.name}',
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined),
                    ),
                    IconButton(
                      tooltip: 'Change ${food.name} availability',
                      onPressed: onAvailability,
                      icon: const Icon(Icons.inventory_2_outlined),
                    ),
                    IconButton(
                      tooltip: 'Delete ${food.name}',
                      onPressed: onDelete,
                      icon: const Icon(Icons.delete_outline_rounded),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      food.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  if (food.popular)
                    const Chip(
                      avatar: Icon(Icons.star_rounded, size: 16),
                      label: Text('Popular'),
                    ),
                ],
              ),
              Text(OwnerFoodService.instance.categoryName(food.categoryId)),
              const SizedBox(height: 5),
              Row(
                children: [
                  Text(
                    '${_formatEtb(food.price)} ETB',
                    style: const TextStyle(
                      color: OwnerColors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  _OwnerFoodAvailabilityBadge(status: food.availability),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class _OwnerFoodArtwork extends StatelessWidget {
  const _OwnerFoodArtwork({required this.style, this.height = 140});
  final String style;
  final double height;

  @override
  Widget build(BuildContext context) {
    final (Color color, IconData icon) = switch (style) {
      'red' => (OwnerColors.accent, Icons.rice_bowl_rounded),
      'gold' => (OwnerColors.rating, Icons.local_dining_rounded),
      'peach' => (OwnerColors.logoOrange, Icons.dinner_dining_rounded),
      'cream' => (OwnerColors.buttonGradientStart, Icons.restaurant_rounded),
      'green' => (OwnerColors.primary, Icons.soup_kitchen_rounded),
      'orange' => (OwnerColors.primary, Icons.ramen_dining_rounded),
      'brown' => (OwnerColors.buttonGradientEnd, Icons.flatware_rounded),
      'yellow' => (OwnerColors.rating, Icons.local_drink_rounded),
      _ => (OwnerColors.logoOrange, Icons.coffee_rounded),
    };
    return Container(
      height: height,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withValues(alpha: 0.75), color],
        ),
      ),
      child: Icon(icon, size: 54, color: OwnerColors.background),
    );
  }
}

class _OwnerFoodAvailabilityBadge extends StatelessWidget {
  const _OwnerFoodAvailabilityBadge({required this.status});
  final OwnerFoodAvailability status;

  @override
  Widget build(BuildContext context) {
    final isAvailable = status == OwnerFoodAvailability.available;
    return Text(
      status.label,
      style: TextStyle(
        color: isAvailable ? const Color(0xFF4CAF50) : OwnerColors.accent,
        fontWeight: FontWeight.w700,
        fontSize: 12,
      ),
    );
  }
}

class OwnerFoodFormScreen extends StatefulWidget {
  const OwnerFoodFormScreen({super.key, this.food});
  final OwnerFoodItem? food;

  @override
  State<OwnerFoodFormScreen> createState() => _OwnerFoodFormScreenState();
}

class _OwnerFoodFormScreenState extends State<OwnerFoodFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _description = TextEditingController();
  final _price = TextEditingController();
  final _prep = TextEditingController();
  String? _categoryId;
  String _imageStyle = 'red';
  OwnerFoodAvailability _availability = OwnerFoodAvailability.available;
  bool _popular = false;

  @override
  void initState() {
    super.initState();
    final food = widget.food;
    _name.text = food?.name ?? '';
    _description.text = food?.description ?? '';
    _price.text = food == null ? '' : '${food.price}';
    _prep.text = food == null ? '' : '${food.prepMinutes}';
    final categories = OwnerFoodService.instance.categories;
    _categoryId =
        food?.categoryId ?? (categories.isEmpty ? null : categories.first.id);
    _imageStyle = food?.imageStyle ?? 'red';
    _availability = food?.availability ?? OwnerFoodAvailability.available;
    _popular = food?.popular ?? false;
  }

  @override
  void dispose() {
    _name.dispose();
    _description.dispose();
    _price.dispose();
    _prep.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(widget.food == null ? 'Add food item' : 'Edit food item'),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _OwnerFoodArtwork(style: _imageStyle, height: 170),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _imageStyle,
            decoration: const InputDecoration(labelText: 'Local image preview'),
            items: const [
              DropdownMenuItem(value: 'red', child: Text('Kitfo plate')),
              DropdownMenuItem(value: 'gold', child: Text('Doro Wot plate')),
              DropdownMenuItem(value: 'green', child: Text('Shiro bowl')),
              DropdownMenuItem(value: 'yellow', child: Text('Fresh juice')),
              DropdownMenuItem(value: 'coffee', child: Text('Coffee cup')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _imageStyle = value);
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Food name *'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a food name.'
                : null,
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            initialValue: _categoryId,
            decoration: const InputDecoration(labelText: 'Category *'),
            items: [
              for (final category in OwnerFoodService.instance.categories.where(
                (item) => item.active,
              ))
                DropdownMenuItem(
                  value: category.id,
                  child: Text(category.name),
                ),
            ],
            validator: (value) => value == null ? 'Choose a category.' : null,
            onChanged: (value) => setState(() => _categoryId = value),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _description,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _price,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
            ],
            decoration: const InputDecoration(labelText: 'Price (ETB) *'),
            validator: (value) {
              final amount = double.tryParse(value ?? '');
              return amount == null || amount <= 0
                  ? 'Enter a price above zero.'
                  : null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _prep,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              labelText: 'Preparation time (minutes) *',
            ),
            validator: (value) {
              final minutes = int.tryParse(value ?? '');
              return minutes == null || minutes < 1
                  ? 'Enter a time above zero.'
                  : null;
            },
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<OwnerFoodAvailability>(
            initialValue: _availability,
            decoration: const InputDecoration(labelText: 'Availability'),
            items: [
              for (final status in OwnerFoodAvailability.values)
                DropdownMenuItem(value: status, child: Text(status.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _availability = value);
            },
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Popular food item'),
            value: _popular,
            onChanged: (value) => setState(() => _popular = value),
            activeThumbColor: OwnerColors.primary,
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: Text(
              widget.food == null ? 'Save food item' : 'Save changes',
            ),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: const Text('Cancel'),
          ),
        ],
      ),
    ),
  );

  void _save() {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;
    OwnerFoodService.instance.saveFood(
      editing: widget.food,
      name: _name.text,
      categoryId: _categoryId!,
      description: _description.text,
      price: double.parse(_price.text),
      prepMinutes: int.parse(_prep.text),
      availability: _availability,
      popular: _popular,
      imageStyle: _imageStyle,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          widget.food == null ? 'Food item added.' : 'Food item updated.',
        ),
      ),
    );
  }
}

class OwnerFoodAvailabilityScreen extends StatelessWidget {
  const OwnerFoodAvailabilityScreen({super.key, required this.foodId});
  final String foodId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerFoodService.instance,
    builder: (context, _) {
      final food = OwnerFoodService.instance.foodById(foodId);
      if (food == null) {
        return const Scaffold(
          body: Center(child: Text('Food item not found.')),
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Food availability')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(food.name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text('Choose the status customers should see.'),
            const SizedBox(height: 12),
            RadioGroup<OwnerFoodAvailability>(
              groupValue: food.availability,
              onChanged: (value) {
                if (value != null) {
                  OwnerFoodService.instance.setAvailability(food.id, value);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('${food.name}: ${value.label}.')),
                  );
                }
              },
              child: Column(
                children: [
                  for (final status in OwnerFoodAvailability.values)
                    Card(
                      child: RadioListTile<OwnerFoodAvailability>(
                        value: status,
                        title: Text(status.label),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      );
    },
  );
}

class OwnerFoodCategoriesScreen extends StatelessWidget {
  const OwnerFoodCategoriesScreen({super.key});

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerFoodService.instance,
    builder: (context, _) {
      final service = OwnerFoodService.instance;
      return Scaffold(
        appBar: AppBar(title: const Text('Food categories')),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _editCategory(context),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add category'),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
          children: [
            for (final category in service.categories)
              Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    backgroundColor: OwnerColors.unselectedChip,
                    child: Icon(
                      Icons.category_rounded,
                      color: OwnerColors.primary,
                    ),
                  ),
                  title: Text(category.name),
                  subtitle: Text(
                    '${service.foodCountForCategory(category.id)} food items · ${category.active ? 'Active' : 'Inactive'}',
                  ),
                  trailing: PopupMenuButton<String>(
                    onSelected: (action) {
                      if (action == 'edit') _editCategory(context, category);
                      if (action == 'toggle') {
                        service.setCategoryActive(category, !category.active);
                      }
                      if (action == 'delete') {
                        _deleteCategory(context, category);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'edit', child: Text('Edit')),
                      PopupMenuItem(
                        value: 'toggle',
                        child: Text(
                          category.active ? 'Set inactive' : 'Set active',
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete'),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    },
  );

  Future<void> _editCategory(
    BuildContext context, [
    OwnerFoodCategory? category,
  ]) async {
    final controller = TextEditingController(text: category?.name ?? '');
    final formKey = GlobalKey<FormState>();
    final name = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(category == null ? 'Add category' : 'Edit category'),
        content: Form(
          key: formKey,
          child: TextFormField(
            controller: controller,
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Category name *'),
            validator: (value) => value == null || value.trim().isEmpty
                ? 'Enter a category name.'
                : null,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (formKey.currentState!.validate()) {
                Navigator.pop(context, controller.text.trim());
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (name == null) return;
    try {
      if (category == null) {
        OwnerFoodService.instance.addCategory(name);
      } else {
        OwnerFoodService.instance.updateCategory(category, name);
      }
    } on ArgumentError catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              error.message?.toString() ?? 'Could not save category.',
            ),
          ),
        );
      }
    }
  }

  Future<void> _deleteCategory(
    BuildContext context,
    OwnerFoodCategory category,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${category.name}?'),
        content: const Text(
          'A category can only be deleted after its food items are reassigned.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    final deleted = OwnerFoodService.instance.deleteCategory(category);
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            deleted
                ? '${category.name} deleted.'
                : 'Reassign its food items before deleting this category.',
          ),
        ),
      );
    }
  }
}
