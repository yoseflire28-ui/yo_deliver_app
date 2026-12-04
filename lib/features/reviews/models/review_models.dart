part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════
// REVIEW MODELS — Phase 9 (Reviews & Ratings)
// ═══════════════════════════════════════════════════════════════════════════

enum ReviewType { restaurant, rider }

class RestaurantReview {
  RestaurantReview({
    required this.id,
    required this.orderId,
    required this.orderNumber,
    required this.restaurantName,
    required this.restaurantImage,
    required this.overallRating,
    required this.foodQualityRating,
    required this.serviceRating,
    required this.valueRating,
    required this.submittedAt,
    this.title = '',
    this.reviewText = '',
    this.photoUrls = const [],
  });

  final String id;
  final String orderId;
  final String orderNumber;
  final String restaurantName;
  final String restaurantImage;
  int overallRating; // 1–5
  int foodQualityRating; // 1–5
  int serviceRating; // 1–5
  int valueRating; // 1–5
  String title;
  String reviewText;
  final List<String> photoUrls;
  final DateTime submittedAt;

  double get averageRating =>
      (foodQualityRating + serviceRating + valueRating) / 3.0;

  RestaurantReview copyWith({
    int? overallRating,
    int? foodQualityRating,
    int? serviceRating,
    int? valueRating,
    String? title,
    String? reviewText,
  }) {
    return RestaurantReview(
      id: id,
      orderId: orderId,
      orderNumber: orderNumber,
      restaurantName: restaurantName,
      restaurantImage: restaurantImage,
      overallRating: overallRating ?? this.overallRating,
      foodQualityRating: foodQualityRating ?? this.foodQualityRating,
      serviceRating: serviceRating ?? this.serviceRating,
      valueRating: valueRating ?? this.valueRating,
      title: title ?? this.title,
      reviewText: reviewText ?? this.reviewText,
      photoUrls: photoUrls,
      submittedAt: submittedAt,
    );
  }
}

class RiderReview {
  RiderReview({
    required this.id,
    required this.orderId,
    required this.orderNumber,
    required this.riderName,
    required this.overallRating,
    required this.speedRating,
    required this.communicationRating,
    required this.professionalismRating,
    required this.submittedAt,
    this.title = '',
    this.reviewText = '',
  });

  final String id;
  final String orderId;
  final String orderNumber;
  final String riderName;
  int overallRating; // 1–5
  int speedRating; // 1–5
  int communicationRating; // 1–5
  int professionalismRating; // 1–5
  String title;
  String reviewText;
  final DateTime submittedAt;

  double get averageRating =>
      (speedRating + communicationRating + professionalismRating) / 3.0;

  RiderReview copyWith({
    int? overallRating,
    int? speedRating,
    int? communicationRating,
    int? professionalismRating,
    String? title,
    String? reviewText,
  }) {
    return RiderReview(
      id: id,
      orderId: orderId,
      orderNumber: orderNumber,
      riderName: riderName,
      overallRating: overallRating ?? this.overallRating,
      speedRating: speedRating ?? this.speedRating,
      communicationRating: communicationRating ?? this.communicationRating,
      professionalismRating:
          professionalismRating ?? this.professionalismRating,
      title: title ?? this.title,
      reviewText: reviewText ?? this.reviewText,
      submittedAt: submittedAt,
    );
  }
}
