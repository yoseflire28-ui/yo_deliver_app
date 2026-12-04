import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yo_deliver_app/app/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await ProfileService.instance.init();
    await NotificationsService.instance.init();
  });

  setUp(() async {
    await NotificationsService.instance.clearAll();
    await ProfileService.instance.updateNotifications(
      enabled: true,
      orderUpdates: true,
      deliveryNotifications: true,
      promotionsAndOffers: true,
      restaurantUpdates: true,
      paymentNotifications: true,
      accountSecurityAlerts: true,
      sound: true,
      vibration: true,
    );
  });

  test('notification read, delete, and clear actions update unread count', () async {
    final service = NotificationsService.instance;
    await service.addNotification(
      category: NotificationCategory.orders,
      title: 'Order received',
      message: 'Your order is being prepared.',
    );
    await service.addNotification(
      category: NotificationCategory.delivery,
      title: 'Rider assigned',
      message: 'Your rider is on the way.',
    );

    expect(service.unreadCount, 2);

    final firstId = service.notifications.first.id;
    await service.markAsRead(firstId);
    expect(service.unreadCount, 1);

    await service.delete(firstId);
    expect(service.notifications, hasLength(1));
    expect(service.unreadCount, 1);

    await service.markAllAsRead();
    expect(service.unreadCount, 0);

    await service.clearAll();
    expect(service.notifications, isEmpty);
  });

  test('global and category preferences prevent disabled notifications', () async {
    final service = NotificationsService.instance;
    await ProfileService.instance.updateNotifications(enabled: false);
    await service.addNotification(
      category: NotificationCategory.orders,
      title: 'Order received',
      message: 'Your order is being prepared.',
    );
    expect(service.notifications, isEmpty);

    await ProfileService.instance.updateNotifications(
      enabled: true,
      promotionsAndOffers: false,
    );
    await service.addNotification(
      category: NotificationCategory.promotions,
      title: 'New offer',
      message: 'An offer is available.',
    );
    expect(service.notifications, isEmpty);
  });

  test('notification preferences persist in local storage', () async {
    await ProfileService.instance.updateNotifications(
      enabled: false,
      paymentNotifications: false,
      sound: false,
      vibration: false,
    );
    final prefs = await SharedPreferences.getInstance();
    final saved = jsonDecode(
      prefs.getString('yo_profile_notification_settings')!,
    ) as Map<String, dynamic>;
    final restored = NotificationSettings.fromJson(saved);

    expect(restored.enabled, isFalse);
    expect(restored.paymentNotifications, isFalse);
    expect(restored.sound, isFalse);
    expect(restored.vibration, isFalse);
  });
}
