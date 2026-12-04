part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 59 — CART ITEM DETAILS
// ═══════════════════════════════════════════════════════════════════════════════

class CartItemDetailsScreen extends StatelessWidget {
  const CartItemDetailsScreen({super.key, required this.item});
  final CartItem item;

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
          'Cart Item Details',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 120),
        children: [
          // Large Food Image
          ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.network(
              item.food.image,
              height: 240,
              width: double.infinity,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                height: 240,
                width: double.infinity,
                color: AppColors.lightOrange,
                child: Icon(
                  Icons.restaurant_rounded,
                  color: AppColors.primaryTextColor,
                  size: 64,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Food Name & Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  item.food.name,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              if (item.food.badge != null)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.ember,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    item.food.badge!,
                    style: TextStyle(
                      color: AppColors.primaryTextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),

          // Category & Restaurant
          Text(
            '${item.food.category} • from ${item.restaurant.name}',
            style: TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          // Description
          Text(
            item.food.description,
            style: TextStyle(
              color: AppColors.primaryText,
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 20),

          // Selected Customization Breakdown Card
          _DetailSectionCard(
            title: 'Selected Customization',
            child: Column(
              children: [
                _CartItemDetailRow(label: 'Portion / Size', value: item.size),
                _CartItemDetailRow(label: 'Spice Level', value: item.spiceLevel),
                if (item.extraInjera)
                  const _CartItemDetailRow(label: 'Extra Injera', value: '+30 ETB'),
                if (item.extraSauce)
                  const _CartItemDetailRow(label: 'Extra Sauce', value: '+20 ETB'),
                if (item.extraCheese)
                  const _CartItemDetailRow(label: 'Extra Cheese', value: '+25 ETB'),
                if (item.noOnion)
                  const _CartItemDetailRow(label: 'Special Preference', value: 'No Onions'),
                if (item.noTomato)
                  const _CartItemDetailRow(label: 'Special Preference', value: 'No Tomato'),
                if (item.specialInstructions.isNotEmpty)
                  _CartItemDetailRow(
                    label: 'Kitchen Note',
                    value: '"${item.specialInstructions}"',
                  ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Item Price Breakdown Card
          _DetailSectionCard(
            title: 'Price Calculation',
            child: Column(
              children: [
                _CartItemDetailRow(
                  label: 'Base Item Price',
                  value: '${item.food.price} ETB',
                ),
                if (item.addonCost != 0)
                  _CartItemDetailRow(
                    label: 'Customization Add-ons',
                    value: '${item.addonCost > 0 ? "+" : ""}${item.addonCost} ETB',
                  ),
                _CartItemDetailRow(
                  label: 'Unit Price',
                  value: '${item.unitPrice} ETB',
                ),
                _CartItemDetailRow(
                  label: 'Selected Quantity',
                  value: '× ${item.quantity}',
                ),
                const Divider(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Item Total',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    Text(
                      '${item.lineTotal} ETB',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w900,
                        color: AppColors.ember,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
          decoration: BoxDecoration(
            color: AppColors.cardSurface,
            boxShadow: [
              BoxShadow(
                color: Color(0x10000000),
                blurRadius: 10,
                offset: Offset(0, -3),
              ),
            ],
          ),
          child: Row(
            children: [
              // Remove Item Button
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      AppRoutes.feature(RemoveItemConfirmationScreen(item: item)),
                    );
                  },
                  icon: const Icon(Icons.delete_outline_rounded, color: AppColors.deepOrange),
                  label: const Text('Remove'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepOrange,
                    side: const BorderSide(color: AppColors.deepOrange),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Edit Item Button
              Expanded(
                flex: 2,
                child: PrimaryButton(
                  label: 'Edit Item',
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      AppRoutes.feature(EditCartItemScreen(item: item)),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetailSectionCard extends StatelessWidget {
  const _DetailSectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(color: Color(0x0C000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _CartItemDetailRow extends StatelessWidget {
  const _CartItemDetailRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
