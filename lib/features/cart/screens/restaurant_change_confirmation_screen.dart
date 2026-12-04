part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 63 — RESTAURANT CHANGE CONFIRMATION
// ═══════════════════════════════════════════════════════════════════════════════

class RestaurantChangeConfirmationScreen extends StatelessWidget {
  const RestaurantChangeConfirmationScreen({
    super.key,
    required this.currentRestaurant,
    required this.newRestaurant,
    required this.pendingItem,
  });

  final PhaseRestaurant currentRestaurant;
  final PhaseRestaurant newRestaurant;
  final CartItem pendingItem;

  void _onClearAndSwitch(BuildContext context) {
    CartService.instance.clearAndAdd(pendingItem);

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Cart switched to "${newRestaurant.name}". Added "${pendingItem.food.name}".',
        ),
        backgroundColor: AppColors.cardSurface,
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
        leading: BackButton(
          color: AppColors.primaryText,
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Switch Restaurant?',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 12),

              // Swap icon badge
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.deepOrange.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.swap_horiz_rounded,
                    size: 42,
                    color: AppColors.deepOrange,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              Text(
                'Switch Restaurant?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Your cart contains items from ${currentRestaurant.name}. Switching restaurants will remove your current cart items.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.secondaryText,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),

              // Comparison card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(color: Color(0x0C000000), blurRadius: 8, offset: Offset(0, 2)),
                  ],
                ),
                child: Column(
                  children: [
                    // Current Restaurant
                    _RestaurantRow(
                      badgeText: 'CURRENT CART',
                      badgeColor: AppColors.deepOrange,
                      name: currentRestaurant.name,
                      cuisine: currentRestaurant.cuisine,
                      icon: Icons.remove_circle_outline_rounded,
                      iconColor: AppColors.deepOrange,
                      subtitle: 'All items will be cleared',
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12),
                      child: Row(
                        children: [
                          Expanded(child: Divider()),
                          Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Icon(Icons.arrow_downward_rounded, color: AppColors.secondaryText, size: 18),
                          ),
                          Expanded(child: Divider()),
                        ],
                      ),
                    ),
                    // New Restaurant
                    _RestaurantRow(
                      badgeText: 'NEW RESTAURANT',
                      badgeColor: Colors.green.shade700,
                      name: newRestaurant.name,
                      cuisine: newRestaurant.cuisine,
                      icon: Icons.add_circle_outline_rounded,
                      iconColor: Colors.green.shade700,
                      subtitle: 'Adding: ${pendingItem.food.name} (×${pendingItem.quantity})',
                    ),
                  ],
                ),
              ),

              const Spacer(),

              // Action Buttons
              Column(
                children: [
                  PrimaryButton(
                    label: 'Clear Cart & Switch',
                    onPressed: () => _onClearAndSwitch(context),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.secondaryText,
                      side: BorderSide(color: AppColors.secondaryText),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      minimumSize: const Size(double.infinity, 52),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Keep Current Cart',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RestaurantRow extends StatelessWidget {
  const _RestaurantRow({
    required this.badgeText,
    required this.badgeColor,
    required this.name,
    required this.cuisine,
    required this.icon,
    required this.iconColor,
    required this.subtitle,
  });

  final String badgeText;
  final Color badgeColor;
  final String name;
  final String cuisine;
  final IconData icon;
  final Color iconColor;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: iconColor, size: 24),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withAlpha(20),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    color: badgeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                name,
                style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
              Text(
                cuisine,
                style: TextStyle(color: AppColors.secondaryText, fontSize: 12),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: TextStyle(
                  color: badgeColor,
                  fontWeight: FontWeight.w600,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
