part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════
// SCREEN 102 — RATE RIDER
// ═══════════════════════════════════════════════════════════════════════════

class RateRiderScreen extends StatefulWidget {
  const RateRiderScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  State<RateRiderScreen> createState() => _RateRiderScreenState();
}

class _RateRiderScreenState extends State<RateRiderScreen> {
  int _overall = 5;
  int _speed = 5;
  int _communication = 5;
  int _professionalism = 5;

  void _continue() {
    Navigator.push(
      context,
      AppRoutes.feature(
        WriteRiderReviewScreen(
          order: widget.order,
          overallRating: _overall,
          speedRating: _speed,
          communicationRating: _communication,
          professionalismRating: _professionalism,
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
    final rider = widget.order.rider;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(),
        title: Text(
          'Rate Rider',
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

            // Rider profile card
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
                    borderRadius: BorderRadius.circular(32),
                    child: Image.network(
                      rider.photoUrl,
                      width: 64,
                      height: 64,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 64,
                        height: 64,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            rider.name.isNotEmpty
                                ? rider.name[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryTextColor,
                            ),
                          ),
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
                          rider.name,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: AppColors.primaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          rider.vehicle,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.secondaryText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppColors.rating,
                              size: 14,
                            ),
                            const SizedBox(width: 3),
                            Text(
                              '${rider.rating} · ${rider.deliveriesCount} deliveries',
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.ember,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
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
                    'Overall Rider Rating',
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
                    label: '⚡ Delivery Speed',
                    rating: _speed,
                    onChanged: (v) => setState(() => _speed = v),
                  ),
                  const Divider(height: 1),
                  _CategoryRatingRow(
                    label: '📞 Communication',
                    rating: _communication,
                    onChanged: (v) => setState(() => _communication = v),
                  ),
                  const Divider(height: 1),
                  _CategoryRatingRow(
                    label: '🤝 Professionalism',
                    rating: _professionalism,
                    onChanged: (v) => setState(() => _professionalism = v),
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
                'Skip Rider Rating',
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
// SCREEN 103 — WRITE RIDER REVIEW
// ═══════════════════════════════════════════════════════════════════════════

class WriteRiderReviewScreen extends StatefulWidget {
  const WriteRiderReviewScreen({
    super.key,
    required this.order,
    required this.overallRating,
    required this.speedRating,
    required this.communicationRating,
    required this.professionalismRating,
    this.existingReview,
  });

  final TrackedOrder order;
  final int overallRating;
  final int speedRating;
  final int communicationRating;
  final int professionalismRating;
  final RiderReview? existingReview;

  @override
  State<WriteRiderReviewScreen> createState() => _WriteRiderReviewScreenState();
}

class _WriteRiderReviewScreenState extends State<WriteRiderReviewScreen> {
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
    RiderReview review;

    if (widget.existingReview != null) {
      svc.updateRiderReview(
        widget.existingReview!.id,
        overallRating: widget.overallRating,
        speedRating: widget.speedRating,
        communicationRating: widget.communicationRating,
        professionalismRating: widget.professionalismRating,
        title: _titleCtrl.text.trim(),
        reviewText: _reviewCtrl.text.trim(),
      );
      review = svc.getRiderReview(widget.order.id)!;
    } else {
      review = svc.submitRiderReview(
        orderId: widget.order.id,
        orderNumber: widget.order.orderNumber,
        riderName: widget.order.rider.name,
        overallRating: widget.overallRating,
        speedRating: widget.speedRating,
        communicationRating: widget.communicationRating,
        professionalismRating: widget.professionalismRating,
        title: _titleCtrl.text.trim(),
        reviewText: _reviewCtrl.text.trim(),
      );
    }

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      AppRoutes.feature(
        ReviewSuccessScreen(
          riderReview: review,
          order: widget.order,
          canRateRider: false,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rider = widget.order.rider;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(),
        title: Text(
          'Write Rider Review',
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

            // Rider summary chip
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
                    borderRadius: BorderRadius.circular(24),
                    child: Image.network(
                      rider.photoUrl,
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.buttonGradientStart, AppColors.buttonGradientEnd],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            rider.name.isNotEmpty
                                ? rider.name[0].toUpperCase()
                                : '?',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w900,
                              color: AppColors.primaryTextColor,
                            ),
                          ),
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
                          rider.name,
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

            _ReviewSectionCard(
              title: 'Review Title (optional)',
              child: TextField(
                controller: _titleCtrl,
                decoration: yoInput(
                  'e.g. Super fast and friendly!',
                  hint: 'Review title',
                ),
                maxLength: 80,
              ),
            ),

            _ReviewSectionCard(
              title: 'Write Your Feedback',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  TextField(
                    controller: _reviewCtrl,
                    maxLines: 5,
                    maxLength: _maxChars,
                    decoration: yoInput(
                      'Share your delivery experience...',
                      hint: 'Write your feedback',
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

            const SizedBox(height: 8),
            PrimaryButton(
              label: widget.existingReview != null
                  ? 'Update Rider Review'
                  : 'Submit Rider Review',
              onPressed: _submit,
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => Navigator.pop(context),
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
