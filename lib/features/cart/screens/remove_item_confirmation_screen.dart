part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 61 — REMOVE ITEM CONFIRMATION
// ═══════════════════════════════════════════════════════════════════════════════

class RemoveItemConfirmationScreen extends StatelessWidget {
  const RemoveItemConfirmationScreen({super.key, required this.item});
  final CartItem item;

  void _onConfirmRemove(BuildContext context) {
    final cart = CartService.instance;
    cart.removeItem(item.id);

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "${item.food.name}" from your cart.'),
        backgroundColor: AppColors.cardSurface,
        action: SnackBarAction(
          label: 'UNDO',
          textColor: AppColors.ember,
          onPressed: () {
            cart.addItem(item);
          },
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
        leading: BackButton(
          color: AppColors.primaryText,
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Remove Item',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            children: [
              const Spacer(),

              // Food Image in Rounded Container
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: Image.network(
                  item.food.image,
                  height: 180,
                  width: 180,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => Container(
                    height: 180,
                    width: 180,
                    color: AppColors.lightOrange,
                    child: Icon(
                      Icons.restaurant_rounded,
                      color: AppColors.primaryTextColor,
                      size: 60,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Title and confirmation
              Text(
                'Remove "${item.food.name}"?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 8),

              Text(
                'Quantity: ${item.quantity}  •  ${item.lineTotal} ETB',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.ember,
                ),
              ),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: AppColors.deepOrange.withAlpha(15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.deepOrange.withAlpha(40)),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: AppColors.deepOrange, size: 22),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'This item and its selected customizations will be removed from your current order.',
                        style: TextStyle(
                          color: AppColors.deepOrange,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const Spacer(flex: 2),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.secondaryText,
                        side: BorderSide(color: AppColors.secondaryText),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'Cancel',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: () => _onConfirmRemove(context),
                      icon: Icon(Icons.delete_outline_rounded, color: AppColors.primaryTextColor),
                      label: const Text(
                        'Remove Item',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.deepOrange,
                        foregroundColor: AppColors.primaryTextColor,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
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
