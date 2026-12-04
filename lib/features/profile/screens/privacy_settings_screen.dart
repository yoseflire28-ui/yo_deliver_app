part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 119 — PRIVACY SETTINGS
// ═══════════════════════════════════════════════════════════════════════════════

class PrivacySettingsScreen extends StatelessWidget {
  const PrivacySettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProfileService.instance,
      builder: (context, _) {
        final profile = ProfileService.instance;
        final privacy = profile.privacy;
        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.ember,
            foregroundColor: AppColors.pureWhite,
            title: Text(
              profile.tr('privacy'),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.pureWhite),
            ),
            centerTitle: true,
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const SizedBox(height: 14),
              ProfileSectionTitle(title: 'Location & Data'),
              SettingSwitchTile(
                icon: Icons.location_on_rounded,
                title: 'Share Location',
                subtitle: 'Allow YO Deliver to access your GPS for delivery tracking',
                value: privacy.shareLocation,
                onChanged: (v) => ProfileService.instance.updatePrivacy(shareLocation: v),
              ),
              SettingSwitchTile(
                icon: Icons.bar_chart_rounded,
                title: 'Usage Analytics',
                subtitle: 'Help us improve by sharing anonymous usage data',
                value: privacy.analyticsEnabled,
                onChanged: (v) => ProfileService.instance.updatePrivacy(analyticsEnabled: v),
              ),
              SettingSwitchTile(
                icon: Icons.email_rounded,
                title: 'Marketing Emails',
                subtitle: 'Receive promotional emails and newsletters',
                value: privacy.marketingEmails,
                onChanged: (v) => ProfileService.instance.updatePrivacy(marketingEmails: v),
              ),
              ProfileSectionTitle(title: 'Profile Visibility'),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Who can see my profile',
                      style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: AppColors.primaryText),
                    ),
                    const SizedBox(height: 14),
                    ...['Public', 'Registered Users Only', 'Private'].map((option) {
                      final selected = privacy.profileVisibility == option;
                      return GestureDetector(
                        onTap: () => ProfileService.instance.updatePrivacy(profileVisibility: option),
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          decoration: BoxDecoration(
                            color: selected ? AppColors.ember.withValues(alpha: 0.08) : AppColors.surface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: selected ? AppColors.ember : AppColors.border,
                              width: selected ? 2 : 1,
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                option == 'Public'
                                    ? Icons.public_rounded
                                    : option == 'Registered Users Only'
                                        ? Icons.people_rounded
                                        : Icons.lock_rounded,
                                color: selected ? AppColors.ember : AppColors.secondaryText,
                                size: 20,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  option,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: selected ? AppColors.ember : AppColors.primaryText,
                                  ),
                                ),
                              ),
                              if (selected)
                                const Icon(Icons.check_circle_rounded, color: AppColors.ember, size: 20),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.ember.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.ember.withValues(alpha: 0.2)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.privacy_tip_rounded, color: AppColors.ember, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your data is processed according to our Privacy Policy. We never sell personal data to third parties.',
                        style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
