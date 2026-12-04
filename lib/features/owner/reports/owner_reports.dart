part of '../../../app/app.dart';

enum OwnerReportPeriod { today, week, month, all }

enum OwnerPopularSort { quantity, revenue }

class OwnerPopularFood {
  const OwnerPopularFood({
    required this.food,
    required this.quantity,
    required this.revenue,
  });

  final String food;
  final int quantity;
  final double revenue;
}

class OwnerReportsScreen extends StatefulWidget {
  const OwnerReportsScreen({super.key});

  @override
  State<OwnerReportsScreen> createState() => _OwnerReportsScreenState();
}

class _OwnerReportsScreenState extends State<OwnerReportsScreen> {
  OwnerReportPeriod _period = OwnerReportPeriod.week;
  DateTimeRange? _customRange;

  List<OwnerOrder> get _filteredOrders {
    final now = DateTime.now();
    final start =
        _customRange?.start ??
        switch (_period) {
          OwnerReportPeriod.today => DateTime(now.year, now.month, now.day),
          OwnerReportPeriod.week => now.subtract(const Duration(days: 6)),
          OwnerReportPeriod.month => DateTime(now.year, now.month, 1),
          OwnerReportPeriod.all => DateTime(2000),
        };
    final end = _customRange?.end ?? now;
    return OwnerOrdersService.instance.orders
        .where(
          (order) =>
              !order.createdAt.isBefore(start) &&
              !order.createdAt.isAfter(end.add(const Duration(days: 1))),
        )
        .toList();
  }

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 4,
    child: Scaffold(
      appBar: AppBar(
        title: const Text('Sales Reports'),
        actions: [
          IconButton(
            tooltip: 'Choose report date range',
            onPressed: _chooseDateRange,
            icon: const Icon(Icons.date_range_rounded),
          ),
          IconButton(
            tooltip: 'Export report',
            onPressed: _exportReport,
            icon: const Icon(Icons.ios_share_rounded),
          ),
        ],
        bottom: const TabBar(
          isScrollable: true,
          tabs: [
            Tab(text: 'Sales'),
            Tab(text: 'Orders'),
            Tab(text: 'Popular food'),
            Tab(text: 'Revenue & payments'),
          ],
        ),
      ),
      body: AnimatedBuilder(
        animation: OwnerOrdersService.instance,
        builder: (context, _) => TabBarView(
          children: [
            _SalesSummaryTab(
              orders: _filteredOrders,
              period: _period,
              range: _customRange,
            ),
            _OrderStatisticsTab(orders: _filteredOrders),
            _PopularFoodTab(orders: _filteredOrders),
            _RevenuePaymentsTab(orders: _filteredOrders),
          ],
        ),
      ),
    ),
  );

  Future<void> _chooseDateRange() async {
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime.now().subtract(const Duration(days: 730)),
      lastDate: DateTime.now(),
      initialDateRange: _customRange,
    );
    if (range == null) return;
    setState(() {
      _customRange = range;
      _period = OwnerReportPeriod.all;
    });
  }

  Future<void> _exportReport() async {
    await showDialog<void>(
      context: context,
      builder: (context) => _OwnerReportExportDialog(
        orders: _filteredOrders,
        periodLabel: _customRange == null
            ? _period.name
            : '${_ownerDate(_customRange!.start)} to ${_ownerDate(_customRange!.end)}',
      ),
    );
  }
}

class _SalesSummaryTab extends StatelessWidget {
  const _SalesSummaryTab({
    required this.orders,
    required this.period,
    required this.range,
  });
  final List<OwnerOrder> orders;
  final OwnerReportPeriod period;
  final DateTimeRange? range;

  @override
  Widget build(BuildContext context) {
    final completed = orders
        .where(
          (order) =>
              order.status == OwnerOrderStatus.completed &&
              order.paymentStatus == 'paid',
        )
        .toList();
    final revenue = completed.fold<double>(
      0,
      (sum, order) => sum + order.amount,
    );
    final average = completed.isEmpty ? 0 : revenue / completed.length;
    final cancelled = orders
        .where(
          (order) =>
              order.status == OwnerOrderStatus.cancelled ||
              order.status == OwnerOrderStatus.rejected,
        )
        .length;
    final now = DateTime.now();
    final daily = List<double>.generate(7, (index) {
      final day = DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: 6 - index));
      return completed
          .where((order) => DateUtils.isSameDay(order.createdAt, day))
          .fold<double>(0, (sum, order) => sum + order.amount);
    });
    final weekly = List<double>.generate(6, (index) {
      final start = now.subtract(Duration(days: (5 - index) * 7 + 6));
      final end = start.add(const Duration(days: 7));
      return completed
          .where(
            (order) =>
                !order.createdAt.isBefore(start) &&
                order.createdAt.isBefore(end),
          )
          .fold<double>(0, (sum, order) => sum + order.amount);
    });
    final monthly = List<double>.generate(6, (index) {
      final monthStart = DateTime(now.year, now.month - 5 + index, 1);
      final monthEnd = DateTime(now.year, now.month - 4 + index, 1);
      return completed
          .where(
            (order) =>
                !order.createdAt.isBefore(monthStart) &&
                order.createdAt.isBefore(monthEnd),
          )
          .fold<double>(0, (sum, order) => sum + order.amount);
    });
    final allCompleted = OwnerOrdersService.instance.completedOrders.where(
      (order) => order.paymentStatus == 'paid',
    );
    final allRevenue = allCompleted.fold<double>(
      0,
      (sum, order) => sum + order.amount,
    );
    final todayRevenue = OwnerOrdersService.instance.orders
        .where(
          (order) =>
              order.status == OwnerOrderStatus.completed &&
              order.paymentStatus == 'paid' &&
              DateUtils.isSameDay(order.createdAt, now),
        )
        .fold<double>(0, (sum, order) => sum + order.amount);
    final weekRevenue = OwnerOrdersService.instance.orders
        .where(
          (order) =>
              order.status == OwnerOrderStatus.completed &&
              order.paymentStatus == 'paid' &&
              order.createdAt.isAfter(now.subtract(const Duration(days: 7))),
        )
        .fold<double>(0, (sum, order) => sum + order.amount);
    final monthRevenue = OwnerOrdersService.instance.orders
        .where(
          (order) =>
              order.status == OwnerOrderStatus.completed &&
              order.paymentStatus == 'paid' &&
              order.createdAt.year == now.year &&
              order.createdAt.month == now.month,
        )
        .fold<double>(0, (sum, order) => sum + order.amount);
    final comparisonStart =
        range?.start ??
        switch (period) {
          OwnerReportPeriod.today => DateTime(now.year, now.month, now.day),
          OwnerReportPeriod.week => now.subtract(const Duration(days: 6)),
          OwnerReportPeriod.month => DateTime(now.year, now.month, 1),
          OwnerReportPeriod.all => DateTime(2000),
        };
    final comparisonEnd = range?.end ?? now;
    final periodLength = comparisonEnd.difference(comparisonStart);
    final previousStart = comparisonStart.subtract(periodLength);
    final previousRevenue = period == OwnerReportPeriod.all && range == null
        ? null
        : OwnerOrdersService.instance.orders
              .where(
                (order) =>
                    order.status == OwnerOrderStatus.completed &&
                    order.paymentStatus == 'paid' &&
                    !order.createdAt.isBefore(previousStart) &&
                    order.createdAt.isBefore(comparisonStart),
              )
              .fold<double>(0, (sum, order) => sum + order.amount);
    final comparison = previousRevenue == null || previousRevenue == 0
        ? 'No previous-period sales to compare'
        : '${(((revenue - previousRevenue) / previousRevenue) * 100).toStringAsFixed(0)}% vs previous period';

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _ReportMetric(
              title: "Today's revenue",
              value: '${_formatEtb(todayRevenue)} ETB',
            ),
            _ReportMetric(
              title: 'Weekly revenue',
              value: '${_formatEtb(weekRevenue)} ETB',
            ),
            _ReportMetric(
              title: 'Monthly revenue',
              value: '${_formatEtb(monthRevenue)} ETB',
            ),
            _ReportMetric(
              title: 'Total revenue',
              value: '${_formatEtb(allRevenue)} ETB',
            ),
            _ReportMetric(title: 'Completed', value: '${completed.length}'),
            _ReportMetric(title: 'Cancelled / rejected', value: '$cancelled'),
            _ReportMetric(
              title: 'Average order',
              value: '${_formatEtb(average)} ETB',
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text('Comparison: $comparison'),
        const SizedBox(height: 14),
        _ReportSection(
          title: 'Daily sales · ${period.name}',
          values: daily,
          labels: const ['6d', '5d', '4d', '3d', '2d', '1d', 'Today'],
        ),
        _ReportSection(
          title: 'Weekly sales',
          values: weekly,
          labels: const ['W-5', 'W-4', 'W-3', 'W-2', 'W-1', 'Now'],
        ),
        _ReportSection(
          title: 'Monthly sales',
          values: monthly,
          labels: const ['M-5', 'M-4', 'M-3', 'M-2', 'M-1', 'Now'],
        ),
      ],
    );
  }
}

class _ReportMetric extends StatelessWidget {
  const _ReportMetric({required this.title, required this.value});
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: (MediaQuery.sizeOf(context).width - 48) / 2,
    child: Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 6),
            Text(value, style: Theme.of(context).textTheme.titleMedium),
          ],
        ),
      ),
    ),
  );
}

class _ReportSection extends StatelessWidget {
  const _ReportSection({
    required this.title,
    required this.values,
    required this.labels,
  });
  final String title;
  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          SizedBox(
            height: 145,
            child: _OwnerSalesChart(values: values, labels: labels),
          ),
        ],
      ),
    ),
  );
}

class _OwnerSalesChart extends StatelessWidget {
  const _OwnerSalesChart({required this.values, required this.labels});
  final List<double> values;
  final List<String> labels;

  @override
  Widget build(BuildContext context) {
    final maxValue = values.fold<double>(
      0,
      (maximum, value) => math.max(maximum, value).toDouble(),
    );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (var index = 0; index < values.length; index++)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomCenter,
                      child: FractionallySizedBox(
                        heightFactor: maxValue == 0
                            ? 0.02
                            : values[index] / maxValue,
                        widthFactor: 0.72,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: OwnerColors.primary,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    labels[index],
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _OrderStatisticsTab extends StatefulWidget {
  const _OrderStatisticsTab({required this.orders});
  final List<OwnerOrder> orders;

  @override
  State<_OrderStatisticsTab> createState() => _OrderStatisticsTabState();
}

class _OrderStatisticsTabState extends State<_OrderStatisticsTab> {
  OwnerOrderType? _type;
  OwnerOrderStatus? _status;

  @override
  Widget build(BuildContext context) {
    final filtered = widget.orders
        .where(
          (order) =>
              (_type == null || order.type == _type) &&
              (_status == null || order.status == _status),
        )
        .toList();
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<OwnerOrderType?>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Order type'),
                items: [
                  const DropdownMenuItem<OwnerOrderType?>(
                    value: null,
                    child: Text('All types'),
                  ),
                  for (final type in OwnerOrderType.values)
                    DropdownMenuItem(value: type, child: Text(type.label)),
                ],
                onChanged: (value) => setState(() => _type = value),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<OwnerOrderStatus?>(
                initialValue: _status,
                decoration: const InputDecoration(labelText: 'Status'),
                items: [
                  const DropdownMenuItem<OwnerOrderStatus?>(
                    value: null,
                    child: Text('All statuses'),
                  ),
                  for (final status in OwnerOrderStatus.values)
                    DropdownMenuItem(value: status, child: Text(status.label)),
                ],
                onChanged: (value) => setState(() => _status = value),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        for (final status in OwnerOrderStatus.values)
          _OrderStatusCount(
            status: status,
            count: filtered.where((order) => order.status == status).length,
            total: filtered.length,
          ),
        if (filtered.isEmpty) const Text('No orders in this date range.'),
      ],
    );
  }
}

class _OrderStatusCount extends StatelessWidget {
  const _OrderStatusCount({
    required this.status,
    required this.count,
    required this.total,
  });
  final OwnerOrderStatus status;
  final int count;
  final int total;

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(status.label)),
          SizedBox(
            width: 90,
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : count / total,
              minHeight: 8,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(width: 28, child: Text('$count', textAlign: TextAlign.end)),
        ],
      ),
    ),
  );
}

class _PopularFoodTab extends StatefulWidget {
  const _PopularFoodTab({required this.orders});
  final List<OwnerOrder> orders;

  @override
  State<_PopularFoodTab> createState() => _PopularFoodTabState();
}

class _PopularFoodTabState extends State<_PopularFoodTab> {
  int _limit = 5;
  OwnerPopularSort _sort = OwnerPopularSort.quantity;

  @override
  Widget build(BuildContext context) {
    final totals = <String, (int, double)>{};
    for (final order in widget.orders.where(
      (order) =>
          order.status == OwnerOrderStatus.completed &&
          order.paymentStatus != 'refunded' &&
          order.paymentStatus != 'partially_refunded',
    )) {
      for (final item in order.items) {
        final current = totals[item.name] ?? (0, 0);
        totals[item.name] = (
          current.$1 + item.quantity,
          current.$2 + item.total,
        );
      }
    }
    final foods =
        totals.entries
            .map(
              (entry) => OwnerPopularFood(
                food: entry.key,
                quantity: entry.value.$1,
                revenue: entry.value.$2,
              ),
            )
            .toList()
          ..sort(
            (a, b) => _sort == OwnerPopularSort.quantity
                ? b.quantity.compareTo(a.quantity)
                : b.revenue.compareTo(a.revenue),
          );
    final revenue = foods.fold<double>(0, (sum, item) => sum + item.revenue);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<int>(
                initialValue: _limit,
                decoration: const InputDecoration(labelText: 'Show'),
                items: const [
                  DropdownMenuItem(value: 5, child: Text('Top 5')),
                  DropdownMenuItem(value: 10, child: Text('Top 10')),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _limit = value);
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<OwnerPopularSort>(
                initialValue: _sort,
                decoration: const InputDecoration(labelText: 'Sort by'),
                items: const [
                  DropdownMenuItem(
                    value: OwnerPopularSort.quantity,
                    child: Text('Quantity sold'),
                  ),
                  DropdownMenuItem(
                    value: OwnerPopularSort.revenue,
                    child: Text('Revenue'),
                  ),
                ],
                onChanged: (value) {
                  if (value != null) setState(() => _sort = value);
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (foods.isEmpty)
          const Text('No completed food sales in this date range.')
        else
          for (var index = 0; index < math.min(_limit, foods.length); index++)
            _PopularFoodCard(
              rank: index + 1,
              item: foods[index],
              share: revenue == 0 ? 0 : foods[index].revenue / revenue,
            ),
      ],
    );
  }
}

class _PopularFoodCard extends StatelessWidget {
  const _PopularFoodCard({
    required this.rank,
    required this.item,
    required this.share,
  });
  final int rank;
  final OwnerPopularFood item;
  final double share;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: OwnerColors.primary,
          child: Text(
            '$rank',
            style: const TextStyle(color: OwnerColors.background),
          ),
        ),
        title: Text(item.food),
        subtitle: Text(
          '${item.quantity} sold · ${(share * 100).toStringAsFixed(0)}% of sales',
        ),
        trailing: Text('${_formatEtb(item.revenue)} ETB'),
      ),
    );
  }
}

class _RevenuePaymentsTab extends StatelessWidget {
  const _RevenuePaymentsTab({required this.orders});
  final List<OwnerOrder> orders;

  @override
  Widget build(BuildContext context) {
    final completed = orders
        .where(
          (order) =>
              order.status == OwnerOrderStatus.completed &&
              order.paymentStatus == 'paid',
        )
        .toList();
    final gross = completed.fold<double>(0, (sum, order) => sum + order.amount);
    final cash = completed
        .where((order) => order.paymentMethod.toLowerCase().contains('cash'))
        .fold<double>(0, (sum, order) => sum + order.amount);
    final online = completed
        .where(
          (order) => order.paymentMethod.toLowerCase().contains('telebirr'),
        )
        .fold<double>(0, (sum, order) => sum + order.amount);
    final pending = orders
        .where(
          (order) =>
              order.paymentStatus == 'pending' ||
              order.paymentStatus == 'unpaid',
        )
        .fold<double>(0, (sum, order) => sum + order.amount);
    final failed = orders
        .where((order) => order.paymentStatus == 'failed')
        .fold<double>(0, (sum, order) => sum + order.amount);
    final refunded = orders
        .where(
          (order) =>
              order.paymentStatus == 'refunded' ||
              order.paymentStatus == 'partially_refunded',
        )
        .fold<double>(0, (sum, order) => sum + order.amount);
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Revenue details', style: Theme.of(context).textTheme.titleLarge),
        _OwnerAccountInfoRow(
          label: 'Gross sales',
          value: '${_formatEtb(gross)} ETB',
        ),
        _OwnerAccountInfoRow(
          label: 'Refunded order value',
          value: '${_formatEtb(refunded)} ETB',
        ),
        _OwnerAccountInfoRow(
          label: 'Net sales',
          value: '${_formatEtb(gross)} ETB',
        ),
        const SizedBox(height: 12),
        Text('Payment summary', style: Theme.of(context).textTheme.titleLarge),
        _OwnerAccountInfoRow(
          label: 'Cash payments',
          value: '${_formatEtb(cash)} ETB',
        ),
        _OwnerAccountInfoRow(
          label: 'Telebirr payments',
          value: '${_formatEtb(online)} ETB',
        ),
        _OwnerAccountInfoRow(
          label: 'Pending payments',
          value: '${_formatEtb(pending)} ETB',
        ),
        _OwnerAccountInfoRow(
          label: 'Failed payments',
          value: '${_formatEtb(failed)} ETB',
        ),
        const SizedBox(height: 12),
        Text('Order totals', style: Theme.of(context).textTheme.titleLarge),
        for (final order in completed)
          ListTile(
            title: Text(order.code),
            subtitle: Text('${order.paymentMethod} · ${order.paymentStatus}'),
            trailing: Text('${_formatEtb(order.amount)} ETB'),
          ),
      ],
    );
  }
}

class _OwnerReportExportDialog extends StatefulWidget {
  const _OwnerReportExportDialog({
    required this.orders,
    required this.periodLabel,
  });

  final List<OwnerOrder> orders;
  final String periodLabel;

  @override
  State<_OwnerReportExportDialog> createState() =>
      _OwnerReportExportDialogState();
}

class _OwnerReportExportDialogState extends State<_OwnerReportExportDialog> {
  String _type = 'Sales summary';

  String get _csv {
    final rows = <String>[
      'Report,$_type',
      'Period,${widget.periodLabel}',
      'Order ID,Date,Customer,Type,Status,Total ETB',
      for (final order in widget.orders)
        '${order.id},${order.createdAt.toIso8601String()},${order.customerName},${order.type.label},${order.status.label},${order.amount.toStringAsFixed(2)}',
    ];
    return rows.join('\n');
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text('Export report'),
    content: SizedBox(
      width: 520,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            initialValue: _type,
            decoration: const InputDecoration(labelText: 'Report type'),
            items: const [
              DropdownMenuItem(
                value: 'Sales summary',
                child: Text('Sales summary'),
              ),
              DropdownMenuItem(
                value: 'Order details',
                child: Text('Order details'),
              ),
              DropdownMenuItem(
                value: 'Payment summary',
                child: Text('Payment summary'),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _type = value);
            },
          ),
          const SizedBox(height: 12),
          Text('Date range: ${widget.periodLabel}'),
          const SizedBox(height: 8),
          const Text('CSV preview'),
          const SizedBox(height: 4),
          SizedBox(
            height: 180,
            child: SingleChildScrollView(
              child: SelectableText(_csv, style: const TextStyle(fontSize: 11)),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'CSV is copied to your clipboard locally; no file is uploaded.',
          ),
        ],
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Close'),
      ),
      FilledButton.icon(
        onPressed: () {
          final messenger = ScaffoldMessenger.of(context);
          Clipboard.setData(ClipboardData(text: _csv));
          Navigator.pop(context);
          messenger.showSnackBar(
            const SnackBar(content: Text('CSV copied to clipboard.')),
          );
        },
        icon: const Icon(Icons.copy_rounded),
        label: const Text('Copy CSV'),
      ),
    ],
  );
}
