part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ORDERS SERVICE — Reactive State
// ═══════════════════════════════════════════════════════════════════════════════

class OrdersService extends ChangeNotifier {
  OrdersService();
  static final OrdersService instance = OrdersService();

  final List<TrackedOrder> _orders = [];
  String? _selectedOrderId;

  List<TrackedOrder> get allOrders => List.unmodifiable(_orders);

  List<TrackedOrder> get activeOrders =>
      _orders.where((o) => o.status.isActive).toList();

  List<TrackedOrder> get completedOrders =>
      _orders.where((o) => o.status.isCompleted).toList();

  List<TrackedOrder> get cancelledOrders =>
      _orders.where((o) => o.status.isCancelled).toList();

  TrackedOrder? get currentOrder {
    if (_selectedOrderId != null) {
      for (final order in _orders) {
        if (order.id == _selectedOrderId) return order;
      }
      return null;
    }
    return activeOrders.isNotEmpty
        ? activeOrders.first
        : (_orders.isNotEmpty ? _orders.first : null);
  }

  void selectOrder(String orderId) {
    _selectedOrderId = orderId;
    notifyListeners();
  }

  TrackedOrder? findOrderById(String idOrNumber) {
    try {
      return _orders.firstWhere(
        (o) =>
            o.id.toLowerCase() == idOrNumber.toLowerCase() ||
            o.orderNumber.toLowerCase() == idOrNumber.toLowerCase(),
      );
    } catch (_) {
      return null;
    }
  }

  TrackedOrder addOrderFromCheckout(MockOrder mockOrder) {
    final order = TrackedOrder(
      id: 'order_${DateTime.now().microsecondsSinceEpoch}',
      orderNumber: mockOrder.orderNumber,
      restaurant: mockOrder.restaurant,
      orderType: mockOrder.orderType,
      items: List.from(mockOrder.items),
      status: OrderStatus.placed,
      placedAt: mockOrder.placedAt,
      subtotal: mockOrder.subtotal,
      deliveryFee: mockOrder.deliveryFee,
      serviceFee: mockOrder.serviceFee,
      discount: mockOrder.discount,
      total: mockOrder.total,
      paymentMethod: mockOrder.paymentMethod,
      deliveryAddress: mockOrder.address,
      tableNumber: mockOrder.tableNumber,
      pickupTime: mockOrder.pickupTime,
      deliveryPin: (1000 + (DateTime.now().millisecond % 9000)).toString(),
      estimatedArrivalMinutes: mockOrder.estimatedMinutes,
    );
    _orders.insert(0, order);
    _selectedOrderId = order.id;
    notifyListeners();
    return order;
  }

  void cancelOrder(String orderId, String reason) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      _orders[idx].status = OrderStatus.cancelled;
      _orders[idx].cancellationReason = reason;
      notifyListeners();
    }
  }

  void completeOrder(String orderId) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      final ord = _orders[idx];
      ord.status = ord.orderType == OrderTypeOption.dineIn
          ? OrderStatus.served
          : OrderStatus.delivered;
      ord.estimatedArrivalMinutes = 0;
      notifyListeners();
    }
  }

  void rateOrder(
    String orderId, {
    required int food,
    required int delivery,
    int tip = 0,
  }) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx != -1) {
      _orders[idx].foodRating = food;
      _orders[idx].deliveryRating = delivery;
      _orders[idx].tippedAmount = tip;
      notifyListeners();
    }
  }

  void sendChatMessage(String orderId, String text) {
    final idx = _orders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    final msg = OrderChatMessage(
      id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
      sender: 'You',
      text: text,
      timestamp: DateTime.now(),
      isCustomer: true,
    );
    final currentMsgs = List<OrderChatMessage>.from(_orders[idx].messages);
    currentMsgs.add(msg);
    _orders[idx].messages = currentMsgs;
    notifyListeners();

    // Auto-reply from rider after 1 second
    Future.delayed(const Duration(milliseconds: 1200), () {
      final reply = OrderChatMessage(
        id: 'msg_reply_${DateTime.now().millisecondsSinceEpoch}',
        sender: '${_orders[idx].rider.name} (Rider)',
        text: 'Received! Thank you for letting me know. See you shortly!',
        timestamp: DateTime.now(),
        isCustomer: false,
      );
      final updatedMsgs = List<OrderChatMessage>.from(_orders[idx].messages);
      updatedMsgs.add(reply);
      _orders[idx].messages = updatedMsgs;
      notifyListeners();
    });
  }

  /// Adds all items from order to CartService
  bool reorderToCart(TrackedOrder order) {
    final cart = CartService.instance;
    // Clear and add first item to handle any restaurant restriction cleanly
    if (order.items.isEmpty ||
        !order.restaurant.open ||
        order.items.any((item) => !item.food.available)) {
      return false;
    }
    cart.clearCart();
    for (final item in order.items) {
      cart.addItem(item);
    }
    cart.setOrderType(order.orderType);
    return true;
  }
}
