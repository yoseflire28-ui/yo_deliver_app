part of '../../../app/app.dart';

enum OwnerPromotionStatus { draft, scheduled, active, expired, paused }

extension OwnerPromotionStatusLabel on OwnerPromotionStatus {
  String get label => switch (this) {
    OwnerPromotionStatus.draft => 'Draft',
    OwnerPromotionStatus.scheduled => 'Scheduled',
    OwnerPromotionStatus.active => 'Active',
    OwnerPromotionStatus.expired => 'Expired',
    OwnerPromotionStatus.paused => 'Paused',
  };
}

enum OwnerDiscountType { percentage, fixedEtb }

extension OwnerDiscountTypeLabel on OwnerDiscountType {
  String get label => this == OwnerDiscountType.percentage
      ? 'Percentage discount'
      : 'Fixed ETB discount';
}

class OwnerPromotion {
  const OwnerPromotion({
    required this.id,
    required this.title,
    required this.description,
    required this.discountType,
    required this.discountValue,
    required this.minimumOrder,
    required this.maximumDiscount,
    required this.startsAt,
    required this.endsAt,
    required this.foodIds,
    required this.categoryIds,
    required this.status,
    required this.imageStyle,
  });

  final String id;
  final String title;
  final String description;
  final OwnerDiscountType discountType;
  final double discountValue;
  final double minimumOrder;
  final double? maximumDiscount;
  final DateTime startsAt;
  final DateTime endsAt;
  final List<String> foodIds;
  final List<String> categoryIds;
  final OwnerPromotionStatus status;
  final String imageStyle;

  String get discountLabel => discountType == OwnerDiscountType.percentage
      ? '${_formatEtb(discountValue)}% off'
      : '${_formatEtb(discountValue)} ETB off';

  OwnerPromotion copyWith({
    String? title,
    String? description,
    OwnerDiscountType? discountType,
    double? discountValue,
    double? minimumOrder,
    double? maximumDiscount,
    DateTime? startsAt,
    DateTime? endsAt,
    List<String>? foodIds,
    List<String>? categoryIds,
    OwnerPromotionStatus? status,
    String? imageStyle,
  }) => OwnerPromotion(
    id: id,
    title: title ?? this.title,
    description: description ?? this.description,
    discountType: discountType ?? this.discountType,
    discountValue: discountValue ?? this.discountValue,
    minimumOrder: minimumOrder ?? this.minimumOrder,
    maximumDiscount: maximumDiscount ?? this.maximumDiscount,
    startsAt: startsAt ?? this.startsAt,
    endsAt: endsAt ?? this.endsAt,
    foodIds: foodIds ?? this.foodIds,
    categoryIds: categoryIds ?? this.categoryIds,
    status: status ?? this.status,
    imageStyle: imageStyle ?? this.imageStyle,
  );
}

class OwnerPromotionsService extends ChangeNotifier {
  OwnerPromotionsService._() {
    final now = DateTime.now();
    _promotions.addAll([
      _sample(
        'promo-1',
        'Kitfo Weekend Offer',
        'Save on a Hossana favourite this weekend.',
        OwnerDiscountType.percentage,
        15,
        now.subtract(const Duration(days: 1)),
        now.add(const Duration(days: 6)),
        OwnerPromotionStatus.active,
        ['food-1'],
        ['traditional'],
      ),
      _sample(
        'promo-2',
        'Family Lunch Discount',
        'A little more to share at lunch.',
        OwnerDiscountType.fixedEtb,
        80,
        now.add(const Duration(days: 2)),
        now.add(const Duration(days: 10)),
        OwnerPromotionStatus.scheduled,
        ['food-2', 'food-3'],
        ['main'],
      ),
      _sample(
        'promo-3',
        'Doro Wot Special',
        'A limited-time discount on slow-cooked Doro Wot.',
        OwnerDiscountType.percentage,
        10,
        now.subtract(const Duration(days: 12)),
        now.subtract(const Duration(days: 2)),
        OwnerPromotionStatus.expired,
        ['food-2'],
        ['traditional'],
      ),
      _sample(
        'promo-4',
        'Coffee Promotion',
        'Enjoy a warm cup with your meal.',
        OwnerDiscountType.fixedEtb,
        25,
        now.subtract(const Duration(days: 1)),
        now.add(const Duration(days: 5)),
        OwnerPromotionStatus.paused,
        ['food-9'],
        ['drinks'],
      ),
      _sample(
        'promo-5',
        'Weekend Special',
        'A draft offer for the next weekend.',
        OwnerDiscountType.percentage,
        12,
        now.add(const Duration(days: 8)),
        now.add(const Duration(days: 12)),
        OwnerPromotionStatus.draft,
        ['food-4'],
        ['traditional'],
      ),
    ]);
  }

  static final instance = OwnerPromotionsService._();
  final List<OwnerPromotion> _promotions = [];
  int _nextId = 6;

  OwnerPromotion _sample(
    String id,
    String title,
    String description,
    OwnerDiscountType type,
    double value,
    DateTime start,
    DateTime end,
    OwnerPromotionStatus status,
    List<String> foodIds,
    List<String> categoryIds,
  ) => OwnerPromotion(
    id: id,
    title: title,
    description: description,
    discountType: type,
    discountValue: value,
    minimumOrder: 300,
    maximumDiscount: type == OwnerDiscountType.percentage ? 150 : null,
    startsAt: start,
    endsAt: end,
    foodIds: foodIds,
    categoryIds: categoryIds,
    status: status,
    imageStyle: 'gold',
  );

  List<OwnerPromotion> get promotions => List.unmodifiable(_promotions);
  int get activeCount => _promotions
      .where((item) => item.status == OwnerPromotionStatus.active)
      .length;
  int get scheduledCount => _promotions
      .where((item) => item.status == OwnerPromotionStatus.scheduled)
      .length;
  int get expiredCount => _promotions
      .where((item) => item.status == OwnerPromotionStatus.expired)
      .length;

  OwnerPromotion? byId(String id) {
    for (final promotion in _promotions) {
      if (promotion.id == id) return promotion;
    }
    return null;
  }

  void save({
    OwnerPromotion? editing,
    required String title,
    required String description,
    required OwnerDiscountType discountType,
    required double discountValue,
    required double minimumOrder,
    required double? maximumDiscount,
    required DateTime startsAt,
    required DateTime endsAt,
    required List<String> foodIds,
    required List<String> categoryIds,
    required OwnerPromotionStatus status,
    required String imageStyle,
  }) {
    if (title.trim().isEmpty) {
      throw ArgumentError('Promotion title is required.');
    }
    if (discountValue <= 0 ||
        (discountType == OwnerDiscountType.percentage && discountValue > 100)) {
      throw ArgumentError('Enter a valid discount amount.');
    }
    if (minimumOrder < 0) {
      throw ArgumentError('Minimum order cannot be negative.');
    }
    if (!endsAt.isAfter(startsAt)) {
      throw ArgumentError('End date must be after start date.');
    }
    final promotion = editing == null
        ? OwnerPromotion(
            id: 'promo-${_nextId++}',
            title: title.trim(),
            description: description.trim(),
            discountType: discountType,
            discountValue: discountValue,
            minimumOrder: minimumOrder,
            maximumDiscount: maximumDiscount,
            startsAt: startsAt,
            endsAt: endsAt,
            foodIds: List.unmodifiable(foodIds),
            categoryIds: List.unmodifiable(categoryIds),
            status: status,
            imageStyle: imageStyle,
          )
        : editing.copyWith(
            title: title.trim(),
            description: description.trim(),
            discountType: discountType,
            discountValue: discountValue,
            minimumOrder: minimumOrder,
            maximumDiscount: maximumDiscount,
            startsAt: startsAt,
            endsAt: endsAt,
            foodIds: List.unmodifiable(foodIds),
            categoryIds: List.unmodifiable(categoryIds),
            status: status,
            imageStyle: imageStyle,
          );
    if (editing == null) {
      _promotions.add(promotion);
    } else {
      final index = _promotions.indexWhere((item) => item.id == editing.id);
      if (index < 0) throw StateError('Promotion no longer exists.');
      _promotions[index] = promotion;
    }
    notifyListeners();
  }

  void setStatus(String id, OwnerPromotionStatus status) {
    final index = _promotions.indexWhere((promotion) => promotion.id == id);
    if (index < 0) throw StateError('Promotion no longer exists.');
    _promotions[index] = _promotions[index].copyWith(status: status);
    notifyListeners();
  }

  void delete(String id) {
    _promotions.removeWhere((promotion) => promotion.id == id);
    notifyListeners();
  }
}

class OwnerPromotionsScreen extends StatefulWidget {
  const OwnerPromotionsScreen({super.key});

  @override
  State<OwnerPromotionsScreen> createState() => _OwnerPromotionsScreenState();
}

class _OwnerPromotionsScreenState extends State<OwnerPromotionsScreen> {
  final _search = TextEditingController();
  String _query = '';
  OwnerPromotionStatus? _status;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Promotions')),
    floatingActionButton: FloatingActionButton.extended(
      onPressed: () => _ownerPush(context, const OwnerPromotionFormScreen()),
      icon: const Icon(Icons.add_rounded),
      label: const Text('Create promotion'),
    ),
    body: AnimatedBuilder(
      animation: OwnerPromotionsService.instance,
      builder: (context, _) {
        final service = OwnerPromotionsService.instance;
        final promotions = service.promotions.where((promotion) {
          final matches = promotion.title.toLowerCase().contains(
            _query.toLowerCase(),
          );
          return matches && (_status == null || promotion.status == _status);
        }).toList();
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _PromotionMetric(
                  title: 'Total',
                  value: service.promotions.length,
                ),
                _PromotionMetric(title: 'Active', value: service.activeCount),
                _PromotionMetric(
                  title: 'Scheduled',
                  value: service.scheduledCount,
                ),
                _PromotionMetric(title: 'Expired', value: service.expiredCount),
              ],
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _search,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: const InputDecoration(
                hintText: 'Search promotions',
                prefixIcon: Icon(Icons.search_rounded),
              ),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<OwnerPromotionStatus?>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Filter by status'),
              items: [
                const DropdownMenuItem<OwnerPromotionStatus?>(
                  value: null,
                  child: Text('All statuses'),
                ),
                for (final status in OwnerPromotionStatus.values)
                  DropdownMenuItem(value: status, child: Text(status.label)),
              ],
              onChanged: (value) => setState(() => _status = value),
            ),
            const SizedBox(height: 12),
            if (promotions.isEmpty)
              const Padding(
                padding: EdgeInsets.all(28),
                child: Text('No promotions match this filter.'),
              )
            else
              for (final promotion in promotions)
                _OwnerPromotionCard(
                  promotion: promotion,
                  onTap: () => _ownerPush(
                    context,
                    OwnerPromotionDetailsScreen(promotionId: promotion.id),
                  ),
                ),
          ],
        );
      },
    ),
  );
}

class _PromotionMetric extends StatelessWidget {
  const _PromotionMetric({required this.title, required this.value});
  final String title;
  final int value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 48) / 2,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Text('$value', style: Theme.of(context).textTheme.titleLarge),
            Text(title),
          ],
        ),
      ),
    ),
  );
}

class _OwnerPromotionCard extends StatelessWidget {
  const _OwnerPromotionCard({required this.promotion, required this.onTap});
  final OwnerPromotion promotion;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    margin: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _OwnerFoodArtwork(style: promotion.imageStyle, height: 110),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        promotion.title,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                    ),
                    _PromotionStatusBadge(status: promotion.status),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${promotion.discountLabel} · ${promotion.discountType.label}',
                ),
                Text(
                  '${_ownerDate(promotion.startsAt)} – ${_ownerDate(promotion.endsAt)}',
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

String _ownerDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

class _PromotionStatusBadge extends StatelessWidget {
  const _PromotionStatusBadge({required this.status});
  final OwnerPromotionStatus status;

  @override
  Widget build(BuildContext context) => Chip(
    label: Text(status.label),
    backgroundColor: AppColors.brandSoftPeach,
    labelStyle: const TextStyle(
      color: AppColors.brandCharcoal,
      fontWeight: FontWeight.w700,
      fontSize: 11,
    ),
    side: BorderSide.none,
  );
}

class OwnerPromotionFormScreen extends StatefulWidget {
  const OwnerPromotionFormScreen({super.key, this.promotion});
  final OwnerPromotion? promotion;

  @override
  State<OwnerPromotionFormScreen> createState() =>
      _OwnerPromotionFormScreenState();
}

class _OwnerPromotionFormScreenState extends State<OwnerPromotionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _discount = TextEditingController();
  final _minimum = TextEditingController();
  final _maximum = TextEditingController();
  late OwnerDiscountType _type;
  late OwnerPromotionStatus _status;
  late DateTime _start;
  late DateTime _end;
  String _imageStyle = 'gold';
  final Set<String> _foodIds = {};
  final Set<String> _categoryIds = {};

  @override
  void initState() {
    super.initState();
    final promotion = widget.promotion;
    _title.text = promotion?.title ?? '';
    _description.text = promotion?.description ?? '';
    _discount.text = promotion == null ? '' : '${promotion.discountValue}';
    _minimum.text = promotion == null ? '0' : '${promotion.minimumOrder}';
    _maximum.text = promotion?.maximumDiscount == null
        ? ''
        : '${promotion!.maximumDiscount}';
    _type = promotion?.discountType ?? OwnerDiscountType.percentage;
    _status = promotion?.status ?? OwnerPromotionStatus.draft;
    _start = promotion?.startsAt ?? DateTime.now();
    _end = promotion?.endsAt ?? DateTime.now().add(const Duration(days: 7));
    _imageStyle = promotion?.imageStyle ?? 'gold';
    if (promotion != null) {
      _foodIds.addAll(promotion.foodIds);
      _categoryIds.addAll(promotion.categoryIds);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _discount.dispose();
    _minimum.dispose();
    _maximum.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: Text(
        widget.promotion == null ? 'Create promotion' : 'Edit promotion',
      ),
    ),
    body: Form(
      key: _formKey,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _OwnerFoodArtwork(style: _imageStyle, height: 140),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            initialValue: _imageStyle,
            decoration: const InputDecoration(
              labelText: 'Promotion image preview',
            ),
            items: const [
              DropdownMenuItem(value: 'gold', child: Text('Warm gold')),
              DropdownMenuItem(value: 'red', child: Text('Chili red')),
              DropdownMenuItem(value: 'peach', child: Text('Soft peach')),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _imageStyle = value);
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _title,
            decoration: const InputDecoration(labelText: 'Promotion title *'),
            onChanged: (_) => setState(() {}),
            validator: (value) =>
                value == null || value.trim().isEmpty ? 'Enter a title.' : null,
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _description,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'Description'),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<OwnerDiscountType>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Discount type'),
            items: [
              for (final type in OwnerDiscountType.values)
                DropdownMenuItem(value: type, child: Text(type.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _type = value);
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _discount,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: _type == OwnerDiscountType.percentage
                  ? 'Discount percentage *'
                  : 'Discount amount (ETB) *',
            ),
            validator: (value) {
              final amount = double.tryParse(value ?? '');
              if (amount == null ||
                  amount <= 0 ||
                  (_type == OwnerDiscountType.percentage && amount > 100)) {
                return _type == OwnerDiscountType.percentage
                    ? 'Enter a value greater than 0 and no more than 100.'
                    : 'Enter a discount above zero.';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _minimum,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(labelText: 'Minimum order (ETB)'),
            validator: (value) {
              final amount = double.tryParse(value ?? '');
              return amount == null || amount < 0
                  ? 'Enter a non-negative amount.'
                  : null;
            },
          ),
          const SizedBox(height: 14),
          if (_type == OwnerDiscountType.percentage)
            TextFormField(
              controller: _maximum,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Maximum discount (ETB, optional)',
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) return null;
                final amount = double.tryParse(value);
                return amount == null || amount < 0
                    ? 'Enter a non-negative maximum.'
                    : null;
              },
            ),
          const SizedBox(height: 14),
          _PromotionDateButton(
            label: 'Starts',
            date: _start,
            onTap: () => _pickDate(start: true),
          ),
          const SizedBox(height: 8),
          _PromotionDateButton(
            label: 'Ends',
            date: _end,
            onTap: () => _pickDate(start: false),
          ),
          if (!_end.isAfter(_start))
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Text(
                'End date must be after start date.',
                style: TextStyle(color: AppColors.brandDeepChiliRed),
              ),
            ),
          const SizedBox(height: 16),
          Text(
            'Applicable food items',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final food in OwnerFoodService.instance.foods)
                FilterChip(
                  label: Text(food.name),
                  selected: _foodIds.contains(food.id),
                  onSelected: (selected) => setState(
                    () => selected
                        ? _foodIds.add(food.id)
                        : _foodIds.remove(food.id),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Applicable categories',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Wrap(
            spacing: 8,
            children: [
              for (final category in OwnerFoodService.instance.categories)
                FilterChip(
                  label: Text(category.name),
                  selected: _categoryIds.contains(category.id),
                  onSelected: (selected) => setState(
                    () => selected
                        ? _categoryIds.add(category.id)
                        : _categoryIds.remove(category.id),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<OwnerPromotionStatus>(
            initialValue: _status,
            decoration: const InputDecoration(labelText: 'Promotion status'),
            items: [
              for (final status in OwnerPromotionStatus.values)
                DropdownMenuItem(value: status, child: Text(status.label)),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _status = value);
            },
          ),
          const SizedBox(height: 14),
          _PromotionPreview(
            title: _title.text,
            discount: _discount.text,
            type: _type,
            style: _imageStyle,
          ),
          const SizedBox(height: 18),
          FilledButton(
            onPressed: _save,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
            child: Text(
              widget.promotion == null ? 'Save promotion' : 'Save changes',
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

  Future<void> _pickDate({required bool start}) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: start ? _start : _end,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 730)),
    );
    if (selected == null) return;
    setState(() {
      if (start) {
        _start = selected;
      } else {
        _end = selected;
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate() || !_end.isAfter(_start)) return;
    OwnerPromotionsService.instance.save(
      editing: widget.promotion,
      title: _title.text,
      description: _description.text,
      discountType: _type,
      discountValue: double.parse(_discount.text),
      minimumOrder: double.parse(_minimum.text),
      maximumDiscount:
          _type == OwnerDiscountType.percentage &&
              _maximum.text.trim().isNotEmpty
          ? double.parse(_maximum.text)
          : null,
      startsAt: _start,
      endsAt: _end,
      foodIds: _foodIds.toList(),
      categoryIds: _categoryIds.toList(),
      status: _status,
      imageStyle: _imageStyle,
    );
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          widget.promotion == null
              ? 'Promotion created.'
              : 'Promotion updated.',
        ),
      ),
    );
  }
}

class _PromotionDateButton extends StatelessWidget {
  const _PromotionDateButton({
    required this.label,
    required this.date,
    required this.onTap,
  });
  final String label;
  final DateTime date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    onPressed: onTap,
    icon: const Icon(Icons.calendar_today_outlined),
    label: Text('$label: ${_ownerDate(date)}'),
    style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48)),
  );
}

class _PromotionPreview extends StatelessWidget {
  const _PromotionPreview({
    required this.title,
    required this.discount,
    required this.type,
    required this.style,
  });
  final String title;
  final String discount;
  final OwnerDiscountType type;
  final String style;

  @override
  Widget build(BuildContext context) => Card(
    clipBehavior: Clip.antiAlias,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _OwnerFoodArtwork(style: style, height: 90),
        ListTile(
          title: Text(title.trim().isEmpty ? 'Promotion preview' : title),
          subtitle: Text(
            '${discount.isEmpty ? '0' : discount}${type == OwnerDiscountType.percentage ? '% off' : ' ETB off'}',
          ),
        ),
      ],
    ),
  );
}

class OwnerPromotionDetailsScreen extends StatelessWidget {
  const OwnerPromotionDetailsScreen({super.key, required this.promotionId});
  final String promotionId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: OwnerPromotionsService.instance,
    builder: (context, _) {
      final promotion = OwnerPromotionsService.instance.byId(promotionId);
      if (promotion == null) {
        return const Scaffold(
          body: Center(child: Text('Promotion not found.')),
        );
      }
      final service = OwnerPromotionsService.instance;
      final applicableFoods = OwnerFoodService.instance.foods
          .where(
            (food) =>
                promotion.foodIds.contains(food.id) ||
                promotion.categoryIds.contains(food.categoryId),
          )
          .toList();
      return Scaffold(
        appBar: AppBar(title: const Text('Promotion details')),
        body: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _OwnerFoodArtwork(style: promotion.imageStyle, height: 150),
            const SizedBox(height: 14),
            Text(
              promotion.title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            _PromotionStatusBadge(status: promotion.status),
            Text(promotion.description),
            const SizedBox(height: 14),
            _OwnerAccountInfoRow(
              label: 'Discount',
              value: promotion.discountLabel,
            ),
            _OwnerAccountInfoRow(
              label: 'Type',
              value: promotion.discountType.label,
            ),
            _OwnerAccountInfoRow(
              label: 'Minimum order',
              value: '${_formatEtb(promotion.minimumOrder)} ETB',
            ),
            _OwnerAccountInfoRow(
              label: 'Maximum discount',
              value: promotion.maximumDiscount == null
                  ? 'No limit'
                  : '${_formatEtb(promotion.maximumDiscount!)} ETB',
            ),
            _OwnerAccountInfoRow(
              label: 'Validity',
              value:
                  '${_ownerDate(promotion.startsAt)} – ${_ownerDate(promotion.endsAt)}',
            ),
            Text(
              'Applicable food items',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            if (applicableFoods.isEmpty)
              const Text('All menu items apply unless selected above.')
            else
              for (final food in applicableFoods) Text('• ${food.name}'),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _ownerPush(
                context,
                OwnerPromotionFormScreen(promotion: promotion),
              ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit promotion'),
            ),
            OutlinedButton.icon(
              onPressed: promotion.status == OwnerPromotionStatus.active
                  ? () => service.setStatus(
                      promotion.id,
                      OwnerPromotionStatus.paused,
                    )
                  : () => service.setStatus(
                      promotion.id,
                      OwnerPromotionStatus.active,
                    ),
              icon: Icon(
                promotion.status == OwnerPromotionStatus.active
                    ? Icons.pause_rounded
                    : Icons.play_arrow_rounded,
              ),
              label: Text(
                promotion.status == OwnerPromotionStatus.active
                    ? 'Pause promotion'
                    : 'Activate promotion',
              ),
            ),
            TextButton.icon(
              onPressed: () => _delete(context, promotion),
              icon: const Icon(Icons.delete_outline_rounded),
              label: const Text('Delete promotion'),
            ),
          ],
        ),
      );
    },
  );

  Future<void> _delete(BuildContext context, OwnerPromotion promotion) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete promotion?'),
        content: Text('${promotion.title} will be removed from this demo.'),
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
    if (confirm == true && context.mounted) {
      OwnerPromotionsService.instance.delete(promotion.id);
      Navigator.pop(context);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Promotion deleted.')));
    }
  }
}
