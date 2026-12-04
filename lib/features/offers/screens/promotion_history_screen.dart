part of '../../../app/app.dart';

class PromotionHistoryScreen extends StatelessWidget {
  const PromotionHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Promotion History'),
        leading: const BackButton(),
      ),
      body: _promotionHistory.isEmpty
          ? const _PromotionHistoryEmptyState()
          : ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Text(
                  'Your past savings',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 14),
                for (final entry in _promotionHistory)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.cardSurface,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.local_offer_outlined,
                              color: AppColors.ember,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                entry.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                            Text(
                              '-${entry.discount} ETB',
                              style: const TextStyle(
                                color: AppColors.deepOrange,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          '${entry.restaurant} • ${entry.date}',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${entry.isCoupon ? 'Coupon' : 'Offer'}: ${entry.code}  •  Order ${entry.orderReference}',
                          style: TextStyle(
                            color: AppColors.secondaryText,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          'Order total: ${entry.orderTotal} ETB',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }
}

class _PromotionHistoryEmptyState extends StatelessWidget {
  const _PromotionHistoryEmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.history_rounded,
              size: 60,
              color: AppColors.lightOrange,
            ),
            const SizedBox(height: 14),
            const Text(
              'No promotion history yet',
              style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 7),
            Text(
              'Your past offer and coupon savings will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.secondaryText),
            ),
          ],
        ),
      ),
    );
  }
}
