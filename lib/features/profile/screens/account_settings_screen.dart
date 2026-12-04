part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 113 — ACCOUNT SETTINGS
// ═══════════════════════════════════════════════════════════════════════════════

class AccountSettingsScreen extends StatelessWidget {
  const AccountSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProfileService.instance,
      builder: (context, _) {
        final profile = ProfileService.instance;
        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.ember,
            foregroundColor: AppColors.pureWhite,
            title: Text(
              profile.tr('account_settings'),
              style: const TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 20,
                color: AppColors.pureWhite,
              ),
            ),
            centerTitle: true,
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              // ── Theme ──────────────────────────────────────────────────────
              ProfileSectionTitle(title: 'Appearance'),
              _ThemeSelector(),

              // ── Account ────────────────────────────────────────────────────
              ProfileSectionTitle(title: 'Account'),
              ProfileMenuTile(
                icon: Icons.lock_rounded,
                title: 'Change Password',
                subtitle: 'Update your security password',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ChangePasswordScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.phone_android_rounded,
                title: 'Change Phone Number',
                subtitle: profile.profile.phone,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const ChangePhoneScreen()),
                ),
              ),

              // ── Preferences ────────────────────────────────────────────────
              ProfileSectionTitle(title: 'Preferences'),
              ProfileMenuTile(
                icon: Icons.language_rounded,
                title: 'Language',
                subtitle: profile.language == LanguagePreference.amharic
                    ? 'Amharic / አማርኛ'
                    : 'English',
                badgeText: profile.language.code,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LanguageSettingsScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.notifications_rounded,
                title: 'Notifications',
                subtitle: 'Manage your notification preferences',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const NotificationSettingsScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.shield_rounded,
                title: 'Privacy Settings',
                subtitle: 'Control your data and visibility',
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const PrivacySettingsScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.description_outlined,
                title: 'Terms & Conditions',
                subtitle: 'Read the terms for using YO Deliver',
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(const TermsScreen()),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.verified_user_outlined,
                title: 'Privacy Policy',
                subtitle: 'Learn how privacy information is presented',
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(const PrivacyPolicyScreen()),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.support_agent_rounded,
                title: 'Help & Support',
                subtitle: 'Browse help topics and contact support',
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(const HelpCenterScreen()),
                ),
              ),

              // ── Danger ────────────────────────────────────────────────────
              ProfileSectionTitle(title: 'Session'),
              ProfileMenuTile(
                icon: Icons.logout_rounded,
                title: 'Log Out',
                subtitle: 'Sign out of your YO Deliver account',
                isDestructive: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const LogoutConfirmationScreen(),
                  ),
                ),
              ),
              ProfileMenuTile(
                icon: Icons.delete_forever_rounded,
                title: 'Delete Account',
                subtitle: 'Permanently remove your account',
                isDestructive: true,
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DeleteAccountScreen(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
    );
  }
}

class _ThemeSelector extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final profile = ProfileService.instance;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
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
          Text(
            'App Theme',
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 15,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 14),
          ...ThemeModePreference.values.map((mode) {
            final isSelected = profile.themeMode == mode;
            return GestureDetector(
              onTap: () => ProfileService.instance.setThemeMode(mode),
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: isSelected
                      ? AppColors.ember.withValues(alpha: 0.12)
                      : AppColors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isSelected ? AppColors.ember : AppColors.border,
                    width: isSelected ? 2 : 1,
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      mode.icon,
                      color: isSelected
                          ? AppColors.ember
                          : AppColors.secondaryText,
                      size: 22,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            mode.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: isSelected
                                  ? AppColors.ember
                                  : AppColors.primaryText,
                            ),
                          ),
                          Text(
                            mode.description,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.secondaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    if (isSelected)
                      const Icon(
                        Icons.check_circle_rounded,
                        color: AppColors.ember,
                        size: 22,
                      ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
