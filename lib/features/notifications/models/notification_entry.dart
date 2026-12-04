part of '../../../app/app.dart';

enum NotificationCategory {
  orders('Orders', Icons.receipt_long_rounded),
  delivery('Delivery', Icons.delivery_dining_rounded),
  promotions('Offers', Icons.local_offer_rounded),
  restaurants('Restaurants', Icons.storefront_rounded),
  payments('Payments', Icons.account_balance_wallet_rounded),
  account('Account', Icons.person_rounded),
  announcements('Announcements', Icons.campaign_rounded);

  const NotificationCategory(this.label, this.icon);

  final String label;
  final IconData icon;
}

class AppNotification {
  const AppNotification({
    required this.id,
    required this.category,
    required this.title,
    required this.preview,
    required this.message,
    required this.createdAt,
    this.isRead = false,
    this.relatedOrderId,
    this.relatedOrderNumber,
    this.restaurantName,
  });

  final String id;
  final NotificationCategory category;
  final String title;
  final String preview;
  final String message;
  final DateTime createdAt;
  final bool isRead;
  final String? relatedOrderId;
  final String? relatedOrderNumber;
  final String? restaurantName;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      category: category,
      title: title,
      preview: preview,
      message: message,
      createdAt: createdAt,
      isRead: isRead ?? this.isRead,
      relatedOrderId: relatedOrderId,
      relatedOrderNumber: relatedOrderNumber,
      restaurantName: restaurantName,
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'category': category.name,
    'title': title,
    'preview': preview,
    'message': message,
    'createdAt': createdAt.toIso8601String(),
    'isRead': isRead,
    'relatedOrderId': relatedOrderId,
    'relatedOrderNumber': relatedOrderNumber,
    'restaurantName': restaurantName,
  };

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    return AppNotification(
      id: json['id'] as String,
      category: NotificationCategory.values.firstWhere(
        (category) => category.name == json['category'],
      ),
      title: json['title'] as String,
      preview: json['preview'] as String,
      message: json['message'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      isRead: json['isRead'] as bool? ?? false,
      relatedOrderId: json['relatedOrderId'] as String?,
      relatedOrderNumber: json['relatedOrderNumber'] as String?,
      restaurantName: json['restaurantName'] as String?,
    );
  }
}
