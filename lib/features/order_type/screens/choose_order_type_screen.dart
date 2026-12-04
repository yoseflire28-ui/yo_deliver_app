part of '../../../app/app.dart';

class ChooseOrderTypeScreen extends StatefulWidget {
  const ChooseOrderTypeScreen({
    super.key,
    required this.restaurant,
    this.initialType,
  });

  final PhaseRestaurant restaurant;
  final OrderTypeOption? initialType;

  @override
  State<ChooseOrderTypeScreen> createState() => _ChooseOrderTypeScreenState();
}

class _ChooseOrderTypeScreenState extends State<ChooseOrderTypeScreen> {
  OrderTypeOption? _selectedType;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType;
  }

  void _onContinue() {
    if (_selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an order type to continue.'),
          backgroundColor: AppColors.cardSurface,
        ),
      );
      return;
    }

    switch (_selectedType!) {
      case OrderTypeOption.delivery:
        Navigator.push(
          context,
          AppRoutes.feature(
            DeliveryInformationScreen(restaurant: widget.restaurant),
          ),
        );
      case OrderTypeOption.dineIn:
        Navigator.push(
          context,
          AppRoutes.feature(
            DineInQrScannerScreen(restaurant: widget.restaurant),
          ),
        );
      case OrderTypeOption.pickup:
        Navigator.push(
          context,
          AppRoutes.feature(
            PickupInformationScreen(restaurant: widget.restaurant),
          ),
        );
    }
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
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                children: [
                  Text(
                    'Choose Your Order Type',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'How would you like to enjoy your food?',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Selected Restaurant Summary Pill
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: Image.network(
                            widget.restaurant.image,
                            width: 44,
                            height: 44,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(
                              width: 44,
                              height: 44,
                              color: AppColors.lightOrange,
                              child: Icon(
                                Icons.restaurant_rounded,
                                color: AppColors.primaryTextColor,
                                size: 22,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.restaurant.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${widget.restaurant.cuisine} • Hossana',
                                style: TextStyle(
                                  color: AppColors.secondaryText,
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_cartCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.ember.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '$_cartCount items',
                              style: const TextStyle(
                                color: AppColors.deepOrange,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Order Type 1: Delivery
                  _OrderTypeCard(
                    option: OrderTypeOption.delivery,
                    badgeText: 'Most Popular',
                    extraDetail: 'Delivered to your doorstep in 25–35 min',
                    isSelected: _selectedType == OrderTypeOption.delivery,
                    onTap: () => setState(() => _selectedType = OrderTypeOption.delivery),
                  ),
                  const SizedBox(height: 14),

                  // Order Type 2: Dine-in
                  _OrderTypeCard(
                    option: OrderTypeOption.dineIn,
                    badgeText: 'Table Service',
                    extraDetail: 'Scan table QR code to dine at the restaurant',
                    isSelected: _selectedType == OrderTypeOption.dineIn,
                    onTap: () => setState(() => _selectedType = OrderTypeOption.dineIn),
                  ),
                  const SizedBox(height: 14),

                  // Order Type 3: Pickup
                  _OrderTypeCard(
                    option: OrderTypeOption.pickup,
                    badgeText: 'Zero Fees',
                    extraDetail: 'Skip waiting & collect when freshly packed',
                    isSelected: _selectedType == OrderTypeOption.pickup,
                    onTap: () => setState(() => _selectedType = OrderTypeOption.pickup),
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ),

            // Sticky Bottom Action Bar (Inner Flow)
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
                key: const Key('choose-order-type-continue-button'),
                label: _selectedType == null
                    ? 'Select an Option'
                    : 'Continue with ${_selectedType!.title}',
                onPressed: _selectedType == null ? null : _onContinue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OrderTypeCard extends StatelessWidget {
  const _OrderTypeCard({
    required this.option,
    required this.badgeText,
    required this.extraDetail,
    required this.isSelected,
    required this.onTap,
  });

  final OrderTypeOption option;
  final String badgeText;
  final String extraDetail;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppColors.cardSurface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? AppColors.ember : AppColors.border,
            width: isSelected ? 2.2 : 1.2,
          ),
          boxShadow: [
            BoxShadow(
              color: isSelected
                  ? AppColors.ember.withValues(alpha: 0.16)
                  : const Color(0x0C000000),
              blurRadius: isSelected ? 14 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Icon Container
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: isSelected
                    ? AppColors.ember
                    : AppColors.background,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                option.icon,
                size: 28,
                color: isSelected ? AppColors.primaryTextColor : AppColors.ember,
              ),
            ),
            const SizedBox(width: 16),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        option.title,
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppColors.ember.withValues(alpha: 0.14)
                              : AppColors.background,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          badgeText,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            color: isSelected
                                ? AppColors.deepOrange
                                : AppColors.secondaryText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    option.description,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.3,
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    extraDetail,
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),

            // Selection Indicator
            Container(
              width: 24,
              height: 24,
              margin: const EdgeInsets.only(top: 2),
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
                      size: 16,
                      color: AppColors.primaryTextColor,
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
