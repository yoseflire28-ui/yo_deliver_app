part of '../../../app/app.dart';

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key, this.initialCategory});
  final SupportCategory? initialCategory;

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  final _searchController = TextEditingController();
  SupportCategory? _category;
  String _query = '';

  @override
  void initState() {
    super.initState();
    _category = widget.initialCategory;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<SupportFaq> get _results {
    final query = _query.trim().toLowerCase();
    return SupportFaqContent.entries.where((faq) {
      final matchesCategory = _category == null || faq.category == _category;
      final matchesQuery =
          query.isEmpty ||
          faq.question.toLowerCase().contains(query) ||
          faq.answer.toLowerCase().contains(query) ||
          faq.category.label.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();
  }

  @override
  Widget build(BuildContext context) => SupportPage(
    title: 'Frequently Asked Questions',
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
          child: supportSearchField(
            controller: _searchController,
            hint: 'Search questions',
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        SizedBox(
          height: 54,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            children: [
              SupportCategoryChip(
                label: 'All',
                selected: _category == null,
                onTap: () => setState(() => _category = null),
              ),
              const SizedBox(width: 8),
              ...SupportCategory.values.map(
                (category) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: SupportCategoryChip(
                    label: category.label,
                    selected: _category == category,
                    onTap: () => setState(() {
                      _category = _category == category ? null : category;
                    }),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _results.isEmpty
              ? const Center(
                  child: SupportEmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No answers found',
                    description:
                        'Try another search or choose a different topic.',
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                  children: [
                    for (final category in SupportCategory.values)
                      if (_results.any((faq) => faq.category == category)) ...[
                        SupportSectionTitle(category.label),
                        ..._results
                            .where((faq) => faq.category == category)
                            .map(
                              (faq) => Padding(
                                padding: const EdgeInsets.only(bottom: 10),
                                child: SupportCard(
                                  onTap: () => Navigator.push(
                                    context,
                                    AppRoutes.feature(
                                      FaqDetailsScreen(faq: faq),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          faq.question,
                                          style: const TextStyle(
                                            color: AppColors.primaryTextColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),
                                      const Icon(
                                        Icons.chevron_right_rounded,
                                        color: AppColors.mutedText,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                      ],
                  ],
                ),
        ),
      ],
    ),
  );
}

class FaqDetailsScreen extends StatefulWidget {
  const FaqDetailsScreen({required this.faq, super.key});
  final SupportFaq faq;

  @override
  State<FaqDetailsScreen> createState() => _FaqDetailsScreenState();
}

class _FaqDetailsScreenState extends State<FaqDetailsScreen> {
  bool? _helpful;

  @override
  Widget build(BuildContext context) {
    final related = SupportFaqContent.entries
        .where(
          (faq) =>
              faq.category == widget.faq.category &&
              faq.question != widget.faq.question,
        )
        .take(3)
        .toList();
    return SupportPage(
      title: 'Answer',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: [
          Text(
            widget.faq.category.label.toUpperCase(),
            style: const TextStyle(
              color: AppColors.primary,
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            widget.faq.question,
            style: const TextStyle(
              color: AppColors.primaryTextColor,
              fontSize: 23,
              height: 1.25,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 20),
          SupportCard(
            child: Text(
              widget.faq.answer,
              style: const TextStyle(
                color: AppColors.secondaryTextColor,
                fontSize: 15,
                height: 1.65,
              ),
            ),
          ),
          if (widget.faq.category == SupportCategory.payments) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () => Navigator.push(
                context,
                AppRoutes.feature(const PaymentMethodScreen()),
              ),
              icon: const Icon(Icons.account_balance_wallet_outlined),
              label: const Text('Open payment information'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
          if (widget.faq.category == SupportCategory.delivery) ...[
            const SizedBox(height: 14),
            OutlinedButton.icon(
              onPressed: () {
                final deliveryOrders = OrdersService.instance.activeOrders
                    .where(
                      (order) => order.orderType == OrderTypeOption.delivery,
                    )
                    .toList();
                final order = deliveryOrders.isEmpty
                    ? null
                    : deliveryOrders.first;
                final Widget destination = order == null
                    ? const OrdersHomeScreen()
                    : OrderTrackingScreen(order: order);
                Navigator.push(context, AppRoutes.feature(destination));
              },
              icon: const Icon(Icons.location_on_outlined),
              label: const Text('Open delivery tracking'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
          const SizedBox(height: 24),
          SupportCard(
            child: Column(
              children: [
                const Text(
                  'Was this helpful?',
                  style: TextStyle(
                    color: AppColors.primaryTextColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _sendFeedback(true),
                        icon: const Icon(Icons.thumb_up_alt_outlined),
                        label: const Text('Yes'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _helpful == true
                              ? AppColors.primary
                              : AppColors.primaryTextColor,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => _sendFeedback(false),
                        icon: const Icon(Icons.thumb_down_alt_outlined),
                        label: const Text('No'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _helpful == false
                              ? AppColors.primary
                              : AppColors.primaryTextColor,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_helpful != null) ...[
                  const SizedBox(height: 6),
                  const Text(
                    'Thanks for your feedback.',
                    style: TextStyle(color: AppColors.secondaryTextColor),
                  ),
                ],
              ],
            ),
          ),
          if (related.isNotEmpty) ...[
            const SizedBox(height: 24),
            const SupportSectionTitle('Related questions'),
            ...related.map(
              (faq) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: SupportCard(
                  onTap: () => Navigator.pushReplacement(
                    context,
                    AppRoutes.feature(FaqDetailsScreen(faq: faq)),
                  ),
                  child: Text(
                    faq.question,
                    style: const TextStyle(
                      color: AppColors.primaryTextColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _sendFeedback(bool helpful) {
    setState(() => _helpful = helpful);
  }
}
