part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 82 — ACTIVE ORDERS
// ═══════════════════════════════════════════════════════════════════════════════

class ActiveOrdersScreen extends StatelessWidget {
  const ActiveOrdersScreen({super.key});

  void _openTracking(BuildContext context, TrackedOrder order) {
    OrdersService.instance.selectOrder(order.id);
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

  void _openDetails(BuildContext context, TrackedOrder order) {
    OrdersService.instance.selectOrder(order.id);
    Navigator.push(context, AppRoutes.feature(OrderDetailsScreen(order: order)));
  }

  @override
  Widget build(BuildContext context) {
    final service = OrdersService.instance;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Active Orders',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: service,
        builder: (ctx, _) {
          final activeOrders = service.activeOrders;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [

              if (activeOrders.isEmpty)
                _EmptyOrdersView(
                  filterIndex: 1,
                  onBrowse: () => _selectMainTabFromInnerFlow(context, 0),
                )
              else ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${activeOrders.length} order${activeOrders.length > 1 ? 's' : ''} in progress',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                          color: AppColors.secondaryText,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.push(
                          context,
                          AppRoutes.feature(const OrderHistoryScreen()),
                        ),
                        child: const Text(
                          'View Order History',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.ember),
                        ),
                      ),
                    ],
                  ),
                ),
                ...activeOrders.map(
                  (order) => _OrderCard(
                    order: order,
                    onTap: () => _openDetails(context, order),
                    onTrack: () => _openTracking(context, order),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 83 — ORDER HISTORY
// ═══════════════════════════════════════════════════════════════════════════════

class OrderHistoryScreen extends StatefulWidget {
  const OrderHistoryScreen({super.key});

  @override
  State<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends State<OrderHistoryScreen> {
  final _service = OrdersService.instance;
  int _historyFilter = 0; // 0: All past, 1: Completed, 2: Cancelled

  List<TrackedOrder> _getHistoryOrders() {
    switch (_historyFilter) {
      case 1:
        return _service.completedOrders;
      case 2:
        return _service.cancelledOrders;
      case 0:
      default:
        return _service.allOrders.where((o) => !o.status.isActive).toList();
    }
  }

  void _openDetails(TrackedOrder order) {
    _service.selectOrder(order.id);
    Navigator.push(context, AppRoutes.feature(OrderDetailsScreen(order: order)));
  }

  void _openReorder(TrackedOrder order) {
    Navigator.push(context, AppRoutes.feature(ReorderScreen(order: order)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Order History',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListenableBuilder(
        listenable: _service,
        builder: (ctx, _) {
          final historyOrders = _getHistoryOrders();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
            children: [

              // Filter Chips
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(bottom: 16),
                child: Row(
                  children: [
                    _filterChip(0, 'All Past (${_service.completedOrders.length + _service.cancelledOrders.length})'),
                    const SizedBox(width: 8),
                    _filterChip(1, 'Completed (${_service.completedOrders.length})'),
                    const SizedBox(width: 8),
                    _filterChip(2, 'Cancelled (${_service.cancelledOrders.length})'),
                  ],
                ),
              ),

              if (historyOrders.isEmpty)
                _EmptyOrdersView(
                  filterIndex: _historyFilter == 1 ? 2 : 3,
                  onBrowse: () => _selectMainTabFromInnerFlow(context, 0),
                )
              else
                ...historyOrders.map(
                  (order) => _OrderCard(
                    order: order,
                    onTap: () => _openDetails(order),
                    onReorder: () => _openReorder(order),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _filterChip(int index, String label) {
    final isSelected = _historyFilter == index;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => setState(() => _historyFilter = index),
      selectedColor: AppColors.ember,
      backgroundColor: AppColors.cardSurface,
      labelStyle: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w800,
        color: isSelected ? AppColors.primaryTextColor : AppColors.secondaryText,
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    );
  }
}
