part of '../../../app/app.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// PHASE 10 — PROFILE & ACCOUNT SETTINGS MODELS
// ═══════════════════════════════════════════════════════════════════════════════

enum ThemeModePreference {
  light('Light Mode', 'Clean and warm palette designed for daylight use', Icons.light_mode_rounded),
  dark('Dark Mode', 'Rich dark background (#121212) with orange accents', Icons.dark_mode_rounded),
  system('System Default', 'Matches your device operating system theme setting', Icons.settings_brightness_rounded);

  const ThemeModePreference(this.title, this.description, this.icon);
  final String title;
  final String description;
  final IconData icon;
}

enum LanguagePreference {
  english('English', 'English (US)', 'EN'),
  amharic('Amharic', 'አማርኛ (ኢትዮጵያ)', 'አማ');

  const LanguagePreference(this.title, this.nativeName, this.code);
  final String title;
  final String nativeName;
  final String code;
}

class UserProfile {
  UserProfile({
    required this.name,
    required this.phone,
    required this.email,
    required this.photoUrl,
    this.memberSince = 'November 2026',
    this.totalOrders = 14,
  });

  String name;
  String phone;
  String email;
  String photoUrl;
  final String memberSince;
  final int totalOrders;

  UserProfile copyWith({
    String? name,
    String? phone,
    String? email,
    String? photoUrl,
    String? memberSince,
    int? totalOrders,
  }) {
    return UserProfile(
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      photoUrl: photoUrl ?? this.photoUrl,
      memberSince: memberSince ?? this.memberSince,
      totalOrders: totalOrders ?? this.totalOrders,
    );
  }

  static const List<String> presetAvatars = [
    'https://images.unsplash.com/photo-1535713875002-d1d0cf377fde?w=200&fit=crop&auto=format',
    'https://images.unsplash.com/photo-1570295999919-56ceb5ecca61?w=200&fit=crop&auto=format',
    'https://images.unsplash.com/photo-1494790108377-be9c29b29330?w=200&fit=crop&auto=format',
    'https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?w=200&fit=crop&auto=format',
    'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200&fit=crop&auto=format',
  ];
}

class NotificationSettings {
  NotificationSettings({
    this.enabled = true,
    this.orderUpdates = true,
    this.deliveryNotifications = true,
    this.promotionsAndOffers = true,
    this.restaurantUpdates = false,
    this.paymentNotifications = true,
    this.accountSecurityAlerts = true,
    this.generalAnnouncements = true,
    this.pushNotifications = true,
    this.sound = true,
    this.vibration = true,
  });

  bool enabled;
  bool orderUpdates;
  bool deliveryNotifications;
  bool promotionsAndOffers;
  bool restaurantUpdates;
  bool paymentNotifications;
  bool accountSecurityAlerts;
  bool generalAnnouncements;
  bool pushNotifications;
  bool sound;
  bool vibration;

  NotificationSettings copyWith({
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
  }) {
    return NotificationSettings(
      enabled: enabled ?? this.enabled,
      orderUpdates: orderUpdates ?? this.orderUpdates,
      deliveryNotifications: deliveryNotifications ?? this.deliveryNotifications,
      promotionsAndOffers: promotionsAndOffers ?? this.promotionsAndOffers,
      restaurantUpdates: restaurantUpdates ?? this.restaurantUpdates,
      paymentNotifications: paymentNotifications ?? this.paymentNotifications,
      accountSecurityAlerts: accountSecurityAlerts ?? this.accountSecurityAlerts,
      generalAnnouncements: generalAnnouncements ?? this.generalAnnouncements,
      pushNotifications: pushNotifications ?? this.pushNotifications,
      sound: sound ?? this.sound,
      vibration: vibration ?? this.vibration,
    );
  }

  Map<String, bool> toJson() => {
    'enabled': enabled,
    'orderUpdates': orderUpdates,
    'deliveryNotifications': deliveryNotifications,
    'promotionsAndOffers': promotionsAndOffers,
    'restaurantUpdates': restaurantUpdates,
    'paymentNotifications': paymentNotifications,
    'accountSecurityAlerts': accountSecurityAlerts,
    'generalAnnouncements': generalAnnouncements,
    'pushNotifications': pushNotifications,
    'sound': sound,
    'vibration': vibration,
  };

  factory NotificationSettings.fromJson(Map<String, dynamic> json) {
    return NotificationSettings(
      enabled: json['enabled'] as bool? ?? true,
      orderUpdates: json['orderUpdates'] as bool? ?? true,
      deliveryNotifications: json['deliveryNotifications'] as bool? ?? true,
      promotionsAndOffers: json['promotionsAndOffers'] as bool? ?? true,
      restaurantUpdates: json['restaurantUpdates'] as bool? ?? false,
      paymentNotifications: json['paymentNotifications'] as bool? ?? true,
      accountSecurityAlerts: json['accountSecurityAlerts'] as bool? ?? true,
      generalAnnouncements: json['generalAnnouncements'] as bool? ?? true,
      pushNotifications: json['pushNotifications'] as bool? ?? true,
      sound: json['sound'] as bool? ?? true,
      vibration: json['vibration'] as bool? ?? true,
    );
  }
}

class PrivacySettings {
  PrivacySettings({
    this.shareLocation = true,
    this.profileVisibility = 'Public',
    this.analyticsEnabled = true,
    this.marketingEmails = false,
  });

  bool shareLocation;
  String profileVisibility; // 'Public', 'Registered Users Only', 'Private'
  bool analyticsEnabled;
  bool marketingEmails;

  PrivacySettings copyWith({
    bool? shareLocation,
    String? profileVisibility,
    bool? analyticsEnabled,
    bool? marketingEmails,
  }) {
    return PrivacySettings(
      shareLocation: shareLocation ?? this.shareLocation,
      profileVisibility: profileVisibility ?? this.profileVisibility,
      analyticsEnabled: analyticsEnabled ?? this.analyticsEnabled,
      marketingEmails: marketingEmails ?? this.marketingEmails,
    );
  }
}

class Tr {
  static final Map<String, Map<String, String>> _strings = {
    'profile': {'en': 'Profile', 'am': 'መገለጫ'},
    'edit_profile': {'en': 'Edit Profile', 'am': 'መገለጫ አርትዕ'},
    'my_addresses': {'en': 'My Addresses', 'am': 'የእኔ አድራሻዎች'},
    'fav_restaurants': {'en': 'Favorite Restaurants', 'am': 'ተወዳጅ ሬስቶራንቶች'},
    'fav_foods': {'en': 'Favorite Foods', 'am': 'ተወዳጅ ምግቦች'},
    'my_reviews': {'en': 'My Reviews & Ratings', 'am': 'የእኔ ግምገማዎችና ደረጃዎች'},
    'order_history': {'en': 'Order History', 'am': 'የትዕዛዝ ታሪክ'},
    'account_settings': {'en': 'Account Settings', 'am': 'የመለያ ቅንብሮች'},
    'dark_mode': {'en': 'Dark Mode', 'am': 'ጨለማ ሁነታ'},
    'light_mode': {'en': 'Light Mode', 'am': 'ብርሃን ሁነታ'},
    'system_default': {'en': 'System Default', 'am': 'የስርዓት ነባሪ'},
    'language': {'en': 'Language', 'am': 'ቋንቋ'},
    'notifications': {'en': 'Notifications', 'am': 'ማሳወቂያዎች'},
    'privacy': {'en': 'Privacy Settings', 'am': 'የግላዊነት ቅንብሮች'},
    'change_password': {'en': 'Change Password', 'am': 'የይለፍ ቃል ቀይር'},
    'change_phone': {'en': 'Change Phone Number', 'am': 'ስልክ ቁጥር ቀይር'},
    'logout': {'en': 'Log Out', 'am': 'ውጣ'},
    'delete_account': {'en': 'Delete Account', 'am': 'መለያ ሰርዝ'},
    'save_changes': {'en': 'Save Changes', 'am': 'ለውጦችን አስቀምጥ'},
    'cancel': {'en': 'Cancel', 'am': 'ይቅር'},
    'add_address': {'en': 'Add Address', 'am': 'አድራሻ ጨምር'},
    'saved_addresses': {'en': 'Saved Addresses', 'am': 'የተቀመጡ አድራሻዎች'},
  };

  static String get(String key, LanguagePreference lang) {
    final entry = _strings[key];
    if (entry == null) return key;
    final code = lang == LanguagePreference.amharic ? 'am' : 'en';
    return entry[code] ?? entry['en'] ?? key;
  }
}
