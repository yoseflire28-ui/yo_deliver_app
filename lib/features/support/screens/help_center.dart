part of '../../../app/app.dart';

class HelpCenterScreen extends StatelessWidget {
  const HelpCenterScreen({super.key});

  void _openOrders(BuildContext context, {bool deliveryOnly = false}) {
    final orders = OrdersService.instance.allOrders;
    final eligibleOrders = deliveryOnly
        ? orders.where((order) => order.orderType == OrderTypeOption.delivery)
        : orders;
    if (eligibleOrders.isNotEmpty) {
      final order = eligibleOrders.first;
      final Widget destination = switch (order.orderType) {
        OrderTypeOption.delivery => OrderTrackingScreen(order: order),
        OrderTypeOption.pickup => PickupTrackingScreen(order: order),
        OrderTypeOption.dineIn => DineInTrackingScreen(order: order),
      };
      Navigator.push(context, AppRoutes.feature(destination));
      return;
    }
    Navigator.push(
      context,
      AppRoutes.feature(const OrdersHomeScreen()),
    );
  }

  void _openCategory(BuildContext context, SupportCategory category) {
    Navigator.push(
      context,
      AppRoutes.feature(FaqScreen(initialCategory: category)),
    );
  }

  @override
  Widget build(BuildContext context) => SupportPage(
    title: 'Help Center',
    child: ListView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                AppColors.buttonGradientStart,
                AppColors.buttonGradientEnd,
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.support_agent_rounded,
                color: AppColors.primaryTextColor,
                size: 30,
              ),
              const SizedBox(height: 12),
              const Text(
                'How can we help?',
                style: TextStyle(
                  color: AppColors.primaryTextColor,
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 4),
              const Text(
                'Find answers or get in touch with our support team.',
                style: TextStyle(
                  color: AppColors.primaryTextColor,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.cardSurface,
                    foregroundColor: AppColors.primaryTextColor,
                  ),
                  onPressed: () => Navigator.push(
                    context,
                    AppRoutes.feature(const FaqScreen()),
                  ),
                  icon: const Icon(Icons.search_rounded),
                  label: const Text('Search help articles'),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const SupportSectionTitle('Browse by topic'),
        ...[
          (
            SupportCategory.orders,
            Icons.receipt_long_rounded,
            'Orders',
            'Order status, changes and cancellations',
          ),
          (
            SupportCategory.delivery,
            Icons.delivery_dining_rounded,
            'Delivery',
            'Tracking, arrival and delivery issues',
          ),
          (
            SupportCategory.payments,
            Icons.account_balance_wallet_outlined,
            'Payments',
            'Payment methods and transaction questions',
          ),
          (
            SupportCategory.account,
            Icons.person_outline_rounded,
            'Account',
            'Profile, security and settings',
          ),
        ].map(
          (topic) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: SupportCard(
              onTap: () => _openCategory(context, topic.$1),
              child: Row(
                children: [
                  _SupportIcon(topic.$2),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic.$3,
                          style: const TextStyle(
                            color: AppColors.primaryTextColor,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          topic.$4,
                          style: const TextStyle(
                            color: AppColors.secondaryTextColor,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.mutedText,
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const SupportSectionTitle('Order help'),
        SupportCard(
          onTap: () => _openOrders(context),
          child: const _SupportLinkRow(
            icon: Icons.receipt_long_rounded,
            title: 'Order-related help',
            subtitle: 'Open your orders and view their details',
          ),
        ),
        const SizedBox(height: 10),
        SupportCard(
          onTap: () => _openOrders(context, deliveryOnly: true),
          child: const _SupportLinkRow(
            icon: Icons.location_on_outlined,
            title: 'Delivery tracking',
            subtitle: 'Go to tracking for an active delivery',
          ),
        ),
        const SizedBox(height: 24),
        const SupportSectionTitle('Need more help?'),
        Row(
          children: [
            Expanded(
              child: _SupportAction(
                icon: Icons.chat_bubble_outline_rounded,
                title: 'Contact Support',
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(const ContactSupportScreen()),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _SupportAction(
                icon: Icons.report_problem_outlined,
                title: 'Create Complaint',
                onTap: () => Navigator.push(
                  context,
                  AppRoutes.feature(const CreateComplaintScreen()),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SupportCard(
          onTap: () => Navigator.push(
            context,
            AppRoutes.feature(const MyComplaintsScreen()),
          ),
          child: const _SupportLinkRow(
            icon: Icons.forum_outlined,
            title: 'My Complaints',
            subtitle: 'Review your requests and support replies',
          ),
        ),
        const SizedBox(height: 24),
        const SupportSectionTitle('Information'),
        _InformationLink(
          icon: Icons.description_outlined,
          title: 'Terms & Conditions',
          page: const TermsScreen(),
        ),
        _InformationLink(
          icon: Icons.verified_user_outlined,
          title: 'Privacy Policy',
          page: const PrivacyPolicyScreen(),
        ),
        _InformationLink(
          icon: Icons.info_outline_rounded,
          title: 'About YO Deliver',
          page: const AboutScreen(),
        ),
      ],
    ),
  );
}

class _SupportIcon extends StatelessWidget {
  const _SupportIcon(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: 44,
    height: 44,
    decoration: BoxDecoration(
      color: AppColors.primary.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(14),
    ),
    child: Icon(icon, color: AppColors.primary),
  );
}

class _SupportLinkRow extends StatelessWidget {
  const _SupportLinkRow({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      _SupportIcon(icon),
      const SizedBox(width: 14),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                color: AppColors.primaryTextColor,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              style: const TextStyle(
                color: AppColors.secondaryTextColor,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
      const Icon(Icons.chevron_right_rounded, color: AppColors.mutedText),
    ],
  );
}

class _SupportAction extends StatelessWidget {
  const _SupportAction({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SupportCard(
    onTap: onTap,
    padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 12),
    child: Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 25),
        const SizedBox(height: 8),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.primaryTextColor,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    ),
  );
}

class _InformationLink extends StatelessWidget {
  const _InformationLink({
    required this.icon,
    required this.title,
    required this.page,
  });

  final IconData icon;
  final String title;
  final Widget page;

  @override
  Widget build(BuildContext context) => ListTile(
    contentPadding: const EdgeInsets.symmetric(horizontal: 4),
    leading: Icon(icon, color: AppColors.secondaryTextColor),
    title: Text(title, style: const TextStyle(color: AppColors.primaryTextColor)),
    trailing: const Icon(
      Icons.chevron_right_rounded,
      color: AppColors.mutedText,
    ),
    onTap: () => Navigator.push(context, AppRoutes.feature(page)),
  );
}
