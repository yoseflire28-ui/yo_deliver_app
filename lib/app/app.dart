import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:internet_connection_checker_plus/internet_connection_checker_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import '../features/support/widgets/support_image.dart';
import '../shared/services/auth_api_service.dart';
import '../shared/services/owner_api_service.dart';
import '../shared/services/user_api_service.dart';

part '../features/app_states/global_states.dart';
part 'theme/app_colors.dart';
part 'theme/app_theme.dart';
part 'routes/route_names.dart';
part 'routes/app_routes.dart';
part '../shared/widgets/yo_logo.dart';
part '../shared/widgets/buttons.dart';
part '../shared/widgets/input_decoration.dart';
part '../shared/widgets/auth_header.dart';
part '../shared/widgets/info_widgets.dart';
part '../features/onboarding/screens/splash_screen.dart';
part '../features/onboarding/screens/welcome_screen.dart';
part '../features/location/screens/location_screen.dart';
part '../features/authentication/screens/sign_in_screen.dart';
part '../features/authentication/screens/create_account_screen.dart';
part '../features/authentication/screens/otp_screen.dart';
part '../features/authentication/screens/forgot_password_screen.dart';
part '../features/authentication/screens/reset_password_screen.dart';
part '../features/authentication/screens/password_reset_success_screen.dart';
part '../features/authentication/screens/account_setup_screen.dart';
part '../features/home/screens/main_shell.dart';
part '../features/home/screens/legacy_home_screens.dart';
part '../features/restaurants/models/phase_restaurant.dart';
part '../features/restaurants/screens/discovery_screen.dart';
part '../features/restaurants/screens/search_screens.dart';
part '../features/restaurants/screens/restaurant_list_screens.dart';
part '../features/restaurants/widgets/restaurant_cards.dart';
part '../features/restaurants/widgets/restaurant_filter_sheet.dart';
part '../features/restaurants/widgets/restaurant_sort_sheet.dart';
part '../features/restaurants/screens/restaurant_closed_screen.dart';
part '../features/restaurants/screens/restaurant_home_screen.dart';
part '../features/restaurants/screens/restaurant_information_screen.dart';
part '../features/menu/models/menu_food.dart';
part '../features/menu/services/cart_state.dart';
part '../features/menu/screens/restaurant_menu_screen.dart';
part '../features/menu/widgets/menu_food_card.dart';
part '../features/food_details/screens/food_details_screen.dart';
part '../features/food_details/widgets/quantity_button.dart';
part '../features/food_details/screens/food_customization_screen.dart';
part '../features/food_details/screens/food_reviews_screen.dart';
part '../features/menu/screens/menu_search_screen.dart';
part '../features/restaurant_details/screens/restaurant_details_screen.dart';
part '../features/restaurant_details/screens/restaurant_reviews_screen.dart';
part '../features/favorites/screens/restaurant_favorites_screen.dart';
part '../features/restaurant_details/screens/restaurant_offers_screen.dart';
part '../features/offers/models/promotion_offer.dart';
part '../features/offers/widgets/offer_widgets.dart';
part '../features/offers/screens/offers_home_screen.dart';
part '../features/offers/screens/featured_offers_screen.dart';
part '../features/offers/screens/restaurant_offers_screen.dart';
part '../features/offers/screens/food_discounts_screen.dart';
part '../features/offers/screens/offer_details_screen.dart';
part '../features/offers/screens/coupons_list_screen.dart';
part '../features/offers/screens/coupon_details_screen.dart';
part '../features/offers/screens/apply_coupon_screen.dart';
part '../features/offers/screens/my_coupons_screen.dart';
part '../features/offers/screens/expired_offers_screen.dart';
part '../features/offers/screens/promotion_history_screen.dart';
part '../features/order_type/models/order_type_models.dart';
part '../features/order_type/screens/choose_order_type_screen.dart';
part '../features/order_type/screens/delivery_information_screen.dart';
part '../features/order_type/screens/dine_in_qr_scanner_screen.dart';
part '../features/order_type/screens/dine_in_table_confirmation_screen.dart';
part '../features/order_type/screens/pickup_information_screen.dart';
part '../features/order_type/screens/order_type_confirmation_screen.dart';
part '../features/cart/models/cart_item.dart';
part '../features/cart/services/cart_service.dart';
part '../features/cart/widgets/cart_item_card.dart';
part '../features/cart/screens/cart_screen.dart';
part '../features/cart/screens/cart_item_details_screen.dart';
part '../features/cart/screens/edit_cart_item_screen.dart';
part '../features/cart/screens/remove_item_confirmation_screen.dart';
part '../features/cart/screens/empty_cart_screen.dart';
part '../features/cart/screens/restaurant_change_confirmation_screen.dart';
part '../features/cart/screens/cart_price_summary_screen.dart';
part '../features/cart/screens/order_instructions_screen.dart';
part '../features/checkout/models/checkout_models.dart';
part '../features/checkout/services/checkout_service.dart';
part '../features/checkout/widgets/checkout_widgets.dart';
part '../features/checkout/screens/checkout_screen.dart';
part '../features/checkout/screens/address_screens.dart';
part '../features/checkout/screens/address_map_screen.dart';
part '../features/checkout/screens/payment_screens.dart';
part '../features/checkout/screens/telebirr_screens.dart';
part '../features/checkout/screens/order_review_screen.dart';
part '../features/checkout/screens/order_success_screen.dart';
part '../features/orders/models/order_models.dart';
part '../features/orders/services/orders_service.dart';
part '../features/orders/widgets/orders_widgets.dart';
part '../features/orders/screens/orders_home_screen.dart';
part '../features/orders/screens/order_history_screens.dart';
part '../features/orders/screens/order_details_screens.dart';
part '../features/orders/screens/tracking_screens.dart';
part '../features/orders/screens/contact_and_pin_screens.dart';
part '../features/orders/screens/pickup_and_dine_in_screens.dart';
part '../features/orders/screens/cancellation_screens.dart';
part '../features/orders/screens/order_completion_and_reorder_screens.dart';
part '../features/reviews/models/review_models.dart';
part '../features/reviews/services/reviews_service.dart';
part '../features/reviews/widgets/review_widgets.dart';
part '../features/reviews/screens/rate_restaurant_screens.dart';
part '../features/reviews/screens/rate_rider_screens.dart';
part '../features/reviews/screens/review_success_screen.dart';
part '../features/reviews/screens/my_reviews_screen.dart';
part '../features/profile/models/profile_models.dart';
part '../features/profile/services/profile_service.dart';
part '../features/profile/widgets/profile_widgets.dart';
part '../features/profile/screens/profile_home_screen.dart';
part '../features/profile/screens/edit_profile_screen.dart';
part '../features/profile/screens/my_addresses_screen.dart';
part '../features/profile/screens/add_address_screen.dart';
part '../features/profile/screens/profile_edit_address_screen.dart';
part '../features/profile/screens/favorite_restaurants_screen.dart';
part '../features/profile/screens/favorite_foods_screen.dart';
part '../features/profile/screens/account_settings_screen.dart';
part '../features/profile/screens/change_password_screen.dart';
part '../features/profile/screens/change_phone_screen.dart';
part '../features/profile/screens/phone_verification_screen.dart';
part '../features/profile/screens/language_settings_screen.dart';
part '../features/profile/screens/notification_settings_screen.dart';
part '../features/profile/screens/privacy_settings_screen.dart';
part '../features/profile/screens/logout_confirmation_screen.dart';
part '../features/profile/screens/delete_account_screen.dart';
part '../features/profile/screens/delete_account_confirmation_screen.dart';
part '../features/notifications/models/notification_entry.dart';
part '../features/notifications/services/notification_store.dart';
part '../features/notifications/pages/notification_pages.dart';
part '../features/support/models/support_models.dart';
part '../features/support/services/support_service.dart';
part '../features/support/widgets/support_widgets.dart';
part '../features/support/screens/help_center.dart';
part '../features/support/screens/faq_screens.dart';
part '../features/support/screens/contact_support.dart';
part '../features/support/screens/complaint_screens.dart';
part '../features/support/screens/legal_screens.dart';
part '../features/owner/authentication/owner_authentication.dart';
part '../features/owner/menu/owner_menu.dart';
part '../features/owner/restaurant/owner_restaurant.dart';
part '../features/owner/tables/models/restaurant_table.dart';
part '../features/owner/tables/screens/owner_tables_screens.dart';
part '../features/owner/promotions/owner_promotions.dart';
part '../features/owner/reports/owner_reports.dart';
part '../features/owner/staff/owner_staff.dart';
part '../features/owner/settings/services/owner_settings_service.dart';
part '../features/owner/settings/screens/owner_settings_screens.dart';

class YoDeliverApp extends StatefulWidget {
  const YoDeliverApp({super.key});

  @override
  State<YoDeliverApp> createState() => _YoDeliverAppState();
}

class _YoDeliverAppState extends State<YoDeliverApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ProfileService.instance.addListener(_onProfileChanged);
    unawaited(_initializeServices());
  }

  Future<void> _initializeServices() async {
    await ProfileService.instance.init();
    await NotificationsService.instance.init();
    await SupportService.instance.init();
    await AppConnectivityService.instance.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ProfileService.instance.removeListener(_onProfileChanged);
    unawaited(AppConnectivityService.instance.stop());
    super.dispose();
  }

  @override
  void didChangePlatformBrightness() {
    if (ProfileService.instance.themeMode == ThemeModePreference.system) {
      AppColors.setDarkMode(ProfileService.instance.effectiveIsDark);
      setState(() {});
    }
  }

  void _onProfileChanged() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final profile = ProfileService.instance;

    return MaterialApp(
      title: 'YO Deliver',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: profile.flutterThemeMode,
      initialRoute: RouteNames.splash,
      onGenerateRoute: AppRoutes.generate,
      builder: (context, child) {
        final content = child ?? const SizedBox.shrink();
        if (AppStateConfiguration.maintenanceMode) {
          return const MaintenanceView();
        }
        return GlobalStateLayer(child: content);
      },
    );
  }
}
