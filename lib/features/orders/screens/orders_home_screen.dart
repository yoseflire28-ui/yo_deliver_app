part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 81 — ORDERS HOME
// ═══════════════════════════════════════════════════════════════════════════════

class OrdersHomeScreen extends StatefulWidget {
  const OrdersHomeScreen({super.key, this.isGuest = false});
  final bool isGuest;

  @override
  State<OrdersHomeScreen> createState() => _OrdersHomeScreenState();
}

class _OrdersHomeScreenState extends State<OrdersHomeScreen> {
  final _service = OrdersService.instance;
  int _selectedFilter = 0; // 0: All, 1: Active, 2: Completed, 3: Cancelled
  final _searchController = TextEditingController();
  bool _isSearching = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openTracking(TrackedOrder order) {
    _service.selectOrder(order.id);
    Widget screen;
    switch (order.orderType) {
      case OrderTypeOption.delivery:
        screen = OrderTrackingScreen(order: order);
        break;
      case OrderTypeOption.pickup:
        screen = PickupTrackingScreen(order: order);
        break;
      case OrderTypeOption.dineIn:
        screen = DineInTrackingScreen(order: order);
        break;
    }
    Navigator.push(context, AppRoutes.feature(screen));
  }

  void _openDetails(TrackedOrder order) {
    _service.selectOrder(order.id);
    Navigator.push(context, AppRoutes.feature(OrderDetailsScreen(order: order)));
  }

  void _openReorder(TrackedOrder order) {
    Navigator.push(context, AppRoutes.feature(ReorderScreen(order: order)));
  }

  List<TrackedOrder> _getFilteredOrders() {
    List<TrackedOrder> list;
    switch (_selectedFilter) {
      case 1:
        list = _service.activeOrders;
        break;
      case 2:
        list = _service.completedOrders;
        break;
      case 3:
        list = _service.cancelledOrders;
        break;
      case 0:
      default:
        list = _service.allOrders;
        break;
    }

    final query = _searchController.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((o) =>
          o.orderNumber.toLowerCase().contains(query) ||
          o.restaurant.name.toLowerCase().contains(query) ||
          o.items.any((i) => i.food.name.toLowerCase().contains(query))
      ).toList();
    }
    return list;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        title: _isSearching
            ? TextField(
                controller: _searchController,
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Search order number, restaurant...',
                  hintStyle: TextStyle(fontSize: 13, color: AppColors.secondaryText),
                  border: InputBorder.none,
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.close_rounded, size: 20),
                    onPressed: () {
                      setState(() {
                        _searchController.clear();
                        _isSearching = false;
                      });
                    },
                  ),
                ),
                onChanged: (_) => setState(() {}),
                onSubmitted: (val) {
                  if (val.trim().isNotEmpty && _getFilteredOrders().isEmpty) {
                    Navigator.push(
                      context,
                      AppRoutes.feature(OrderNotFoundScreen(query: val.trim())),
                    );
                  }
                },
              )
            : Text(
                'My Orders',
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 20,
                  color: AppColors.primaryText,
                ),
              ),
        actions: [
          if (!_isSearching)
            IconButton(
              icon: Icon(Icons.search_rounded, color: AppColors.primaryText),
              onPressed: () => setState(() => _isSearching = true),
            ),
        ],
      ),
      body: ListenableBuilder(
        listenable: _service,
        builder: (ctx, _) {
          final activeOrders = _service.activeOrders;
          final displayedOrders = _getFilteredOrders();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 100),
            children: [

              // Guest sign-in banner if guest
              if (widget.isGuest)
                Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.ember.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: AppColors.ember.withValues(alpha: 0.25)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline_rounded, color: AppColors.ember, size: 22),
                      const SizedBox(width: 10),
                      Expanded(
                        child:                         Text(
                          'Sign in to keep your order history synced across devices.',
                          style: TextStyle(fontSize: 12, color: AppColors.primaryText, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ),

              // Active Order Live Tracking Hero Banner
              if (activeOrders.isNotEmpty && !_isSearching) ...[
                _ActiveOrderHeroBanner(
                  order: activeOrders.first,
                  onTrack: () => _openTracking(activeOrders.first),
                ),
                const SizedBox(height: 18),
              ],

              // Filter segmented tabs
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.cardSurface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border, width: 1.5),
                ),
                child: Row(
                  children: [
                    _filterTab(0, 'All (${_service.allOrders.length})'),
                    _filterTab(1, 'Active (${activeOrders.length})'),
                    _filterTab(2, 'Completed (${_service.completedOrders.length})'),
                    _filterTab(3, 'Cancelled (${_service.cancelledOrders.length})'),
                  ],
                ),
              ),

              // Quick action row
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        _selectedFilter == 0
                            ? 'Recent Orders'
                            : _selectedFilter == 1
                                ? 'Active Orders'
                                : _selectedFilter == 2
                                    ? 'Completed History'
                                    : 'Cancelled Orders',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryText,
                        ),
                      ),
                    ),
                    if (_selectedFilter == 0)
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          AppRoutes.feature(const ActiveOrdersScreen()),
                        ),
                        child: Text(
                          'View Active (${activeOrders.length})',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ember,
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // Orders List
              if (displayedOrders.isEmpty)
                _EmptyOrdersView(
                  filterIndex: _selectedFilter,
                  onBrowse: () => _selectMainTabFromInnerFlow(context, 0),
                )
              else
                ...displayedOrders.map((order) => _OrderCard(
                      order: order,
                      onTap: () => _openDetails(order),
                      onTrack: order.status.isActive ? () => _openTracking(order) : null,
                      onReorder: !order.status.isActive ? () => _openReorder(order) : null,
                    )),
            ],
          );
        },
      ),
    );
  }

  Widget _filterTab(int index, String label) {
    final isSelected = _selectedFilter == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _selectedFilter = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.ember : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w800,
                color: isSelected ? AppColors.primaryTextColor : AppColors.secondaryText,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ActiveOrderHeroBanner extends StatelessWidget {
  const _ActiveOrderHeroBanner({required this.order, required this.onTrack});
  final TrackedOrder order;
  final VoidCallback onTrack;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.ember.withValues(alpha: 0.35),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.cardSurface.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.cardSurface,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'LIVE ORDER',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          color: AppColors.primaryTextColor,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  '${order.estimatedArrivalMinutes} mins left',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: AppColors.primaryTextColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              order.restaurant.name,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w900,
                color: AppColors.primaryTextColor,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${order.orderType.title} • ${order.status.title}',
              style: TextStyle(
                fontSize: 13,
                color: AppColors.primaryTextColor.withValues(alpha: 0.9),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    order.items.map((i) => '${i.quantity}× ${i.food.name}').join(', '),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.primaryTextColor.withValues(alpha: 0.85),
                    ),
                  ),
                ),
                ElevatedButton(
                  onPressed: onTrack,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.cardSurface,
                    foregroundColor: AppColors.deepOrange,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900),
                  ),
                  child: const Text('Track Live'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyOrdersView extends StatelessWidget {
  const _EmptyOrdersView({required this.filterIndex, required this.onBrowse});
  final int filterIndex;
  final VoidCallback onBrowse;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.cardSurface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Container(
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: AppColors.ember.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 36,
              color: AppColors.ember,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            filterIndex == 1
                ? 'No Active Orders'
                : filterIndex == 2
                    ? 'No Completed Orders'
                    : filterIndex == 3
                        ? 'No Cancelled Orders'
                        : 'No Orders Yet',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w900,
              color: AppColors.primaryText,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Hungry? Discover delicious dishes and place your first order now!',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: AppColors.secondaryText, height: 1.4),
          ),
          const SizedBox(height: 20),
          PrimaryButton(
            label: 'Browse Restaurants',
            onPressed: onBrowse,
          ),
        ],
      ),
    );
  }
}
