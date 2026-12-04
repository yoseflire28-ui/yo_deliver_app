part of '../../../app/app.dart';

class NotificationsHomePage extends StatefulWidget {
  const NotificationsHomePage({super.key, this.isGuest = false});

  final bool isGuest;

  @override
  State<NotificationsHomePage> createState() => _NotificationsHomePageState();
}

class _NotificationsHomePageState extends State<NotificationsHomePage> {
  NotificationCategory? _category;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: NotificationsService.instance,
      builder: (context, _) {
        final allItems = NotificationsService.instance.notifications;
        final items = _category == null
            ? allItems
            : allItems.where((item) => item.category == _category).toList();
        final groups = <String, List<AppNotification>>{
          'Today': [],
          'Yesterday': [],
          'Earlier': [],
        };
        for (final item in items) {
          groups[_notificationDateGroup(item.createdAt)]!.add(item);
        }

        return Scaffold(
          backgroundColor: _NotificationColors.background(context),
          appBar: AppBar(
            backgroundColor: _NotificationColors.background(context),
            foregroundColor: _NotificationColors.primaryText(context),
            title: const Text(
              'Notifications',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            actions: [
              IconButton(
                tooltip: 'Mark all as read',
                onPressed: NotificationsService.instance.unreadCount == 0
                    ? null
                    : _confirmMarkAllRead,
                icon: const Icon(Icons.done_all_rounded),
              ),
              if (allItems.isNotEmpty)
                IconButton(
                  tooltip: 'Clear notifications',
                  onPressed: _confirmClearAll,
                  icon: const Icon(Icons.delete_sweep_outlined),
                ),
            ],
          ),
          body: !NotificationsService.instance.isInitialized
              ? const AppLoadingContent(message: 'Loading notifications...')
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    _buildCategoryFilters(),
                    if (allItems.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        child: Text(
                          '${NotificationsService.instance.unreadCount} unread',
                          style: TextStyle(
                            color: _NotificationColors.secondaryText(context),
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                    if (items.isEmpty)
                      _NotificationEmptyState(
                        title: allItems.isEmpty
                            ? 'You’re all caught up'
                            : 'No ${_category!.label.toLowerCase()} notifications',
                        message: allItems.isEmpty
                            ? 'New order, delivery, and account updates will appear here.'
                            : 'Try another category to see your updates.',
                      )
                    else
                      for (final group in groups.entries)
                        if (group.value.isNotEmpty) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(2, 14, 2, 8),
                            child: Text(
                              group.key,
                              style: TextStyle(
                                color: _NotificationColors.secondaryText(
                                  context,
                                ),
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          for (final item in group.value)
                            _buildNotificationTile(item),
                        ],
                  ],
                ),
        );
      },
    );
  }

  Widget _buildCategoryFilters() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          _categoryChip('All', null),
          for (final category in NotificationCategory.values)
            _categoryChip(category.label, category),
        ],
      ),
    );
  }

  Widget _categoryChip(String label, NotificationCategory? category) {
    final selected = _category == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => setState(() => _category = category),
        selectedColor: _NotificationColors.accent,
        backgroundColor: _NotificationColors.chip(context),
        labelStyle: TextStyle(
          color: selected
              ? Colors.white
              : _NotificationColors.secondaryText(context),
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
        side: BorderSide(
          color: selected
              ? _NotificationColors.accent
              : _NotificationColors.border(context),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        showCheckmark: false,
      ),
    );
  }

  Widget _buildNotificationTile(AppNotification item) {
    final unread = !item.isRead;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: unread
            ? _NotificationColors.accent.withValues(alpha: 0.09)
            : _NotificationColors.card(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: unread
              ? _NotificationColors.accent.withValues(alpha: 0.32)
              : _NotificationColors.border(context),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () async {
          await NotificationsService.instance.markAsRead(item.id);
          if (!mounted) return;
          Navigator.push(
            context,
            AppRoutes.feature(
              NotificationDetailsPage(
                notificationId: item.id,
                isGuest: widget.isGuest,
              ),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 4, 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: _NotificationColors.accent.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  item.category.icon,
                  color: _NotificationColors.accent,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: _NotificationColors.primaryText(context),
                              fontSize: 14,
                              fontWeight: unread
                                  ? FontWeight.w800
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        if (unread)
                          Padding(
                            padding: const EdgeInsets.only(left: 8, top: 5),
                            child: Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: _NotificationColors.accent,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.preview,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _NotificationColors.secondaryText(context),
                        fontSize: 12,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      '${item.category.label} · ${_formatNotificationTime(context, item.createdAt)}',
                      style: TextStyle(
                        color: _NotificationColors.mutedText(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Notification options',
                onSelected: (value) async {
                  if (value == 'delete') {
                    await NotificationsService.instance.delete(item.id);
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(Icons.delete_outline_rounded, size: 20),
                        SizedBox(width: 10),
                        Text('Delete'),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _confirmMarkAllRead() async {
    final unreadCount = NotificationsService.instance.unreadCount;
    if (unreadCount == 0) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Mark all as read?'),
        content: Text('Mark $unreadCount notifications as read?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Mark as read'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await NotificationsService.instance.markAllAsRead();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All notifications marked as read')),
    );
  }

  Future<void> _confirmClearAll() async {
    if (NotificationsService.instance.notifications.isEmpty) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear all notifications?'),
        content: const Text('This will permanently remove all notifications.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    await NotificationsService.instance.clearAll();
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Notifications cleared')));
  }
}

class NotificationDetailsPage extends StatefulWidget {
  const NotificationDetailsPage({
    super.key,
    required this.notificationId,
    this.isGuest = false,
  });

  final String notificationId;
  final bool isGuest;

  @override
  State<NotificationDetailsPage> createState() =>
      _NotificationDetailsPageState();
}

class _NotificationDetailsPageState extends State<NotificationDetailsPage> {
  @override
  void initState() {
    super.initState();
    unawaited(_markAsRead());
  }

  Future<void> _markAsRead() async {
    try {
      await NotificationsService.instance.markAsRead(widget.notificationId);
    } on Exception catch (error, stackTrace) {
      FlutterError.reportError(
        FlutterErrorDetails(
          exception: error,
          stack: stackTrace,
          library: 'notifications',
          context: ErrorDescription('while marking a notification as read'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: NotificationsService.instance,
      builder: (context, _) {
        final item = NotificationsService.instance.findById(
          widget.notificationId,
        );
        return Scaffold(
          backgroundColor: _NotificationColors.background(context),
          appBar: AppBar(
            backgroundColor: _NotificationColors.background(context),
            foregroundColor: _NotificationColors.primaryText(context),
            title: const Text('Notification details'),
          ),
          body: item == null
              ? const _NotificationEmptyState(
                  title: 'Notification unavailable',
                  message: 'This update may have been removed.',
                )
              : ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      width: 58,
                      height: 58,
                      decoration: BoxDecoration(
                        color: _NotificationColors.accent.withValues(
                          alpha: 0.14,
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        item.category.icon,
                        color: _NotificationColors.accent,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      item.category.label,
                      style: TextStyle(
                        color: _NotificationColors.accent,
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      item.title,
                      style: TextStyle(
                        color: _NotificationColors.primaryText(context),
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _formatFullNotificationDate(item.createdAt),
                      style: TextStyle(
                        color: _NotificationColors.mutedText(context),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: _NotificationColors.card(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: _NotificationColors.border(context),
                        ),
                      ),
                      child: Text(
                        item.message,
                        style: TextStyle(
                          color: _NotificationColors.primaryText(context),
                          fontSize: 15,
                          height: 1.55,
                        ),
                      ),
                    ),
                    if (item.restaurantName != null) ...[
                      const SizedBox(height: 14),
                      _NotificationDetailRow(
                        icon: Icons.storefront_rounded,
                        label: 'Restaurant',
                        value: item.restaurantName!,
                      ),
                    ],
                    if (item.relatedOrderNumber != null) ...[
                      const SizedBox(height: 10),
                      _NotificationDetailRow(
                        icon: Icons.receipt_long_rounded,
                        label: 'Order',
                        value: item.relatedOrderNumber!,
                      ),
                    ],
                    if (_hasDestination(item))
                      Padding(
                        padding: const EdgeInsets.only(top: 24),
                        child: SizedBox(
                          height: 52,
                          child: FilledButton.icon(
                            onPressed: () => _openDestination(item),
                            icon: Icon(_destinationIcon(item)),
                            label: Text(_destinationLabel(item)),
                            style: FilledButton.styleFrom(
                              backgroundColor: _NotificationColors.accent,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
        );
      },
    );
  }

  bool _hasDestination(AppNotification item) {
    return item.category == NotificationCategory.orders ||
        item.category == NotificationCategory.delivery ||
        item.category == NotificationCategory.payments ||
        item.category == NotificationCategory.promotions ||
        item.category == NotificationCategory.restaurants ||
        item.category == NotificationCategory.account ||
        item.category == NotificationCategory.announcements;
  }

  String _destinationLabel(AppNotification item) {
    switch (item.category) {
      case NotificationCategory.orders:
      case NotificationCategory.delivery:
      case NotificationCategory.payments:
        return 'View order';
      case NotificationCategory.promotions:
        return 'Explore offers';
      case NotificationCategory.restaurants:
        return 'Explore restaurants';
      case NotificationCategory.account:
        return 'Open profile';
      case NotificationCategory.announcements:
        return 'View update';
    }
  }

  IconData _destinationIcon(AppNotification item) {
    switch (item.category) {
      case NotificationCategory.orders:
      case NotificationCategory.delivery:
      case NotificationCategory.payments:
        return Icons.receipt_long_rounded;
      case NotificationCategory.promotions:
        return Icons.local_offer_rounded;
      case NotificationCategory.restaurants:
        return Icons.storefront_rounded;
      case NotificationCategory.account:
        return Icons.person_rounded;
      case NotificationCategory.announcements:
        return Icons.campaign_rounded;
    }
  }

  void _openDestination(AppNotification item) {
    switch (item.category) {
      case NotificationCategory.orders:
      case NotificationCategory.delivery:
      case NotificationCategory.payments:
        final order = OrdersService.instance.findOrderById(
          item.relatedOrderId ?? item.relatedOrderNumber ?? '',
        );
        if (order == null) {
          _selectMainTabFromInnerFlow(context, 2);
          return;
        }
        OrdersService.instance.selectOrder(order.id);
        if (order.status.isActive) {
          final Widget trackingPage;
          switch (order.orderType) {
            case OrderTypeOption.delivery:
              trackingPage = OrderTrackingScreen(order: order);
              break;
            case OrderTypeOption.pickup:
              trackingPage = PickupTrackingScreen(order: order);
              break;
            case OrderTypeOption.dineIn:
              trackingPage = DineInTrackingScreen(order: order);
              break;
          }
          Navigator.push(context, AppRoutes.feature(trackingPage));
        } else {
          Navigator.push(
            context,
            AppRoutes.feature(OrderDetailsScreen(order: order)),
          );
        }
        return;
      case NotificationCategory.promotions:
        _selectMainTabFromInnerFlow(context, 1);
        return;
      case NotificationCategory.restaurants:
        _selectMainTabFromInnerFlow(context, 0);
        return;
      case NotificationCategory.account:
        _selectMainTabFromInnerFlow(context, 4);
        return;
      case NotificationCategory.announcements:
        Navigator.pop(context);
        return;
    }
  }
}

class _NotificationDetailRow extends StatelessWidget {
  const _NotificationDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _NotificationColors.card(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: _NotificationColors.border(context)),
      ),
      child: Row(
        children: [
          Icon(icon, color: _NotificationColors.accent, size: 20),
          const SizedBox(width: 10),
          Text(
            '$label:',
            style: TextStyle(
              color: _NotificationColors.secondaryText(context),
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                color: _NotificationColors.primaryText(context),
                fontSize: 13,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NotificationEmptyState extends StatelessWidget {
  const _NotificationEmptyState({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 72, 20, 32),
      child: Column(
        children: [
          Container(
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: _NotificationColors.accent.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: _NotificationColors.accent,
              size: 38,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _NotificationColors.primaryText(context),
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: _NotificationColors.secondaryText(context),
              fontSize: 13,
              height: 1.4,
            ),
          ),
          if (title == 'You’re all caught up') ...[
            const SizedBox(height: 18),
            SizedBox(
              width: 220,
              child: PrimaryButton(
                label: 'Continue browsing',
                onPressed: () => _selectMainTabFromInnerFlow(context, 0),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _NotificationColors {
  static const Color accent = AppColors.primary;

  static Color background(BuildContext context) =>
      Theme.of(context).scaffoldBackgroundColor;

  static Color card(BuildContext context) => Theme.of(context).cardColor;

  static Color chip(BuildContext context) => AppColors.unselectedChip;

  static Color border(BuildContext context) => Theme.of(context).dividerColor;

  static Color primaryText(BuildContext context) =>
      Theme.of(context).colorScheme.onSurface;

  static Color secondaryText(BuildContext context) =>
      AppColors.secondaryTextColor;

  static Color mutedText(BuildContext context) => AppColors.mutedText;
}

String _notificationDateGroup(DateTime dateTime) {
  final now = DateTime.now();
  final date = DateTime(dateTime.year, dateTime.month, dateTime.day);
  final today = DateTime(now.year, now.month, now.day);
  if (date == today) return 'Today';
  if (date == today.subtract(const Duration(days: 1))) return 'Yesterday';
  return 'Earlier';
}

String _formatNotificationTime(BuildContext context, DateTime dateTime) {
  final now = DateTime.now();
  final elapsed = now.difference(dateTime);
  if (elapsed.inMinutes < 1) return 'Just now';
  if (elapsed.inHours < 1) return '${elapsed.inMinutes}m ago';
  if (elapsed.inHours < 24 && _notificationDateGroup(dateTime) == 'Today') {
    return '${elapsed.inHours}h ago';
  }
  if (_notificationDateGroup(dateTime) == 'Yesterday') {
    return 'Yesterday, ${_formatClock(context, dateTime)}';
  }
  return '${_shortMonth(dateTime.month)} ${dateTime.day}';
}

String _formatFullNotificationDate(DateTime dateTime) {
  return '${_shortMonth(dateTime.month)} ${dateTime.day}, ${dateTime.year} · '
      '${dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12}:'
      '${dateTime.minute.toString().padLeft(2, '0')} '
      '${dateTime.hour < 12 ? 'AM' : 'PM'}';
}

String _formatClock(BuildContext context, DateTime dateTime) {
  return MaterialLocalizations.of(
    context,
  ).formatTimeOfDay(TimeOfDay.fromDateTime(dateTime));
}

String _shortMonth(int month) {
  const months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return months[month - 1];
}
