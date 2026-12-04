part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ═══════════════════════════════════════════════════════════════════════════════

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  Future<void> _update(
    BuildContext context, {
    bool? enabled,
    bool? orderUpdates,
    bool? deliveryNotifications,
    bool? promotionsAndOffers,
    bool? restaurantUpdates,
    bool? paymentNotifications,
    bool? accountSecurityAlerts,
    bool? generalAnnouncements,
    bool? pushNotifications,
    bool? sound,
    bool? vibration,
  }) async {
    try {
      await ProfileService.instance.updateNotifications(
        enabled: enabled,
        orderUpdates: orderUpdates,
        deliveryNotifications: deliveryNotifications,
        promotionsAndOffers: promotionsAndOffers,
        restaurantUpdates: restaurantUpdates,
        paymentNotifications: paymentNotifications,
        accountSecurityAlerts: accountSecurityAlerts,
        generalAnnouncements: generalAnnouncements,
        pushNotifications: pushNotifications,
        sound: sound,
        vibration: vibration,
      );
    } on Exception catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save notification settings: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: ProfileService.instance,
      builder: (context, _) {
        final profile = ProfileService.instance;
        final notifs = profile.notifications;
        return Scaffold(
          backgroundColor: AppColors.surface,
          appBar: AppBar(
            backgroundColor: AppColors.ember,
            foregroundColor: AppColors.pureWhite,
            title: Text(
              profile.tr('notifications'),
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 20, color: AppColors.pureWhite),
            ),
            centerTitle: true,
            elevation: 0,
          ),
          body: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.notifications_rounded, color: AppColors.pureWhite, size: 40),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Stay In The Loop',
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, color: AppColors.pureWhite),
                          ),
                          const Text(
                            'Manage what updates matter most to you.',
                            style: TextStyle(fontSize: 13, color: AppColors.pureWhite),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              ProfileSectionTitle(title: 'Notifications'),
              SettingSwitchTile(
                icon: Icons.notifications_active_rounded,
                title: 'Enable Notifications',
                subtitle: 'Turn all in-app notifications on or off',
                value: notifs.enabled,
                onChanged: (v) => _update(context, enabled: v),
              ),
              ProfileSectionTitle(title: 'Order & Delivery'),
              SettingSwitchTile(
                icon: Icons.receipt_long_rounded,
                title: 'Order Updates',
                subtitle: 'Confirmation, preparation, and status changes',
                value: notifs.orderUpdates,
                onChanged: (v) => _update(context, orderUpdates: v),
              ),
              SettingSwitchTile(
                icon: Icons.delivery_dining_rounded,
                title: 'Delivery Notifications',
                subtitle: 'Rider assigned, on the way, arrived',
                value: notifs.deliveryNotifications,
                onChanged: (v) => _update(context, deliveryNotifications: v),
              ),
              SettingSwitchTile(
                icon: Icons.account_balance_wallet_rounded,
                title: 'Payment Notifications',
                subtitle: 'Payment confirmations and transaction updates',
                value: notifs.paymentNotifications,
                onChanged: (v) => _update(context, paymentNotifications: v),
              ),
              ProfileSectionTitle(title: 'Promotions & Offers'),
              SettingSwitchTile(
                icon: Icons.local_offer_rounded,
                title: 'Promotions & Offers',
                subtitle: 'Exclusive deals, discounts, and limited offers',
                value: notifs.promotionsAndOffers,
                onChanged: (v) => _update(context, promotionsAndOffers: v),
              ),
              ProfileSectionTitle(title: 'Restaurants'),
              SettingSwitchTile(
                icon: Icons.store_rounded,
                title: 'Restaurant Updates',
                subtitle: 'New items, openings, and announcements',
                value: notifs.restaurantUpdates,
                onChanged: (v) => _update(context, restaurantUpdates: v),
              ),
              ProfileSectionTitle(title: 'Account'),
              SettingSwitchTile(
                icon: Icons.security_rounded,
                title: 'Account & Security Alerts',
                subtitle: 'Verification and account setting updates',
                value: notifs.accountSecurityAlerts,
                onChanged: (v) => _update(context, accountSecurityAlerts: v),
              ),
              SettingSwitchTile(
                icon: Icons.campaign_rounded,
                title: 'General Announcements',
                subtitle: 'Important app updates and service notices',
                value: notifs.generalAnnouncements,
                onChanged: (v) => _update(context, generalAnnouncements: v),
              ),
              SettingSwitchTile(
                icon: Icons.notification_important_rounded,
                title: 'Push Notifications',
                subtitle: 'Allow system notifications outside the app',
                value: notifs.pushNotifications,
                onChanged: (v) => _update(context, pushNotifications: v),
              ),
              ProfileSectionTitle(title: 'Alert Preferences'),
              SettingSwitchTile(
                icon: Icons.volume_up_rounded,
                title: 'Sound',
                subtitle: 'Play a sound for in-app notifications',
                value: notifs.sound,
                onChanged: (v) => _update(context, sound: v),
              ),
              SettingSwitchTile(
                icon: Icons.vibration_rounded,
                title: 'Vibration',
                subtitle: 'Use haptic feedback for in-app notifications',
                value: notifs.vibration,
                onChanged: (v) => _update(context, vibration: v),
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.ember.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.ember.withValues(alpha: 0.2)),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline_rounded, color: AppColors.ember, size: 20),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'You can also control system notifications in your device Settings > Notifications > YO Deliver.',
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
