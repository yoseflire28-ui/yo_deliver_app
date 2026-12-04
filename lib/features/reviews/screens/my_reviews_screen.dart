part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════
// SCREEN 105 — MY REVIEWS
// ═══════════════════════════════════════════════════════════════════════════

class MyReviewsScreen extends StatefulWidget {
  const MyReviewsScreen({super.key});

  @override
  State<MyReviewsScreen> createState() => _MyReviewsScreenState();
}

class _MyReviewsScreenState extends State<MyReviewsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  // ── Restaurant review actions ───────────────────────────────────────────

  void _editRestaurantReview(RestaurantReview review) {
    final order = _findOrderForReview(review.orderId, review.orderNumber);
    if (order == null) {
      _showOrderUnavailable();
      return;
    }
    Navigator.push(
      context,
      AppRoutes.feature(RateRestaurantScreen(order: order)),
    );
  }

  void _deleteRestaurantReview(RestaurantReview review) {
    _showDeleteConfirm(
      context,
      title: 'Delete Restaurant Review',
      message:
          'Are you sure you want to delete your review of "${review.restaurantName}"?',
      onConfirm: () {
        ReviewsService.instance.deleteRestaurantReview(review.id);
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Restaurant review deleted.'),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  // ── Rider review actions ────────────────────────────────────────────────

  void _editRiderReview(RiderReview review) {
    final order = _findOrderForReview(review.orderId, review.orderNumber);
    if (order == null) {
      _showOrderUnavailable();
      return;
    }
    Navigator.push(context, AppRoutes.feature(RateRiderScreen(order: order)));
  }

  void _deleteRiderReview(RiderReview review) {
    _showDeleteConfirm(
      context,
      title: 'Delete Rider Review',
      message:
          'Are you sure you want to delete your review of rider "${review.riderName}"?',
      onConfirm: () {
        ReviewsService.instance.deleteRiderReview(review.id);
        setState(() {});
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Rider review deleted.'),
            backgroundColor: Colors.red,
          ),
        );
      },
    );
  }

  // ── Helpers ─────────────────────────────────────────────────────────────

  TrackedOrder? _findOrderForReview(String orderId, String orderNumber) {
    return OrdersService.instance.findOrderById(orderId) ??
        OrdersService.instance.findOrderById(orderNumber);
  }

  void _showOrderUnavailable() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('The order linked to this review is unavailable.'),
      ),
    );
  }

  static void _showDeleteConfirm(
    BuildContext context, {
    required String title,
    required String message,
    required VoidCallback onConfirm,
  }) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: AppColors.primaryText,
          ),
        ),
        content: Text(
          message,
          style: TextStyle(color: AppColors.secondaryText),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              onConfirm();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text('Delete', style: TextStyle(color: AppColors.primaryTextColor)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final svc = ReviewsService.instance;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: const BackButton(),
        title: Text(
          'My Reviews',
          style: TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 18,
            color: AppColors.primaryText,
          ),
        ),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabCtrl,
          labelColor: AppColors.ember,
          unselectedLabelColor: AppColors.secondaryText,
          indicatorColor: AppColors.ember,
          labelStyle: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 13,
          ),
          tabs: [
            Tab(text: 'Restaurant (${svc.restaurantReviews.length})'),
            Tab(text: 'Rider (${svc.riderReviews.length})'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabCtrl,
        children: [_buildRestaurantReviewsTab(svc), _buildRiderReviewsTab(svc)],
      ),
    );
  }

  Widget _buildRestaurantReviewsTab(ReviewsService svc) {
    final reviews = svc.restaurantReviews;
    if (reviews.isEmpty) {
      return _EmptyReviewsState(
        icon: Icons.restaurant_rounded,
        message:
            'No restaurant reviews yet.\nRate a restaurant after completing an order.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: reviews.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (_, i) {
        final r = reviews[i];
        return _ReviewCard(
          title: r.restaurantName,
          subtitle: 'Order · ${r.orderNumber}',
          rating: r.overallRating,
          reviewText: r.reviewText,
          date: r.submittedAt,
          icon: Icons.restaurant_rounded,
          onEdit: () => _editRestaurantReview(r),
          onDelete: () => _deleteRestaurantReview(r),
        );
      },
    );
  }

  Widget _buildRiderReviewsTab(ReviewsService svc) {
    final reviews = svc.riderReviews;
    if (reviews.isEmpty) {
      return _EmptyReviewsState(
        icon: Icons.delivery_dining_rounded,
        message:
            'No rider reviews yet.\nRate your delivery rider after a delivery order.',
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: reviews.length,
      separatorBuilder: (_, __) => const SizedBox(height: 4),
      itemBuilder: (_, i) {
        final r = reviews[i];
        return _ReviewCard(
          title: r.riderName,
          subtitle: 'Order · ${r.orderNumber}',
          rating: r.overallRating,
          reviewText: r.reviewText,
          date: r.submittedAt,
          icon: Icons.delivery_dining_rounded,
          onEdit: () => _editRiderReview(r),
          onDelete: () => _deleteRiderReview(r),
        );
      },
    );
  }
}

class _EmptyReviewsState extends StatelessWidget {
  const _EmptyReviewsState({required this.icon, required this.message});
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.ember.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 40, color: AppColors.ember),
            ),
            const SizedBox(height: 20),
            Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: AppColors.secondaryText,
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
