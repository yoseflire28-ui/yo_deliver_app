part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 108 — MY ADDRESSES
// ═══════════════════════════════════════════════════════════════════════════════

class MyAddressesScreen extends StatelessWidget {
  const MyAddressesScreen({super.key});

  void _confirmDelete(BuildContext context, DeliveryAddress addr) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Delete Address', style: TextStyle(fontWeight: FontWeight.w900, color: AppColors.primaryText)),
        content: Text('Are you sure you want to delete "${addr.label}"? This cannot be undone.', style: TextStyle(color: AppColors.secondaryText)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.w700)),
          ),
          TextButton(
            onPressed: () {
              CheckoutService.instance.removeAddress(addr.id);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Address "${addr.label}" removed.'),
                  behavior: SnackBarBehavior.floating,
                  backgroundColor: AppColors.cardSurface,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: AppColors.deepOrange, fontWeight: FontWeight.w900)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final checkout = CheckoutService.instance;

    return ListenableBuilder(
      listenable: checkout,
      builder: (context, _) {
        final addresses = checkout.addresses;

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            leading: BackButton(onPressed: () => Navigator.pop(context)),
            title: Text(
              'My Addresses',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
            ),
            centerTitle: true,
          ),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [

              if (addresses.isEmpty) ...[
                const SizedBox(height: 40),
                Center(
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: AppColors.ember.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.location_off_rounded, size: 48, color: AppColors.ember),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'No Addresses Saved',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Add your home, office or delivery spots for faster checkout.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: AppColors.secondaryText, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'SAVED LOCATIONS (${addresses.length})',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: AppColors.secondaryText,
                      ),
                    ),
                    Text(
                      'Tap to set default',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.secondaryText.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ...addresses.map((addr) {
                  final isDefault = addr.isDefault;
                  final icon = switch (addr.label.toLowerCase()) {
                    'home' => Icons.home_rounded,
                    'work' => Icons.work_rounded,
                    _ => Icons.location_on_rounded,
                  };

                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isDefault ? AppColors.ember : AppColors.secondaryText.withValues(alpha: 0.15),
                        width: isDefault ? 2 : 1,
                      ),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x0C000000),
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppColors.ember.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(icon, color: AppColors.ember, size: 20),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      addr.label,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w900,
                                        color: AppColors.primaryText,
                                      ),
                                    ),
                                    if (isDefault) ...[
                                      const SizedBox(width: 8),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                        decoration: BoxDecoration(
                                          color: AppColors.ember,
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: const Text(
                                          'DEFAULT',
                                          style: TextStyle(
                                            color: AppColors.pureWhite,
                                            fontSize: 9,
                                            fontWeight: FontWeight.w900,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.edit_outlined, size: 19, color: AppColors.secondaryText),
                                onPressed: () => Navigator.push(
                                  context,
                                  AppRoutes.feature(ProfileEditAddressScreen(address: addr)),
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete_outline_rounded, size: 19, color: AppColors.deepOrange),
                                onPressed: () => _confirmDelete(context, addr),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            addr.fullAddress,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.primaryText,
                            ),
                          ),
                          if (addr.landmark.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              'Landmark: ${addr.landmark}',
                              style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                            ),
                          ],
                          if (addr.instructions.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              'Note: ${addr.instructions}',
                              style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: AppColors.secondaryText.withValues(alpha: 0.8)),
                            ),
                          ],
                          const SizedBox(height: 12),
                          if (!isDefault)
                            InkWell(
                              onTap: () {
                                checkout.setDefaultAddress(addr.id);
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('"${addr.label}" set as default delivery address.'),
                                    behavior: SnackBarBehavior.floating,
                                    backgroundColor: AppColors.cardSurface,
                                  ),
                                );
                              },
                              borderRadius: BorderRadius.circular(8),
                              child: const Padding(
                                padding: EdgeInsets.symmetric(vertical: 4),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.ember),
                                    SizedBox(width: 6),
                                    Text(
                                      'Set as Default Delivery Address',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.ember,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
            ],
          ),
          bottomNavigationBar: Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x10000000),
                  blurRadius: 12,
                  offset: Offset(0, -3),
                ),
              ],
            ),
            child: PrimaryButton(
              label: '+ Add New Address',
              onPressed: () => Navigator.push(
                context,
                AppRoutes.feature(const AddAddressScreen()),
              ),
            ),
          ),
        );
      },
    );
  }
}
