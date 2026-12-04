part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════
// SCREEN 100 — RATE RESTAURANT
// ═══════════════════════════════════════════════════════════════════════════

class RateRestaurantScreen extends StatefulWidget {
  const RateRestaurantScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  State<RateRestaurantScreen> createState() => _RateRestaurantScreenState();
}

class _RateRestaurantScreenState extends State<RateRestaurantScreen> {
  int _overall = 5;
  int _foodQuality = 5;
  int _service = 5;
  int _value = 5;

  void _continue() {
    Navigator.push(
      context,
      AppRoutes.feature(
        WriteRestaurantReviewScreen(
          order: widget.order,
          overallRating: _overall,
          foodQualityRating: _foodQuality,
          serviceRating: _service,
          valueRating: _value,
        ),
      ),
    );
  }

  String _ratingLabel(int r) {
    switch (r) {
      case 1:
        return 'Terrible';
      case 2:
        return 'Poor';
      case 3:
        return 'Average';
      case 4:
        return 'Good';
      case 5:
        return 'Excellent!';
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    final rest = widget.order.restaurant;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(),
        title: Text(
          'Rate Restaurant',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: AppColors.primaryText,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [

            // Restaurant card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0C000000),
                    blurRadius: 10,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      rest.image,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 64,
                        height: 64,
                        color: AppColors.lightOrange,
                        child: Icon(
                          Icons.restaurant_rounded,
                          color: AppColors.primaryTextColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rest.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          rest.cuisine,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Order · ${widget.order.orderNumber}',
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.ember,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // Overall star selector
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.ember.withValues(alpha: 0.08),
                    AppColors.background,
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.ember.withValues(alpha: 0.2),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'Overall Rating',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.secondaryText,
                    ),
                  ),
                  const SizedBox(height: 14),
                  _StarRatingRow(
                    rating: _overall,
                    onChanged: (v) => setState(() => _overall = v),
                    size: 44,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _ratingLabel(_overall),
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w900,
                      color: AppColors.ember,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Category ratings
            _ReviewSectionCard(
              title: 'Rate by Category',
              child: Column(
                children: [
                  _CategoryRatingRow(
                    label: '🍽 Food Quality',
                    rating: _foodQuality,
                    onChanged: (v) => setState(() => _foodQuality = v),
                  ),
                  const Divider(height: 1),
                  _CategoryRatingRow(
                    label: '👋 Service',
                    rating: _service,
                    onChanged: (v) => setState(() => _service = v),
                  ),
                  const Divider(height: 1),
                  _CategoryRatingRow(
                    label: '💰 Value for Money',
                    rating: _value,
                    onChanged: (v) => setState(() => _value = v),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            PrimaryButton(label: 'Continue', onPressed: _continue),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                'Skip Rating',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════
// SCREEN 101 — WRITE RESTAURANT REVIEW
// ═══════════════════════════════════════════════════════════════════════════

class WriteRestaurantReviewScreen extends StatefulWidget {
  const WriteRestaurantReviewScreen({
    super.key,
    required this.order,
    required this.overallRating,
    required this.foodQualityRating,
    required this.serviceRating,
    required this.valueRating,
    this.existingReview,
  });

  final TrackedOrder order;
  final int overallRating;
  final int foodQualityRating;
  final int serviceRating;
  final int valueRating;
  final RestaurantReview? existingReview;

  @override
  State<WriteRestaurantReviewScreen> createState() =>
      _WriteRestaurantReviewScreenState();
}

class _WriteRestaurantReviewScreenState
    extends State<WriteRestaurantReviewScreen> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _reviewCtrl;
  static const int _maxChars = 500;

  @override
  void initState() {
    super.initState();
    _titleCtrl = TextEditingController(
      text: widget.existingReview?.title ?? '',
    );
    _reviewCtrl = TextEditingController(
      text: widget.existingReview?.reviewText ?? '',
    );
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _reviewCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final svc = ReviewsService.instance;
    RestaurantReview review;

    if (widget.existingReview != null) {
      svc.updateRestaurantReview(
        widget.existingReview!.id,
        overallRating: widget.overallRating,
        foodQualityRating: widget.foodQualityRating,
        serviceRating: widget.serviceRating,
        valueRating: widget.valueRating,
        title: _titleCtrl.text.trim(),
        reviewText: _reviewCtrl.text.trim(),
      );
      review = svc.getRestaurantReview(widget.order.id)!;
    } else {
      review = svc.submitRestaurantReview(
        orderId: widget.order.id,
        orderNumber: widget.order.orderNumber,
        restaurantName: widget.order.restaurant.name,
        restaurantImage: widget.order.restaurant.image,
        overallRating: widget.overallRating,
        foodQualityRating: widget.foodQualityRating,
        serviceRating: widget.serviceRating,
        valueRating: widget.valueRating,
        title: _titleCtrl.text.trim(),
        reviewText: _reviewCtrl.text.trim(),
      );
    }

    final isDelivery =
        widget.order.orderType == OrderTypeOption.delivery;

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      AppRoutes.feature(
        ReviewSuccessScreen(
          restaurantReview: review,
          order: widget.order,
          canRateRider: isDelivery &&
              ReviewsService.instance.canReviewRider(widget.order.id),
        ),
      ),
    );
  }

  void _skip() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final rest = widget.order.restaurant;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(),
        title: Text(
          'Write Review',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: AppColors.primaryText,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [

            // Rating summary chip
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.ember.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: AppColors.ember.withValues(alpha: 0.2),
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      rest.image,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 48,
                        height: 48,
                        color: AppColors.lightOrange,
                        child: Icon(
                          Icons.restaurant_rounded,
                          color: AppColors.primaryTextColor,
                          size: 22,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          rest.name,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                            color: AppColors.primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        _StarDisplay(
                          rating: widget.overallRating.toDouble(),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Title input
            _ReviewSectionCard(
              title: 'Review Title (optional)',
              child: TextField(
                controller: _titleCtrl,
                decoration: yoInput(
                  'e.g. Great food and fast delivery!',
                  hint: 'Review title',
                ),
                maxLength: 80,
              ),
            ),

            // Review body
            _ReviewSectionCard(
              title: 'Write Your Review',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextField(
                    controller: _reviewCtrl,
                    maxLines: 5,
                    maxLength: _maxChars,
                    decoration: yoInput(
                      'Share your experience with others...',
                      hint: 'Write your review',
                    ).copyWith(counterText: ''),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${_reviewCtrl.text.length}/$_maxChars',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.secondaryText,
                    ),
                  ),
                ],
              ),
            ),

            PrimaryButton(
              label: widget.existingReview != null
                  ? 'Update Review'
                  : 'Submit Review',
              onPressed: _submit,
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: _skip,
              child: Text(
                'Skip — submit rating only',
                style: TextStyle(color: AppColors.secondaryText),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
