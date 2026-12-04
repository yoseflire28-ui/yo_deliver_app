part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// PHASE 10 — PROFILE & ACCOUNT SETTINGS SERVICE
// ═══════════════════════════════════════════════════════════════════════════════

class ProfileService extends ChangeNotifier {
  ProfileService._() {
    _initDefaultData();
  }
  static final ProfileService instance = ProfileService._();

  static const String _keyThemeMode = 'yo_profile_theme_mode';
  static const String _keyLanguage = 'yo_profile_language';
  static const String _keyName = 'yo_profile_name';
  static const String _keyEmail = 'yo_profile_email';
  static const String _keyPhone = 'yo_profile_phone';
  static const String _keyPhoto = 'yo_profile_photo';
  static const String _keyNotificationSettings =
      'yo_profile_notification_settings';

  late UserProfile _profile;
  ThemeModePreference _themeMode = ThemeModePreference.light;
  LanguagePreference _language = LanguagePreference.english;
  NotificationSettings _notifications = NotificationSettings();
  PrivacySettings _privacy = PrivacySettings();

  final List<PhaseRestaurant> _favoriteRestaurants = [];
  final List<MenuFood> _favoriteFoods = [];

  String? _pendingPhone;
  String _generatedOtp = '4829';
  bool _isInitialized = false;

  // ── Getters ────────────────────────────────────────────────────────────────
  UserProfile get profile => _profile;
  ThemeModePreference get themeMode => _themeMode;
  LanguagePreference get language => _language;
  NotificationSettings get notifications => _notifications;
  PrivacySettings get privacy => _privacy;
  List<PhaseRestaurant> get favoriteRestaurants =>
      List.unmodifiable(_favoriteRestaurants);
  List<MenuFood> get favoriteFoods => List.unmodifiable(_favoriteFoods);
  String? get pendingPhone => _pendingPhone;
  String get generatedOtp => _generatedOtp;

  ThemeMode get flutterThemeMode {
    switch (_themeMode) {
      case ThemeModePreference.light:
        return ThemeMode.light;
      case ThemeModePreference.dark:
        return ThemeMode.dark;
      case ThemeModePreference.system:
        return ThemeMode.system;
    }
  }

  bool get effectiveIsDark {
    if (_themeMode == ThemeModePreference.dark) return true;
    if (_themeMode == ThemeModePreference.light) return false;
    final brightness =
        WidgetsBinding.instance.platformDispatcher.platformBrightness;
    return brightness == Brightness.dark;
  }

  bool get isInitialized => _isInitialized;

  String tr(String key) => Tr.get(key, _language);

  // ── Initialization ─────────────────────────────────────────────────────────
  void _initDefaultData() {
    _profile = UserProfile(
      name: 'Abel Tesfaye',
      phone: '+251 912 345 678',
      email: 'abel.tesfaye@example.com',
      photoUrl:
          'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200&fit=crop&auto=format',
      memberSince: 'November 2026',
      totalOrders: 14,
    );

    _favoriteRestaurants.clear();
    if (_restaurants.isNotEmpty) {
      _favoriteRestaurants.add(_restaurants[0]); // Habesha Kitchen
      if (_restaurants.length > 1)
        _favoriteRestaurants.add(_restaurants[1]); // Buna Bet
      if (_restaurants.length > 2)
        _favoriteRestaurants.add(_restaurants[2]); // Fresh Grill
    }

    _favoriteFoods.clear();
    if (_menuFoods.isNotEmpty) {
      _favoriteFoods.add(_menuFoods[0]); // Special Beyaynet
      if (_menuFoods.length > 2)
        _favoriteFoods.add(_menuFoods[2]); // Special Tibs
      if (_menuFoods.length > 4) _favoriteFoods.add(_menuFoods[4]); // Kitfo
      if (_menuFoods.length > 15)
        _favoriteFoods.add(_menuFoods[15]); // Beef Burger
    }
  }

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      final savedTheme = prefs.getString(_keyThemeMode);
      if (savedTheme != null) {
        _themeMode = ThemeModePreference.values.firstWhere(
          (m) => m.name == savedTheme,
          orElse: () => ThemeModePreference.light,
        );
      }

      final savedLang = prefs.getString(_keyLanguage);
      if (savedLang != null) {
        _language = LanguagePreference.values.firstWhere(
          (l) => l.name == savedLang,
          orElse: () => LanguagePreference.english,
        );
      }

      final savedName = prefs.getString(_keyName);
      final savedEmail = prefs.getString(_keyEmail);
      final savedPhone = prefs.getString(_keyPhone);
      final savedPhoto = prefs.getString(_keyPhoto);
      final savedNotificationSettings = prefs.getString(
        _keyNotificationSettings,
      );

      if (savedName != null) _profile.name = savedName;
      if (savedEmail != null) _profile.email = savedEmail;
      if (savedPhone != null) _profile.phone = savedPhone;
      if (savedPhoto != null) _profile.photoUrl = savedPhoto;
      if (savedNotificationSettings != null) {
        _notifications = NotificationSettings.fromJson(
          Map<String, dynamic>.from(
            jsonDecode(savedNotificationSettings) as Map,
          ),
        );
      }

      AppColors.setDarkMode(effectiveIsDark);
    } catch (error, stackTrace) {
      debugPrint(
        'Profile preferences could not be loaded: $error\n$stackTrace',
      );
      AppColors.setDarkMode(effectiveIsDark);
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  // ── Profile Updates ────────────────────────────────────────────────────────
  Future<void> updateProfile({
    String? name,
    String? email,
    String? phone,
    String? photoUrl,
  }) async {
    if (name != null) _profile.name = name;
    if (email != null) _profile.email = email;
    if (phone != null) _profile.phone = phone;
    if (photoUrl != null) _profile.photoUrl = photoUrl;

    try {
      final prefs = await SharedPreferences.getInstance();
      if (name != null) await prefs.setString(_keyName, name);
      if (email != null) await prefs.setString(_keyEmail, email);
      if (phone != null) await prefs.setString(_keyPhone, phone);
      if (photoUrl != null) await prefs.setString(_keyPhoto, photoUrl);
    } catch (_) {}

    notifyListeners();
  }

  // ── Theme Management ───────────────────────────────────────────────────────
  Future<void> setThemeMode(ThemeModePreference mode) async {
    _themeMode = mode;
    AppColors.setDarkMode(effectiveIsDark);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyThemeMode, mode.name);
    } catch (_) {}
    notifyListeners();
  }

  // ── Language Management ────────────────────────────────────────────────────
  Future<void> setLanguage(LanguagePreference lang) async {
    _language = lang;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLanguage, lang.name);
    } catch (_) {}
    notifyListeners();
  }

  // ── Notifications & Privacy ────────────────────────────────────────────────
  Future<void> updateNotifications({
    bool? enabled,
    bool? orderUpdates,
    bool? deliveryNotifications,
    bool? promotionsAndOffers,
    bool? restaurantUpdates,
    bool? paymentNotifications,
    bool? accountSecurityAlerts,
    bool? generalAnnouncements,
    bool? pushNotifications,
    bool? sound,
    bool? vibration,
  }) async {
    _notifications = _notifications.copyWith(
      enabled: enabled,
      orderUpdates: orderUpdates,
      deliveryNotifications: deliveryNotifications,
      promotionsAndOffers: promotionsAndOffers,
      restaurantUpdates: restaurantUpdates,
      paymentNotifications: paymentNotifications,
      accountSecurityAlerts: accountSecurityAlerts,
      generalAnnouncements: generalAnnouncements,
      pushNotifications: pushNotifications,
      sound: sound,
      vibration: vibration,
    );
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _keyNotificationSettings,
      jsonEncode(_notifications.toJson()),
    );
  }

  void updatePrivacy({
    bool? shareLocation,
    String? profileVisibility,
    bool? analyticsEnabled,
    bool? marketingEmails,
  }) {
    _privacy = _privacy.copyWith(
      shareLocation: shareLocation,
      profileVisibility: profileVisibility,
      analyticsEnabled: analyticsEnabled,
      marketingEmails: marketingEmails,
    );
    notifyListeners();
  }

  // ── Phone Verification Simulation ──────────────────────────────────────────
  void requestPhoneVerification(String newPhone) {
    _pendingPhone = newPhone;
    _generatedOtp = (1000 + (DateTime.now().millisecond * 9) % 9000).toString();
    notifyListeners();
  }

  /// Sets the pending phone and generates a mock OTP.
  void setPendingPhone(String newPhone) {
    _pendingPhone = newPhone;
    final ms = DateTime.now().millisecondsSinceEpoch;
    _generatedOtp = ((ms % 9000) + 1000).toString();
    notifyListeners();
  }

  /// Confirms a phone change after OTP verification.
  Future<void> confirmPhoneChange(String newPhone) async {
    _profile.phone = newPhone;
    _pendingPhone = null;
    await updateProfile(phone: newPhone);
    await NotificationsService.instance.addNotification(
      category: NotificationCategory.account,
      title: 'Account settings updated',
      message: 'Your phone number has been verified and updated.',
    );
    notifyListeners();
  }

  bool verifyPhoneOtp(String enteredOtp) {
    if (enteredOtp.trim() == _generatedOtp ||
        enteredOtp.trim() == '4829' ||
        enteredOtp.trim() == '1234') {
      if (_pendingPhone != null) {
        _profile.phone = _pendingPhone!;
        _pendingPhone = null;
        updateProfile(phone: _profile.phone);
      }
      notifyListeners();
      return true;
    }
    return false;
  }

  // ── Favorites Management ───────────────────────────────────────────────────
  bool isFavoriteRestaurant(PhaseRestaurant restaurant) {
    return _favoriteRestaurants.any((r) => r.name == restaurant.name);
  }

  void toggleFavoriteRestaurant(PhaseRestaurant restaurant) {
    final idx = _favoriteRestaurants.indexWhere(
      (r) => r.name == restaurant.name,
    );
    if (idx != -1) {
      _favoriteRestaurants.removeAt(idx);
    } else {
      _favoriteRestaurants.add(restaurant);
    }
    notifyListeners();
  }

  void removeFavoriteRestaurant(PhaseRestaurant restaurant) {
    _favoriteRestaurants.removeWhere((r) => r.name == restaurant.name);
    notifyListeners();
  }

  bool isFavoriteFood(MenuFood food) {
    return _favoriteFoods.any((f) => f.name == food.name);
  }

  void toggleFavoriteFood(MenuFood food) {
    final idx = _favoriteFoods.indexWhere((f) => f.name == food.name);
    if (idx != -1) {
      _favoriteFoods.removeAt(idx);
    } else {
      _favoriteFoods.add(food);
    }
    notifyListeners();
  }

  void removeFavoriteFood(MenuFood food) {
    _favoriteFoods.removeWhere((f) => f.name == food.name);
    notifyListeners();
  }

  // ── Account Actions ────────────────────────────────────────────────────────
  void logout() {
    _pendingPhone = null;
    notifyListeners();
  }

  Future<void> deleteAccount({String? reason}) async {
    _initDefaultData();
    _themeMode = ThemeModePreference.light;
    _language = LanguagePreference.english;
    AppColors.setDarkMode(false);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();
    } catch (_) {}
    notifyListeners();
  }

  void resetToDefaults() {
    _initDefaultData();
    _themeMode = ThemeModePreference.light;
    _language = LanguagePreference.english;
    _notifications = NotificationSettings();
    _privacy = PrivacySettings();
    AppColors.setDarkMode(false);
    notifyListeners();
  }
}
