part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════
// REVIEWS SERVICE — Local State
// ═══════════════════════════════════════════════════════════════════════════

class ReviewsService extends ChangeNotifier {
  ReviewsService._();
  static final ReviewsService instance = ReviewsService._();

  final List<RestaurantReview> _restaurantReviews = [];
  final List<RiderReview> _riderReviews = [];

  List<RestaurantReview> get restaurantReviews =>
      List.unmodifiable(_restaurantReviews);
  List<RiderReview> get riderReviews => List.unmodifiable(_riderReviews);

  // ── Submission ──────────────────────────────────────────────────────────

  /// Returns false if a review for this orderId already exists.
  bool canReviewRestaurant(String orderId) =>
      !_restaurantReviews.any((r) => r.orderId == orderId);

  bool canReviewRider(String orderId) =>
      !_riderReviews.any((r) => r.orderId == orderId);

  RestaurantReview? getRestaurantReview(String orderId) {
    try {
      return _restaurantReviews.firstWhere((r) => r.orderId == orderId);
    } catch (_) {
      return null;
    }
  }

  RiderReview? getRiderReview(String orderId) {
    try {
      return _riderReviews.firstWhere((r) => r.orderId == orderId);
    } catch (_) {
      return null;
    }
  }

  RestaurantReview submitRestaurantReview({
    required String orderId,
    required String orderNumber,
    required String restaurantName,
    required String restaurantImage,
    required int overallRating,
    required int foodQualityRating,
    required int serviceRating,
    required int valueRating,
    String title = '',
    String reviewText = '',
  }) {
    final review = RestaurantReview(
      id: 'rr-${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      orderNumber: orderNumber,
      restaurantName: restaurantName,
      restaurantImage: restaurantImage,
      overallRating: overallRating,
      foodQualityRating: foodQualityRating,
      serviceRating: serviceRating,
      valueRating: valueRating,
      title: title,
      reviewText: reviewText,
      submittedAt: DateTime.now(),
    );
    _restaurantReviews.insert(0, review);
    notifyListeners();
    return review;
  }

  RiderReview submitRiderReview({
    required String orderId,
    required String orderNumber,
    required String riderName,
    required int overallRating,
    required int speedRating,
    required int communicationRating,
    required int professionalismRating,
    String title = '',
    String reviewText = '',
  }) {
    final review = RiderReview(
      id: 'rdr-${DateTime.now().millisecondsSinceEpoch}',
      orderId: orderId,
      orderNumber: orderNumber,
      riderName: riderName,
      overallRating: overallRating,
      speedRating: speedRating,
      communicationRating: communicationRating,
      professionalismRating: professionalismRating,
      title: title,
      reviewText: reviewText,
      submittedAt: DateTime.now(),
    );
    _riderReviews.insert(0, review);
    notifyListeners();
    return review;
  }

  // ── Edit ────────────────────────────────────────────────────────────────

  void updateRestaurantReview(
    String reviewId, {
    int? overallRating,
    int? foodQualityRating,
    int? serviceRating,
    int? valueRating,
    String? title,
    String? reviewText,
  }) {
    final idx = _restaurantReviews.indexWhere((r) => r.id == reviewId);
    if (idx == -1) return;
    final old = _restaurantReviews[idx];
    _restaurantReviews[idx] = old.copyWith(
      overallRating: overallRating,
      foodQualityRating: foodQualityRating,
      serviceRating: serviceRating,
      valueRating: valueRating,
      title: title,
      reviewText: reviewText,
    );
    notifyListeners();
  }

  void updateRiderReview(
    String reviewId, {
    int? overallRating,
    int? speedRating,
    int? communicationRating,
    int? professionalismRating,
    String? title,
    String? reviewText,
  }) {
    final idx = _riderReviews.indexWhere((r) => r.id == reviewId);
    if (idx == -1) return;
    final old = _riderReviews[idx];
    _riderReviews[idx] = old.copyWith(
      overallRating: overallRating,
      speedRating: speedRating,
      communicationRating: communicationRating,
      professionalismRating: professionalismRating,
      title: title,
      reviewText: reviewText,
    );
    notifyListeners();
  }

  // ── Delete ──────────────────────────────────────────────────────────────

  void deleteRestaurantReview(String reviewId) {
    _restaurantReviews.removeWhere((r) => r.id == reviewId);
    notifyListeners();
  }

  void deleteRiderReview(String reviewId) {
    _riderReviews.removeWhere((r) => r.id == reviewId);
    notifyListeners();
  }

}
