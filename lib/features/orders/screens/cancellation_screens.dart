part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 94 — CANCEL ORDER WARNING
// ═══════════════════════════════════════════════════════════════════════════════

class CancelOrderScreen extends StatelessWidget {
  const CancelOrderScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Cancel Order',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [

          // Warning Header
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(22),
              boxShadow: const [
                BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
              ],
            ),
            child: Column(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.deepOrange.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.warning_amber_rounded, size: 44, color: AppColors.deepOrange),
                ),
                const SizedBox(height: 16),
                Text(
                  'Are you sure you want to cancel?',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: AppColors.primaryText),
                ),
                const SizedBox(height: 8),
                Text(
                  'Order ${order.orderNumber} from ${order.restaurant.name}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: AppColors.secondaryText, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Policy Card
          _CheckoutSectionCard(
            title: 'Cancellation & Refund Policy',
            icon: Icons.policy_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _policyPoint(
                  icon: Icons.check_circle_outline,
                  text: 'Full refund if cancelled before kitchen starts cooking.',
                ),
                _policyPoint(
                  icon: Icons.credit_card_rounded,
                  text: 'Telebirr payments are refunded instantly to your mobile account.',
                ),
                _policyPoint(
                  icon: Icons.money_off_rounded,
                  text: 'Cash orders incur 0 ETB charge upon cancellation.',
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Action Buttons
          PrimaryButton(
            label: 'Keep My Order',
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              Navigator.push(
                context,
                AppRoutes.feature(CancellationReasonScreen(order: order)),
              );
            },
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppColors.deepOrange, width: 1.5),
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            child: const Text(
              'Continue to Cancellation',
              style: TextStyle(color: AppColors.deepOrange, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }

  Widget _policyPoint({required IconData icon, required String text}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: AppColors.ember),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: TextStyle(fontSize: 12, color: AppColors.secondaryText, height: 1.35)),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 95 — CANCELLATION REASON
// ═══════════════════════════════════════════════════════════════════════════════

class CancellationReasonScreen extends StatefulWidget {
  const CancellationReasonScreen({super.key, required this.order});
  final TrackedOrder order;

  @override
  State<CancellationReasonScreen> createState() => _CancellationReasonScreenState();
}

class _CancellationReasonScreenState extends State<CancellationReasonScreen> {
  String _selectedReason = 'Changed my mind';
  final _commentController = TextEditingController();

  final List<String> _reasons = const [
    'Changed my mind',
    'Ordered by mistake',
    'Delivery estimate is too long',
    'Need to change delivery address',
    'Want to change food items',
    'Other reason',
  ];

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  void _submitCancellation() {
    final reason = _selectedReason == 'Other reason' && _commentController.text.trim().isNotEmpty
        ? _commentController.text.trim()
        : _selectedReason;

    OrdersService.instance.cancelOrder(widget.order.id, reason);

    Navigator.pushReplacement(
      context,
      AppRoutes.feature(CancellationConfirmationScreen(order: widget.order, reason: reason)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        leading: BackButton(onPressed: () => Navigator.pop(context)),
        title: Text(
          'Reason for Cancellation',
          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: AppColors.primaryText),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        children: [

          Text(
            'Please select why you are cancelling',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: AppColors.primaryText),
          ),
          const SizedBox(height: 6),
          Text(
            'This feedback helps us improve our service in Hossana.',
            style: TextStyle(fontSize: 12, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 16),

          // Reasons List Card
          Container(
            decoration: BoxDecoration(
              color: AppColors.cardSurface,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
              ],
            ),
            child: Column(
              children: _reasons.map((r) {
                final isSelected = _selectedReason == r;
                return RadioListTile<String>(
                  value: r,
                  groupValue: _selectedReason,
                  activeColor: AppColors.ember,
                  title: Text(
                    r,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w600,
                      color: isSelected ? AppColors.ember : AppColors.primaryText,
                    ),
                  ),
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedReason = val);
                  },
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 16),

          // Additional comments
          Text(
            'Additional Details (Optional)',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: AppColors.secondaryText),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _commentController,
            maxLines: 3,
            decoration: yoInput('Type your feedback...', hint: 'Let us know how we could help'),
          ),
          const SizedBox(height: 24),

          // Submit Button
          PrimaryButton(
            label: 'Confirm Cancellation',
            onPressed: _submitCancellation,
          ),
        ],
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// SCREEN 96 — CANCELLATION CONFIRMATION
// ═══════════════════════════════════════════════════════════════════════════════

class CancellationConfirmationScreen extends StatelessWidget {
  const CancellationConfirmationScreen({super.key, required this.order, required this.reason});
  final TrackedOrder order;
  final String reason;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 32, 24, 48),
          children: [

            // Cancelled Icon & Header
            Center(
              child: Container(
                width: 90,
                height: 90,
                decoration: const BoxDecoration(
                  color: Color(0xFFFFEBEE),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.cancel_rounded, size: 54, color: Color(0xFFC62828)),
              ),
            ),
            const SizedBox(height: 18),
            Center(
              child: Text(
                'Order Cancelled',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, color: AppColors.primaryText),
              ),
            ),
            const SizedBox(height: 6),
            Center(
              child: Text(
                'Order ${order.orderNumber} has been successfully cancelled.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 13, color: AppColors.secondaryText),
              ),
            ),
            const SizedBox(height: 24),

            // Summary Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.cardSurface,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Color(0x0C000000), blurRadius: 10, offset: Offset(0, 3)),
                ],
              ),
              child: Column(
                children: [
                  _SummaryRow('Restaurant', order.restaurant.name),
                  _SummaryRow('Order Total', '${order.total} ETB'),
                  _SummaryRow('Reason', reason),
                  const Divider(height: 20),
                  _SummaryRow(
                    'Refund Status',
                    order.paymentMethod == PaymentMethod.telebirr
                        ? 'Telebirr Refund Pending (0–15 min)'
                        : 'No Charge (Cash on Delivery)',
                    highlight: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // Navigation Actions
            PrimaryButton(
              label: 'Browse Other Restaurants',
              onPressed: () => _selectMainTabFromInnerFlow(context, 0),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: () => _selectMainTabFromInnerFlow(context, 2),
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: AppColors.ember, width: 1.5),
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              child: const Text(
                'Back to Orders Home',
                style: TextStyle(color: AppColors.ember, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow(this.label, this.value, {this.highlight = false});
  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(fontSize: 12, color: AppColors.secondaryText, fontWeight: FontWeight.w600)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: highlight ? const Color(0xFF2E7D32) : AppColors.primaryText,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
