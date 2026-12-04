part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 106 — PROFILE HOME
// ═══════════════════════════════════════════════════════════════════════════════

class ProfileHomeScreen extends StatelessWidget {
  const ProfileHomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final profileService = ProfileService.instance;
    final checkoutService = CheckoutService.instance;

    return ListenableBuilder(
      listenable: Listenable.merge([profileService, checkoutService]),
      builder: (context, _) {
        if (!profileService.isInitialized) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(title: Text('Profile')),
            body: const AppLoadingContent(message: 'Loading your profile...'),
          );
        }
        final profile = profileService.profile;

        return Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
              children: [
                // Top Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Profile',
                      style: TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        color: AppColors.primaryText,
                        letterSpacing: -0.5,
                      ),
                    ),
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'Account Settings',
                          onPressed: () => Navigator.push(
                            context,
                            AppRoutes.feature(const AccountSettingsScreen()),
                          ),
                          icon: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: AppColors.cardSurface,
                              shape: BoxShape.circle,
                              boxShadow: const [
                                BoxShadow(
                                  color: Color(0x0C000000),
                                  blurRadius: 8,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.settings_outlined,
                              color: AppColors.primaryText,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Profile Card
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface,
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x10000000),
                        blurRadius: 14,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          ClipOval(
                            child: Image.network(
                              profile.photoUrl,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => Container(
                                width: 72,
                                height: 72,
                                color: AppColors.lightOrange,
                                child: const Icon(
                                  Icons.person_rounded,
                                  color: AppColors.pureWhite,
                                  size: 38,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Flexible(
                                      child: Text(
                                        profile.name,
                                        style: TextStyle(
                                          fontSize: 19,
                                          fontWeight: FontWeight.w900,
                                          color: AppColors.primaryText,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    const Icon(
                                      Icons.verified_rounded,
                                      color: AppColors.ember,
                                      size: 18,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  profile.phone,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: AppColors.secondaryText,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  profile.email,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.secondaryText.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Divider(
                        color: AppColors.secondaryText.withValues(alpha: 0.1),
                        height: 1,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                AppRoutes.feature(const EditProfileScreen()),
                              ),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: AppColors.ember),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                              ),
                              icon: const Icon(
                                Icons.edit_outlined,
                                size: 16,
                                color: AppColors.ember,
                              ),
                              label: const Text(
                                'Edit Profile',
                                style: TextStyle(
                                  color: AppColors.ember,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const ProfileSectionTitle(title: 'Activity & Favorites'),

                ProfileMenuTile(
                  icon: Icons.storefront_outlined,
                  title: 'Restaurant Owner',
                  subtitle: 'Open your restaurant management tools',
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const OwnerLoginScreen()),
                  ),
                ),

                ProfileMenuTile(
                  icon: Icons.location_on_outlined,
                  title: 'My Addresses',
                  subtitle:
                      '${checkoutService.addresses.length} saved delivery locations',
                  badgeCount: checkoutService.addresses.length,
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const MyAddressesScreen()),
                  ),
                ),

                ProfileMenuTile(
                  icon: Icons.favorite_border_rounded,
                  title: 'Favorite Restaurants',
                  subtitle:
                      '${profileService.favoriteRestaurants.length} saved restaurants',
                  badgeCount: profileService.favoriteRestaurants.length,
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const MyFavoriteRestaurantsScreen()),
                  ),
                ),

                ProfileMenuTile(
                  icon: Icons.restaurant_menu_rounded,
                  title: 'Favorite Foods',
                  subtitle:
                      '${profileService.favoriteFoods.length} saved dishes',
                  badgeCount: profileService.favoriteFoods.length,
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const MyFavoriteFoodsScreen()),
                  ),
                ),

                ProfileMenuTile(
                  icon: Icons.rate_review_outlined,
                  title: 'My Reviews & Ratings',
                  subtitle: 'View ratings for restaurants and riders',
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const MyReviewsScreen()),
                  ),
                ),

                ProfileMenuTile(
                  icon: Icons.receipt_long_outlined,
                  title: 'Order History',
                  subtitle: 'Past deliveries, pickups and dine-ins',
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const OrderHistoryScreen()),
                  ),
                ),

                ProfileMenuTile(
                  icon: Icons.support_agent_rounded,
                  title: 'Help & Support',
                  subtitle: 'FAQs, contact support and complaints',
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const HelpCenterScreen()),
                  ),
                ),

                const ProfileSectionTitle(title: 'Preferences & System'),

                ProfileMenuTile(
                  icon: Icons.tune_rounded,
                  title: 'Account Settings',
                  subtitle: 'Dark mode, language, security & privacy',
                  badgeText: profileService.themeMode.title,
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const AccountSettingsScreen()),
                  ),
                ),

                ProfileMenuTile(
                  icon: Icons.logout_rounded,
                  title: 'Log Out',
                  subtitle: 'Sign out of your account on this device',
                  isDestructive: true,
                  onTap: () => Navigator.push(
                    context,
                    AppRoutes.feature(const LogoutConfirmationScreen()),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
