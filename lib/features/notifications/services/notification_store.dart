part of '../../../app/app.dart';

class NotificationsService extends ChangeNotifier {
  NotificationsService._();

  static final NotificationsService instance = NotificationsService._();
  static const String _storageKey = 'yo_notifications_v1';

  final List<AppNotification> _notifications = [];
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;

  List<AppNotification> get notifications {
    final sorted = List<AppNotification>.from(_notifications)
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return List.unmodifiable(sorted);
  }

  int get unreadCount => _notifications.where((item) => !item.isRead).length;

  AppNotification? findById(String id) {
    for (final item in _notifications) {
      if (item.id == id) return item;
    }
    return null;
  }

  Future<void> init() async {
    if (_isInitialized) return;
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_storageKey);
    if (saved != null) {
      final decoded = jsonDecode(saved);
      if (decoded is List) {
        _notifications
          ..clear()
          ..addAll(
            decoded.map(
              (entry) => AppNotification.fromJson(
                Map<String, dynamic>.from(entry as Map),
              ),
            ),
          );
      }
    }
    _isInitialized = true;
    notifyListeners();
  }

  Future<void> addNotification({
    required NotificationCategory category,
    required String title,
    required String message,
    String? relatedOrderId,
    String? relatedOrderNumber,
    String? restaurantName,
  }) async {
    if (!_isInitialized) await init();
    if (!_isEnabledFor(category)) return;

    final entry = AppNotification(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      category: category,
      title: title,
      preview: message,
      message: message,
      createdAt: DateTime.now(),
      relatedOrderId: relatedOrderId,
      relatedOrderNumber: relatedOrderNumber,
      restaurantName: restaurantName,
    );
    _notifications.insert(0, entry);
    notifyListeners();
    await _persist();
  }

  Future<void> markAsRead(String id) async {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
    await _persist();
  }

  Future<void> markAllAsRead() async {
    if (unreadCount == 0) return;
    for (var index = 0; index < _notifications.length; index++) {
      _notifications[index] = _notifications[index].copyWith(isRead: true);
    }
    notifyListeners();
    await _persist();
  }

  Future<void> delete(String id) async {
    final index = _notifications.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _notifications.removeAt(index);
    notifyListeners();
    await _persist();
  }

  Future<void> clearAll() async {
    if (_notifications.isEmpty) return;
    _notifications.clear();
    notifyListeners();
    await _persist();
  }

  bool _isEnabledFor(NotificationCategory category) {
    final settings = ProfileService.instance.notifications;
    if (!settings.enabled) return false;
    switch (category) {
      case NotificationCategory.orders:
        return settings.orderUpdates;
      case NotificationCategory.delivery:
        return settings.deliveryNotifications;
      case NotificationCategory.promotions:
        return settings.promotionsAndOffers;
      case NotificationCategory.restaurants:
        return settings.restaurantUpdates;
      case NotificationCategory.payments:
        return settings.paymentNotifications;
      case NotificationCategory.account:
        return settings.accountSecurityAlerts;
      case NotificationCategory.announcements:
        return settings.generalAnnouncements && settings.pushNotifications;
    }
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(
      _notifications.map((item) => item.toJson()).toList(),
    );
    await prefs.setString(_storageKey, encoded);
  }
}
