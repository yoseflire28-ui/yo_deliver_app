part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// CHECKOUT SERVICE
// ═══════════════════════════════════════════════════════════════════════════════

class CheckoutService extends ChangeNotifier {
  CheckoutService._();
  static final CheckoutService instance = CheckoutService._();

  // ── State ──────────────────────────────────────────────────────────────────
  final List<DeliveryAddress> _addresses = [];
  DeliveryAddress? _selectedAddress;
  PaymentMethod _paymentMethod = PaymentMethod.cashOnDelivery;
  PaymentStatus _paymentStatus = PaymentStatus.pending;
  String? _telebirrPhone;
  MockOrder? _lastOrder;
  bool _isPlacingOrder = false;

  // ── Accessors ──────────────────────────────────────────────────────────────
  List<DeliveryAddress> get addresses => List.unmodifiable(_addresses);
  DeliveryAddress? get selectedAddress => _selectedAddress;
  PaymentMethod get paymentMethod => _paymentMethod;
  PaymentStatus get paymentStatus => _paymentStatus;
  String? get telebirrPhone => _telebirrPhone;
  MockOrder? get lastOrder => _lastOrder;
  bool get isPlacingOrder => _isPlacingOrder;

  // ── Computed ───────────────────────────────────────────────────────────────
  List<PaymentMethod> availablePaymentMethods(OrderTypeOption orderType) {
    if (orderType == OrderTypeOption.delivery) {
      return [PaymentMethod.cashOnDelivery, PaymentMethod.telebirr];
    } else {
      return [PaymentMethod.cashAtRestaurant, PaymentMethod.telebirr];
    }
  }

  // ── Address Management ─────────────────────────────────────────────────────
  void selectAddress(DeliveryAddress addr) {
    _selectedAddress = addr;
    notifyListeners();
  }

  void addAddress(DeliveryAddress addr) {
    _addresses.add(addr);
    if (_addresses.length == 1 || addr.isDefault) {
      _selectedAddress = addr;
      // Clear other defaults
      for (final a in _addresses) {
        if (a.id != addr.id) a.isDefault = false;
      }
    }
    notifyListeners();
  }

  void updateAddress(DeliveryAddress updated) {
    final idx = _addresses.indexWhere((a) => a.id == updated.id);
    if (idx != -1) {
      _addresses[idx] = updated;
      if (_selectedAddress?.id == updated.id) {
        _selectedAddress = updated;
      }
    }
    notifyListeners();
  }

  void removeAddress(String id) {
    _addresses.removeWhere((a) => a.id == id);
    if (_selectedAddress?.id == id) {
      _selectedAddress = _addresses.isNotEmpty ? _addresses.first : null;
    }
    notifyListeners();
  }

  void setDefaultAddress(String id) {
    for (final a in _addresses) {
      a.isDefault = (a.id == id);
    }
    notifyListeners();
  }

  // ── Payment ────────────────────────────────────────────────────────────────
  void setPaymentMethod(PaymentMethod method) {
    _paymentMethod = method;
    _paymentStatus = PaymentStatus.pending;
    notifyListeners();
  }

  void setTelebirrPhone(String phone) {
    _telebirrPhone = phone;
    notifyListeners();
  }

  void setPaymentStatus(PaymentStatus status) {
    _paymentStatus = status;
    notifyListeners();
  }

  // ── Place Order ────────────────────────────────────────────────────────────
  Future<MockOrder> placeOrder({
    required PhaseRestaurant restaurant,
    required OrderTypeOption orderType,
    required PaymentMethod paymentMethod,
    DeliveryAddress? address,
    String? tableNumber,
    String? pickupTime,
    required List<CartItem> items,
    required int subtotal,
    required int deliveryFee,
    required int serviceFee,
    required int discount,
    required int total,
    String paymentRef = '',
  }) {
    throw const ApiException('Order placement is unavailable until the Customer orders API is configured. No order was placed.');
  }

  // ── Reset ──────────────────────────────────────────────────────────────────
  void reset() {
    _selectedAddress = _addresses.isNotEmpty ? _addresses.firstWhere((a) => a.isDefault, orElse: () => _addresses.first) : null;
    _paymentMethod = PaymentMethod.cashOnDelivery;
    _paymentStatus = PaymentStatus.pending;
    _telebirrPhone = null;
    _isPlacingOrder = false;
    notifyListeners();
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// MOCK PAYMENT SERVICE — Phase 7
// ═══════════════════════════════════════════════════════════════════════════════

class MockPaymentService {
  MockPaymentService._();
  static final MockPaymentService instance = MockPaymentService._();

  Future<PaymentStatus> simulatePayment(PaymentMethod method, int amount) => Future.value(PaymentStatus.failed);

  String generateRef() {
    final ts = DateTime.now().millisecondsSinceEpoch;
    return 'TB${ts.toString().substring(ts.toString().length - 8).toUpperCase()}';
  }
}
