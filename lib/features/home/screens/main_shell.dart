part of '../../../app/app.dart';

_MainShellState? _activeMainShellState;

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.isGuest, this.initialIndex = 0});
  final bool isGuest;
  final int initialIndex;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
    _activeMainShellState = this;
  }

  @override
  void dispose() {
    if (identical(_activeMainShellState, this)) {
      _activeMainShellState = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      RestaurantDiscoveryScreen(isGuest: widget.isGuest),
      OffersHomeScreen(isGuest: widget.isGuest),
      OrdersHomeScreen(isGuest: widget.isGuest),
      const CartScreen(isTab: true),
      widget.isGuest
          ? const _GuestTabPrompt(
              title: 'Your profile',
              message: 'Sign in to access your profile and saved details.',
              icon: Icons.person_outline_rounded,
            )
          : const ProfileHomeScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: _MainNavigationBar(
          key: const Key('main-navigation-bar'),
          selectedIndex: _selectedIndex,
          onSelect: _selectTab,
        ),
      ),
    );
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }
}

void _selectMainTabFromInnerFlow(BuildContext context, int index) {
  final shell = _activeMainShellState;
  if (shell == null) {
    Navigator.of(context).pushAndRemoveUntil(
      AppRoutes.onboarding(MainShell(isGuest: true, initialIndex: index)),
      (_) => false,
    );
    return;
  }
  shell._selectTab(index);
  Navigator.of(context).popUntil((route) => route.isFirst);
}

Widget _innerFlowNavigationBar(BuildContext context) => SafeArea(
  top: false,
  child: _MainNavigationBar(
    key: const Key('inner-navigation-bar'),
    selectedIndex: _activeMainShellState?._selectedIndex ?? 0,
    onSelect: (index) => _selectMainTabFromInnerFlow(context, index),
  ),
);

int get _selectedMainTabIndex => _activeMainShellState?._selectedIndex ?? 0;

class _MainNavigationBar extends StatelessWidget {
  const _MainNavigationBar({
    super.key,
    required this.selectedIndex,
    required this.onSelect,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(12, 0, 12, 8),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.border),
        boxShadow: const [
          BoxShadow(
            color: Color(0x18000000),
            blurRadius: 16,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SizedBox(
        height: 66,
        child: AnimatedBuilder(
          animation: CartService.instance,
          builder: (context, _) => Row(
            children: [
              _NavigationTab(
                label: 'Home',
                icon: Icons.home_outlined,
                selected: selectedIndex == 0,
                onTap: () => onSelect(0),
              ),
              _NavigationTab(
                label: 'Offers',
                icon: Icons.local_offer_outlined,
                selected: selectedIndex == 1,
                onTap: () => onSelect(1),
              ),
              _NavigationTab(
                label: 'Orders',
                icon: Icons.restaurant_menu_rounded,
                selected: selectedIndex == 2,
                isOrders: true,
                onTap: () => onSelect(2),
              ),
              _NavigationTab(
                label: 'Cart',
                icon: Icons.shopping_cart_outlined,
                selected: selectedIndex == 3,
                badgeCount: CartService.instance.itemCount,
                onTap: () => onSelect(3),
              ),
              _NavigationTab(
                label: 'Profile',
                icon: Icons.person_outline_rounded,
                selected: selectedIndex == 4,
                onTap: () => onSelect(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavigationTab extends StatelessWidget {
  const _NavigationTab({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
    this.isOrders = false,
    this.badgeCount = 0,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;
  final bool isOrders;
  final int badgeCount;

  @override
  Widget build(BuildContext context) {
    final color = selected ? AppColors.ember : AppColors.secondaryText;
    return Expanded(
      child: Semantics(
        button: true,
        selected: selected,
        label: label,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: SizedBox.expand(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: selected ? 1.08 : 1,
                  duration: const Duration(milliseconds: 180),
                  child: SizedBox(
                    height: 27,
                    width: 34,
                    child: Stack(
                      alignment: Alignment.center,
                      clipBehavior: Clip.none,
                      children: [
                        if (isOrders)
                          Container(
                            width: 27,
                            height: 27,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: selected
                                  ? AppColors.primary.withValues(alpha: 0.14)
                                  : Colors.transparent,
                              border: Border.all(color: color, width: 1.5),
                            ),
                            child: Icon(icon, color: color, size: 17),
                          )
                        else
                          Icon(icon, color: color, size: 23),
                        if (badgeCount > 0)
                          Positioned(
                            top: -4,
                            right: -1,
                            child: Container(
                              key: const Key('cart-tab-badge'),
                              constraints: const BoxConstraints(
                                minWidth: 16,
                                minHeight: 16,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                badgeCount > 99 ? '99+' : '$badgeCount',
                                style: const TextStyle(
                                  color: AppColors.primaryTextColor,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 180),
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                  ),
                  child: Text(label),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GuestTabPrompt extends StatelessWidget {
  const _GuestTabPrompt({
    required this.title,
    required this.message,
    required this.icon,
  });

  final String title;
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                title,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
            ),
            const Spacer(),
            Icon(icon, size: 64, color: AppColors.ember),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.secondaryText, fontSize: 16),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: 220,
              child: PrimaryButton(
                label: 'Sign In',
                onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  AppRoutes.onboarding(const SignInScreen()),
                  (_) => false,
                ),
              ),
            ),
            const Spacer(),
          ],
        ),
      ),
    );
  }
}
