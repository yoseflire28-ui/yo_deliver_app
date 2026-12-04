part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 62 — EMPTY CART
// ═══════════════════════════════════════════════════════════════════════════════

class EmptyCartScreen extends StatelessWidget {
  const EmptyCartScreen({super.key, this.isTab = false});

  final bool isTab;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        automaticallyImplyLeading: !isTab,
        leading: isTab
            ? null
            : BackButton(
                color: AppColors.primaryText,
                onPressed: () => Navigator.pop(context),
              ),
        title: const Text(
          'My Cart',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 20),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(),

              // Empty Cart Illustration Badge
              Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  color: AppColors.ember.withAlpha(20),
                  shape: BoxShape.circle,
                ),
                child: const Center(
                  child: Icon(
                    Icons.remove_shopping_cart_outlined,
                    size: 68,
                    color: AppColors.ember,
                  ),
                ),
              ),
              const SizedBox(height: 28),

              // Friendly Message
              Text(
                'Your Cart is Empty',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w900,
                  color: AppColors.primaryText,
                ),
              ),
              const SizedBox(height: 10),

              Text(
                'Discover delicious meals and add your favorites to your cart.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.secondaryText,
                  height: 1.5,
                ),
              ),

              const Spacer(flex: 2),

              // Browse Restaurants Button (Navigates to restaurant discovery flow)
              PrimaryButton(
                label: 'Browse Restaurants',
                onPressed: () => _selectMainTabFromInnerFlow(context, 0),
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
