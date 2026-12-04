part of '../../../app/app.dart';

enum OrderTypeOption {
  delivery(
    'Delivery',
    'Get your food delivered to your location.',
    Icons.delivery_dining_rounded,
  ),
  dineIn(
    'Dine-in',
    'Enjoy your meal at the restaurant.',
    Icons.table_restaurant_rounded,
  ),
  pickup(
    'Pickup',
    'Order ahead and pick up your food.',
    Icons.shopping_bag_outlined,
  );

  const OrderTypeOption(this.title, this.description, this.icon);
  final String title;
  final String description;
  final IconData icon;
}

class DeliveryDetailsData {
  const DeliveryDetailsData({
    required this.recipientName,
    required this.phoneNumber,
    required this.address,
    required this.landmark,
    required this.instructions,
    required this.locationName,
    this.isInsideHossana,
  });

  final String recipientName;
  final String phoneNumber;
  final String address;
  final String landmark;
  final String instructions;
  final String locationName;
  final bool? isInsideHossana;

  DeliveryDetailsData copyWith({
    String? recipientName,
    String? phoneNumber,
    String? address,
    String? landmark,
    String? instructions,
    String? locationName,
    bool? isInsideHossana,
  }) {
    return DeliveryDetailsData(
      recipientName: recipientName ?? this.recipientName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      address: address ?? this.address,
      landmark: landmark ?? this.landmark,
      instructions: instructions ?? this.instructions,
      locationName: locationName ?? this.locationName,
      isInsideHossana: isInsideHossana ?? this.isInsideHossana,
    );
  }
}

class DineInDetailsData {
  const DineInDetailsData({
    required this.restaurantName,
    required this.tableNumber,
    required this.location,
    required this.qrPayload,
    this.zone = 'Main Dining Hall (Indoor)',
    this.guestCount = 2,
    this.isVerified = true,
  });

  final String restaurantName;
  final String tableNumber;
  final String location;
  final String qrPayload;
  final String zone;
  final int guestCount;
  final bool isVerified;
}

class PickupDetailsData {
  const PickupDetailsData({
    required this.customerName,
    required this.phoneNumber,
    required this.pickupTime,
    required this.restaurantName,
    required this.restaurantAddress,
    this.estimatedPrepTime = '15–25 min prep time',
    this.instructions = 'Please collect your order at the restaurant counter.',
  });

  final String customerName;
  final String phoneNumber;
  final String pickupTime;
  final String restaurantName;
  final String restaurantAddress;
  final String estimatedPrepTime;
  final String instructions;
}

class OrderTypeSelectionState {
  const OrderTypeSelectionState({
    required this.type,
    required this.restaurant,
    this.deliveryDetails,
    this.dineInDetails,
    this.pickupDetails,
  });

  final OrderTypeOption type;
  final PhaseRestaurant restaurant;
  final DeliveryDetailsData? deliveryDetails;
  final DineInDetailsData? dineInDetails;
  final PickupDetailsData? pickupDetails;
}
