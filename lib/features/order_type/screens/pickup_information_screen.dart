part of '../../../app/app.dart';

class PickupInformationScreen extends StatefulWidget {
  const PickupInformationScreen({
    super.key,
    required this.restaurant,
    this.initialData,
  });

  final PhaseRestaurant restaurant;
  final PickupDetailsData? initialData;

  @override
  State<PickupInformationScreen> createState() =>
      _PickupInformationScreenState();
}

class _PickupInformationScreenState extends State<PickupInformationScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;

  String _selectedPickupTime = 'Ready in 20 min (ASAP)';
  final _formKey = GlobalKey<FormState>();

  static const _timeSlots = [
    'Ready in 20 min (ASAP)',
    'In 35 min (09:30 AM)',
    'In 50 min (09:45 AM)',
    'In 1 hour 15 min',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialData?.customerName ?? 'Abebe Kebede',
    );
    _phoneController = TextEditingController(
      text: widget.initialData?.phoneNumber ?? '+251 91 234 5678',
    );
    _selectedPickupTime = widget.initialData?.pickupTime ?? 'Ready in 20 min (ASAP)';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  void _onConfirmPickup() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final pickupData = PickupDetailsData(
      customerName: _nameController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      pickupTime: _selectedPickupTime,
      restaurantName: widget.restaurant.name,
      restaurantAddress: 'Hossana Center, Road 04, Hossana',
      estimatedPrepTime: '15–25 min prep time',
      instructions: 'Please collect your order at the restaurant counter.',
    );

    Navigator.push(
      context,
      AppRoutes.feature(
        OrderTypeConfirmationScreen(
          selectionState: OrderTypeSelectionState(
            type: OrderTypeOption.pickup,
            restaurant: widget.restaurant,
            pickupDetails: pickupData,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: const YoLogo(size: 34),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  children: [
                    Text(
                      'Pickup Information',
                      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "Review where and when you'll collect your order.",
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Restaurant Information Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.border),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0C000000),
                            blurRadius: 10,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(14),
                                child: Image.network(
                                  widget.restaurant.image,
                                  width: 60,
                                  height: 60,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 60,
                                    height: 60,
                                    color: AppColors.lightOrange,
                                    child: Icon(
                                      Icons.restaurant_rounded,
                                      color: AppColors.pureWhite,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.restaurant.name,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      'Hossana Center, Road 04, Hossana',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.secondaryText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: AppColors.background,
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            widget.restaurant.distance.isEmpty
                                                ? '1.2 km away'
                                                : '${widget.restaurant.distance} away',
                                            style: const TextStyle(
                                              fontSize: 10,
                                              fontWeight: FontWeight.w700,
                                              color: AppColors.deepOrange,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          widget.restaurant.open
                                              ? '• Open Now'
                                              : '• Closed',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w800,
                                            color: widget.restaurant.open
                                                ? const Color(0xFF0E9F6E)
                                                : AppColors.secondaryText,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24, color: AppColors.border),
                          Row(
                            children: [
                              Icon(Icons.timer_outlined, size: 18, color: AppColors.ember),
                              SizedBox(width: 8),
                              Text(
                                'Estimated Preparation Time:',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.secondaryText,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Spacer(),
                              Text(
                                '15–25 min',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.deepOrange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Pickup Details Form: Customer Name & Phone
                    Text(
                      'Pickup Contact Information',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nameController,
                      decoration: yoInput(
                        'Collector Full Name',
                        hint: 'Abebe Kebede',
                        prefix: Icon(Icons.person_outline_rounded, color: AppColors.secondaryText),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter collector name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: yoInput(
                        'Phone for Notification',
                        hint: '+251 9XX XXX XXX',
                        prefix: Icon(Icons.phone_outlined, color: AppColors.secondaryText),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter phone number';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Estimated Pickup Time Selector
                    Text(
                      'Select Pickup Time',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                        color: AppColors.primaryText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Column(
                      children: _timeSlots.map((slot) {
                        final isSelected = _selectedPickupTime == slot;
                        return InkWell(
                          onTap: () => setState(() => _selectedPickupTime = slot),
                          borderRadius: BorderRadius.circular(14),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppColors.cardSurface,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected ? AppColors.ember : AppColors.border,
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 20,
                                  color: isSelected ? AppColors.ember : AppColors.secondaryText,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    slot,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                                      color: isSelected ? AppColors.deepOrange : AppColors.primaryText,
                                    ),
                                  ),
                                ),
                                Container(
                                  width: 20,
                                  height: 20,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: isSelected ? AppColors.ember : const Color(0xFFBDB2A7),
                                      width: 2,
                                    ),
                                    color: isSelected ? AppColors.ember : Colors.transparent,
                                  ),
                                  child: isSelected
                                      ? Icon(
                                          Icons.check,
                                          size: 13,
                                          color: AppColors.pureWhite,
                                        )
                                      : null,
                                ),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),

                    // Pickup Instructions Card
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.cardSurface,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.storefront_outlined,
                                color: AppColors.lightOrange,
                                size: 20,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Pickup Counter Instructions',
                                style: TextStyle(
                                  color: AppColors.pureWhite,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 8),
                          Text(
                            '• Please collect your order at the restaurant counter.\n• Present your digital order receipt or mention your name to the staff.\n• 0 ETB Delivery Fee applied (Free Self Pickup).',
                            style: TextStyle(
                              color: AppColors.lightText,
                              fontSize: 12,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Sticky Bottom CTA
            Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
              decoration: BoxDecoration(
                color: AppColors.background,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x10000000),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: PrimaryButton(
                key: const Key('confirm-pickup-button'),
                label: 'Confirm Pickup',
                onPressed: _onConfirmPickup,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
