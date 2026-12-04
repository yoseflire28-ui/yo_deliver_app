part of '../../../../app/app.dart';

enum OwnerNotificationPreference {
  newOrders,
  acceptedOrders,
  cancelledOrders,
  waiterActivity,
  restaurantStatus,
  promotions,
}

extension OwnerNotificationPreferenceLabel on OwnerNotificationPreference {
  String get label => switch (this) {
    OwnerNotificationPreference.newOrders => 'New customer orders',
    OwnerNotificationPreference.acceptedOrders => 'Accepted orders',
    OwnerNotificationPreference.cancelledOrders => 'Cancelled orders',
    OwnerNotificationPreference.waiterActivity => 'Waiter activity',
    OwnerNotificationPreference.restaurantStatus => 'Restaurant status',
    OwnerNotificationPreference.promotions => 'Promotions',
  };
}

class OwnerAccountData {
  const OwnerAccountData({
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.phoneDigits,
  });

  final String firstName;
  final String lastName;
  final String email;
  final String phoneDigits;

  String get fullName => '$firstName $lastName';
  String get formattedPhone =>
      '+251 ${phoneDigits.substring(0, 3)} '
      '${phoneDigits.substring(3, 6)} ${phoneDigits.substring(6)}';

  OwnerAccountData copyWith({
    String? firstName,
    String? lastName,
    String? email,
    String? phoneDigits,
  }) => OwnerAccountData(
    firstName: firstName ?? this.firstName,
    lastName: lastName ?? this.lastName,
    email: email ?? this.email,
    phoneDigits: phoneDigits ?? this.phoneDigits,
  );
}

class OwnerSettingsService extends ChangeNotifier {
  OwnerSettingsService._();

  static final instance = OwnerSettingsService._();

  bool _ownerSessionActive = false;
  bool _isDemoSession = false;
  OwnerAccountData _account = const OwnerAccountData(
    firstName: 'Demo',
    lastName: 'Owner',
    email: 'owner@yodeliver.example',
    phoneDigits: '911000000',
  );
  final Map<OwnerNotificationPreference, bool> _notifications = {
    for (final preference in OwnerNotificationPreference.values)
      preference: true,
  };

  bool get ownerSessionActive => _ownerSessionActive;
  bool get isDemoSession => _isDemoSession;
  OwnerAccountData get account => _account;
  Map<OwnerNotificationPreference, bool> get notificationPreferences =>
      Map.unmodifiable(_notifications);

  void startDemoSession() {
    _ownerSessionActive = true;
    _isDemoSession = true;
    notifyListeners();
  }

  void startAuthenticatedSession({
    required String fullName,
    required String phone,
    String? email,
  }) {
    final nameParts = fullName.trim().split(RegExp(r'\s+'));
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    final phoneDigits = digits.startsWith('251') ? digits.substring(3) : digits;
    if (nameParts.isEmpty || phoneDigits.length != 9) {
      throw const FormatException('The owner profile is incomplete.');
    }
    _account = OwnerAccountData(
      firstName: nameParts.first,
      lastName: nameParts.skip(1).join(' '),
      email: email ?? '',
      phoneDigits: phoneDigits,
    );
    _ownerSessionActive = true;
    _isDemoSession = false;
    notifyListeners();
  }

  void endDemoSession() {
    _ownerSessionActive = false;
    _isDemoSession = false;
    notifyListeners();
  }

  void updateAccount({
    required String firstName,
    required String lastName,
    required String email,
    required String phoneDigits,
  }) {
    _account = _account.copyWith(
      firstName: firstName.trim(),
      lastName: lastName.trim(),
      email: email.trim(),
      phoneDigits: phoneDigits.trim(),
    );
    notifyListeners();
  }

  bool isNotificationEnabled(OwnerNotificationPreference preference) =>
      _notifications[preference] ?? false;

  bool get allNotificationsEnabled =>
      _notifications.values.every((enabled) => enabled);

  void setNotification(OwnerNotificationPreference preference, bool enabled) {
    _notifications[preference] = enabled;
    notifyListeners();
  }

  void setAllNotifications(bool enabled) {
    _notifications.updateAll((_, _) => enabled);
    notifyListeners();
  }
}
