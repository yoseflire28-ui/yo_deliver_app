part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// CART SERVICE — Phase 6 (Mock-First, Backend-Ready Architecture)
// ═══════════════════════════════════════════════════════════════════════════════

class CartService extends ChangeNotifier {
  CartService._();
  static final CartService instance = CartService._();

  final List<CartItem> _items = [];
  String _orderInstructions = '';
  String? _couponCode;
  int _couponDiscount = 0;
  bool _freeDelivery = false;
  OrderTypeOption _orderType = OrderTypeOption.delivery;

  // ── Accessors ─────────────────────────────────────────────────────────────
  List<CartItem> get items => List.unmodifiable(_items);
  bool get isEmpty => _items.isEmpty;
  bool get isNotEmpty => _items.isNotEmpty;
  List<CartItem> get unavailableItems =>
      List.unmodifiable(_items.where((item) => !item.food.available));
  bool get canContinueToOrder =>
      _items.isNotEmpty &&
      unavailableItems.isEmpty &&
      _items.first.restaurant.open;
  int get itemCount => _items.fold(0, (sum, i) => sum + i.quantity);
  String get orderInstructions => _orderInstructions;
  String? get couponCode => _couponCode;
  int get couponDiscount => _couponDiscount;
  bool get freeDelivery => _freeDelivery;
  OrderTypeOption get orderType => _orderType;

  PhaseRestaurant? get restaurant =>
      _items.isEmpty ? null : _items.first.restaurant;

  // ── Calculations ──────────────────────────────────────────────────────────
  int get subtotal => _items.fold(0, (sum, i) => sum + i.lineTotal);

  int get deliveryFee {
    if (isEmpty) return 0;
    if (_orderType != OrderTypeOption.delivery) return 0;
    if (_freeDelivery) return 0;
    return 40;
  }

  int get serviceFee => isEmpty ? 0 : 10;

  int get discount => _couponDiscount.clamp(0, subtotal);

  int get total {
    if (isEmpty) return 0;
    return (subtotal + deliveryFee + serviceFee - discount).clamp(0, 999999);
  }

  // ── Restaurant Restriction ────────────────────────────────────────────────
  bool canAddFrom(PhaseRestaurant newRestaurant) {
    if (_items.isEmpty) return true;
    return _items.first.restaurant.name == newRestaurant.name;
  }

  /// Attempts to add an item. Returns true if added, false if restaurant mismatch.
  bool addItem(CartItem item) {
    if (!item.food.available || !item.restaurant.open) {
      return false;
    }
    if (!canAddFrom(item.restaurant)) {
      return false;
    }

    // Check if identical item already exists (same food, size, spice, extras)
    final existingIdx = _items.indexWhere(
      (i) =>
          i.food.name == item.food.name &&
          i.size == item.size &&
          i.spiceLevel == item.spiceLevel &&
          i.extraInjera == item.extraInjera &&
          i.extraSauce == item.extraSauce &&
          i.extraCheese == item.extraCheese &&
          i.noOnion == item.noOnion &&
          i.noTomato == item.noTomato &&
          i.specialInstructions == item.specialInstructions,
    );

    if (existingIdx != -1) {
      _items[existingIdx].quantity += item.quantity;
    } else {
      _items.add(item);
    }

    _syncGlobals();
    notifyListeners();
    return true;
  }

  void clearAndAdd(CartItem item) {
    if (!item.food.available || !item.restaurant.open) return;
    _items.clear();
    _couponCode = null;
    _couponDiscount = 0;
    _freeDelivery = false;
    _items.add(item);
    _syncGlobals();
    notifyListeners();
  }

  // ── Item Mutations ────────────────────────────────────────────────────────
  void updateItem(String id, CartItem updated) {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx != -1) {
      _items[idx] = updated;
      _syncGlobals();
      notifyListeners();
    }
  }

  void removeItem(String id) {
    _items.removeWhere((i) => i.id == id);
    if (_items.isEmpty) {
      _couponCode = null;
      _couponDiscount = 0;
      _freeDelivery = false;
      _orderInstructions = '';
    }
    _syncGlobals();
    notifyListeners();
  }

  void removeUnavailableItems() {
    _items.removeWhere((item) => !item.food.available);
    if (_items.isEmpty) {
      _couponCode = null;
      _couponDiscount = 0;
      _freeDelivery = false;
      _orderInstructions = '';
    }
    _syncGlobals();
    notifyListeners();
  }

  void increaseQty(String id) {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx != -1) {
      _items[idx].quantity++;
      _syncGlobals();
      notifyListeners();
    }
  }

  void decreaseQty(String id) {
    final idx = _items.indexWhere((i) => i.id == id);
    if (idx != -1) {
      if (_items[idx].quantity <= 1) {
        removeItem(id);
      } else {
        _items[idx].quantity--;
        _syncGlobals();
        notifyListeners();
      }
    }
  }

  void clearCart() {
    _items.clear();
    _couponCode = null;
    _couponDiscount = 0;
    _freeDelivery = false;
    _orderInstructions = '';
    _syncGlobals();
    notifyListeners();
  }

  void setOrderInstructions(String text) {
    _orderInstructions = text.trim();
    notifyListeners();
  }

  void setOrderType(OrderTypeOption type) {
    _orderType = type;
    _syncGlobals();
    notifyListeners();
  }

  // ── Coupons ───────────────────────────────────────────────────────────────
  String? applyCoupon(String code) {
    final clean = code.trim().toUpperCase();
    if (clean == 'YO100') {
      _couponCode = clean;
      _couponDiscount = 100;
      _freeDelivery = false;
    } else if (clean == 'SAVE50') {
      _couponCode = clean;
      _couponDiscount = 50;
      _freeDelivery = false;
    } else if (clean == 'FREESHIP') {
      _couponCode = clean;
      _couponDiscount = 0;
      _freeDelivery = true;
    } else {
      return 'Invalid coupon code. Try YO100, SAVE50, or FREESHIP.';
    }
    _syncGlobals();
    notifyListeners();
    return null;
  }

  void removeCoupon() {
    _couponCode = null;
    _couponDiscount = 0;
    _freeDelivery = false;
    _syncGlobals();
    notifyListeners();
  }

  // ── Sync with global variables for Phase 1-5 compatibility ─────────────────
  void _syncGlobals() {
    _cartCount = itemCount;
    _cartTotal = total;
    _cartRestaurantName = restaurant?.name;
    _appliedCouponCode = _couponCode;
    _appliedCouponDiscount = _couponDiscount;
    _appliedFreeDelivery = _freeDelivery;
  }
}
