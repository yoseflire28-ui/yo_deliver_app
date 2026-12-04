part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// ORDER MODELS — Phase 8 (Orders & Tracking)
// ═══════════════════════════════════════════════════════════════════════════════

enum OrderStatus {
  placed('Order Placed', 'Your order has been placed successfully.'),
  confirmed('Order Confirmed', 'The restaurant has confirmed your order.'),
  preparing('Preparing Food', 'The kitchen is preparing your delicious meal.'),
  riderAssigned('Rider Assigned', 'A delivery partner has been assigned.'),
  readyForPickup('Ready for Pickup', 'Your food is packed and ready for collection.'),
  readyToServe('Ready to Serve', 'Your meal is plated and being brought to your table.'),
  pickedUp('Picked Up', 'Rider has picked up your food and is departing.'),
  onTheWay('On the Way', 'Your rider is en route to your location.'),
  delivered('Delivered', 'Your order has been delivered. Enjoy your meal!'),
  served('Served', 'Meal served at your table. Bon appétit!'),
  cancelled('Cancelled', 'This order has been cancelled.');

  const OrderStatus(this.title, this.subtitle);
  final String title;
  final String subtitle;

  bool get isActive =>
      this != OrderStatus.delivered &&
      this != OrderStatus.served &&
      this != OrderStatus.cancelled;

  bool get isCompleted =>
      this == OrderStatus.delivered || this == OrderStatus.served;

  bool get isCancelled => this == OrderStatus.cancelled;
}

class RiderProfile {
  const RiderProfile({
    required this.name,
    required this.phone,
    required this.vehicle,
    required this.plateNumber,
    required this.rating,
    required this.deliveriesCount,
    this.photoUrl =
        'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=400&fit=crop&auto=format',
  });

  final String name;
  final String phone;
  final String vehicle;
  final String plateNumber;
  final double rating;
  final int deliveriesCount;
  final String photoUrl;

  static const RiderProfile sample = RiderProfile(
    name: 'Abebe Kebede',
    phone: '+251 911 889 900',
    vehicle: 'TVS Apache 150 Scooter (Red)',
    plateNumber: 'ET-AA-3-8472',
    rating: 4.9,
    deliveriesCount: 428,
    photoUrl:
        'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=400&fit=crop&auto=format',
  );
}

class OrderChatMessage {
  const OrderChatMessage({
    required this.id,
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isCustomer = true,
  });

  final String id;
  final String sender;
  final String text;
  final DateTime timestamp;
  final bool isCustomer;
}

class TrackedOrder {
  TrackedOrder({
    required this.id,
    required this.orderNumber,
    required this.restaurant,
    required this.orderType,
    required this.items,
    required this.status,
    required this.placedAt,
    required this.subtotal,
    required this.deliveryFee,
    required this.serviceFee,
    required this.discount,
    required this.total,
    required this.paymentMethod,
    this.deliveryAddress,
    this.tableNumber,
    this.pickupTime,
    this.rider = RiderProfile.sample,
    this.deliveryPin = '4829',
    this.cancellationReason,
    this.estimatedArrivalMinutes = 20,
    this.riderLatitude = 7.5520,
    this.riderLongitude = 7.5580,
    this.messages = const [],
    this.foodRating = 0,
    this.deliveryRating = 0,
    this.tippedAmount = 0,
  });

  final String id;
  final String orderNumber;
  final PhaseRestaurant restaurant;
  final OrderTypeOption orderType;
  final List<CartItem> items;
  OrderStatus status;
  final DateTime placedAt;
  final int subtotal;
  final int deliveryFee;
  final int serviceFee;
  final int discount;
  final int total;
  final PaymentMethod paymentMethod;
  final DeliveryAddress? deliveryAddress;
  final String? tableNumber;
  final String? pickupTime;
  RiderProfile rider;
  final String deliveryPin;
  String? cancellationReason;
  int estimatedArrivalMinutes;
  double riderLatitude;
  double riderLongitude;
  List<OrderChatMessage> messages;
  int foodRating;
  int deliveryRating;
  int tippedAmount;

  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);

  bool get isCancellable =>
      status == OrderStatus.placed ||
      status == OrderStatus.confirmed ||
      status == OrderStatus.preparing;

  List<OrderStatus> get statusSteps {
    switch (orderType) {
      case OrderTypeOption.delivery:
        return [
          OrderStatus.placed,
          OrderStatus.confirmed,
          OrderStatus.preparing,
          OrderStatus.riderAssigned,
          OrderStatus.pickedUp,
          OrderStatus.onTheWay,
          OrderStatus.delivered,
        ];
      case OrderTypeOption.pickup:
        return [
          OrderStatus.placed,
          OrderStatus.confirmed,
          OrderStatus.preparing,
          OrderStatus.readyForPickup,
          OrderStatus.pickedUp,
        ];
      case OrderTypeOption.dineIn:
        return [
          OrderStatus.placed,
          OrderStatus.confirmed,
          OrderStatus.preparing,
          OrderStatus.readyToServe,
          OrderStatus.served,
        ];
    }
  }

  TrackedOrder copyWith({
    OrderStatus? status,
    int? estimatedArrivalMinutes,
    double? riderLatitude,
    double? riderLongitude,
    String? cancellationReason,
    List<OrderChatMessage>? messages,
    int? foodRating,
    int? deliveryRating,
    int? tippedAmount,
  }) {
    return TrackedOrder(
      id: id,
      orderNumber: orderNumber,
      restaurant: restaurant,
      orderType: orderType,
      items: List.from(items),
      status: status ?? this.status,
      placedAt: placedAt,
      subtotal: subtotal,
      deliveryFee: deliveryFee,
      serviceFee: serviceFee,
      discount: discount,
      total: total,
      paymentMethod: paymentMethod,
      deliveryAddress: deliveryAddress,
      tableNumber: tableNumber,
      pickupTime: pickupTime,
      rider: rider,
      deliveryPin: deliveryPin,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      estimatedArrivalMinutes:
          estimatedArrivalMinutes ?? this.estimatedArrivalMinutes,
      riderLatitude: riderLatitude ?? this.riderLatitude,
      riderLongitude: riderLongitude ?? this.riderLongitude,
      messages: messages ?? List.from(this.messages),
      foodRating: foodRating ?? this.foodRating,
      deliveryRating: deliveryRating ?? this.deliveryRating,
      tippedAmount: tippedAmount ?? this.tippedAmount,
    );
  }
}
