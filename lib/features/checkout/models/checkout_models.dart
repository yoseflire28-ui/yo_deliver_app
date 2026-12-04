part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// CHECKOUT MODELS — Phase 7
// ═══════════════════════════════════════════════════════════════════════════════

enum PaymentMethod {
  cashOnDelivery('Cash on Delivery', Icons.payments_rounded),
  cashAtRestaurant('Cash at Restaurant', Icons.storefront_rounded),
  telebirr('Telebirr', Icons.phone_android_rounded);

  const PaymentMethod(this.label, this.icon);
  final String label;
  final IconData icon;
}

enum PaymentStatus { pending, processing, success, failed, cancelled }

class DeliveryAddress {
  DeliveryAddress({
    required this.id,
    required this.label,
    required this.recipientName,
    required this.phone,
    required this.area,
    required this.street,
    this.building = '',
    this.landmark = '',
    this.instructions = '',
    this.lat = 7.5558,
    this.lng = 37.8486,
    this.isDefault = false,
  });

  final String id;
  String label;
  String recipientName;
  String phone;
  String area;
  String street;
  String building;
  String landmark;
  String instructions;
  double lat;
  double lng;
  bool isDefault;

  String get fullAddress {
    final parts = [street, if (building.isNotEmpty) building, area];
    return parts.join(', ');
  }

  DeliveryAddress copyWith({
    String? label,
    String? recipientName,
    String? phone,
    String? area,
    String? street,
    String? building,
    String? landmark,
    String? instructions,
    double? lat,
    double? lng,
    bool? isDefault,
  }) {
    return DeliveryAddress(
      id: id,
      label: label ?? this.label,
      recipientName: recipientName ?? this.recipientName,
      phone: phone ?? this.phone,
      area: area ?? this.area,
      street: street ?? this.street,
      building: building ?? this.building,
      landmark: landmark ?? this.landmark,
      instructions: instructions ?? this.instructions,
      lat: lat ?? this.lat,
      lng: lng ?? this.lng,
      isDefault: isDefault ?? this.isDefault,
    );
  }
}

class MockOrder {
  MockOrder({
    required this.orderNumber,
    required this.placedAt,
    required this.restaurant,
    required this.orderType,
    required this.paymentMethod,
    required this.address,
    required this.tableNumber,
    required this.pickupTime,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.discount,
    required this.total,
    required this.paymentRef,
  });

  final String orderNumber;
  final DateTime placedAt;
  final PhaseRestaurant restaurant;
  final OrderTypeOption orderType;
  final PaymentMethod paymentMethod;
  final DeliveryAddress? address;
  final String? tableNumber;
  final String? pickupTime;
  final List<CartItem> items;
  final int subtotal;
  final int deliveryFee;
  final int serviceFee;
  final int discount;
  final int total;
  final String paymentRef;

  int get estimatedMinutes => orderType == OrderTypeOption.delivery ? 30 : 15;
}
