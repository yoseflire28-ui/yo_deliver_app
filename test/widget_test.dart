import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:yo_deliver_app/app/app.dart';

void main() {
  test('brand theme uses the centralized palette', () {
    expect(
      [
        AppColors.primary,
        AppColors.buttonGradientStart,
        AppColors.buttonGradientEnd,
        AppColors.logoOrange,
        AppColors.logoAccent,
        AppColors.background,
        AppColors.cardSurface,
        AppColors.inputBackground,
        AppColors.unselectedChip,
        AppColors.border,
        AppColors.primaryTextColor,
        AppColors.secondaryTextColor,
        AppColors.mutedText,
        AppColors.rating,
      ],
      [
        const Color(0xFFE8470F),
        const Color(0xFFE8470F),
        const Color(0xFFD4380D),
        const Color(0xFFE8470F),
        const Color(0xFFD4380D),
        const Color(0xFF1A1A1A),
        const Color(0xFF1C1C1E),
        const Color(0xFF202020),
        const Color(0xFF262626),
        const Color(0xFF2E2E2E),
        const Color(0xFFFFFFFF),
        const Color(0xFFA3A3A3),
        const Color(0xFF7A7A7A),
        const Color(0xFFF5A623),
      ],
    );
    expect(AppTheme.light.scaffoldBackgroundColor, AppColors.background);
    expect(AppTheme.dark.cardColor, AppColors.cardSurface);
    expect(AppTheme.dark.colorScheme.primary, AppColors.primary);
    expect(AppTheme.dark.colorScheme.onSurface, AppColors.primaryTextColor);
    expect(
      AppTheme.dark.inputDecorationTheme.fillColor,
      AppColors.inputBackground,
    );
    expect(AppTheme.dark.dividerColor, AppColors.border);
  });

  testWidgets('primary button uses the brand gradient', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PrimaryButton(label: 'Continue', onPressed: () {}),
        ),
      ),
    );

    final decoration =
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byType(PrimaryButton),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;
    final gradient = decoration.gradient! as LinearGradient;
    expect(gradient.colors, [
      AppColors.buttonGradientStart,
      AppColors.buttonGradientEnd,
    ]);
  });

  testWidgets('YO Deliver starts on splash screen', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const YoDeliverApp());
    expect(find.text('YO Deliver'), findsOneWidget);
    expect(find.text('Delicious food. Delivered to you.'), findsOneWidget);
    await tester.pump(const Duration(milliseconds: 2300));
  });

  testWidgets('restaurant discovery shows all five customer tabs', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: MainShell(isGuest: true)));

    expect(find.text('Discover local favorites'), findsOneWidget);
    final navigation = find.byKey(const Key('main-navigation-bar'));
    expect(navigation, findsOneWidget);
    expect(
      ['Home', 'Offers', 'Orders', 'Cart', 'Profile']
          .map(
            (label) =>
                find.descendant(of: navigation, matching: find.text(label)),
          )
          .every((finder) => finder.evaluate().length == 1),
      isTrue,
    );
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('discovery displays each restaurant once in one vertical list', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: MainShell(isGuest: true)));
    for (final section in [
      'Recommended Restaurants',
      'Popular Restaurants',
      'Nearby Restaurants',
      'Top-Rated Restaurants',
      'Featured Restaurants',
      'See all',
    ]) {
      expect(find.text(section), findsNothing);
    }

    final scroll = find.byKey(
      const PageStorageKey<String>('restaurant-discovery-scroll'),
    );
    final seenRestaurants = <String>{};
    const restaurantNames = [
      'Habesha Kitchen',
      'Buna Bet',
      'Fresh Grill',
      'Abesha Traditional',
      'Eden Restaurant',
      'Family Restaurant',
      'Sheger Restaurant',
      'Hossana Burger House',
    ];

    for (var index = 0; index < 8; index++) {
      for (final name in restaurantNames) {
        if (find.text(name).evaluate().isNotEmpty) {
          seenRestaurants.add(name);
        }
      }
      await tester.drag(scroll, const Offset(0, -600));
      await tester.pumpAndSettle();
    }
    expect(seenRestaurants, containsAll(restaurantNames));

    await tester.ensureVisible(find.text('Eden Restaurant'));
    await tester.pumpAndSettle();
    final edenCard = find.byKey(
      const ValueKey('restaurant-card-Eden Restaurant'),
    );
    final favoriteButton = find.descendant(
      of: edenCard,
      matching: find.byTooltip('Add to favorites'),
    );
    await tester.tap(favoriteButton);
    await tester.pumpAndSettle();
    final removeFavoriteButton = find.descendant(
      of: edenCard,
      matching: find.byTooltip('Remove from favorites'),
    );
    expect(removeFavoriteButton, findsOneWidget);
    expect(find.byKey(const Key('main-navigation-bar')), findsOneWidget);
    expect(find.byKey(const Key('inner-navigation-bar')), findsNothing);
    await tester.tap(removeFavoriteButton);
    await tester.pumpAndSettle();
  });

  testWidgets('discovery filters and sorts the unified restaurant list', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: MainShell(isGuest: true)));
    await tester.tap(find.byIcon(Icons.tune_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Open now'));
    await tester.tap(find.text('Apply filters'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Recommended'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fastest Delivery'));
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(find.text('Fastest Delivery'), findsOneWidget);
    final scroll = find.byKey(
      const PageStorageKey<String>('restaurant-discovery-scroll'),
    );
    await tester.drag(scroll, const Offset(0, -4000));
    await tester.pumpAndSettle();
    expect(find.text('Hossana Burger House'), findsNothing);
  });

  testWidgets('restaurant browsing routes have no bottom navigation', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    const restaurant = PhaseRestaurant(
      name: 'Test Restaurant',
      cuisine: 'Local',
      rating: 4.8,
      reviews: 20,
      time: '20–30 min',
      fee: 'Free delivery',
      distance: '1 km',
      image: '',
    );
    const closedRestaurant = PhaseRestaurant(
      name: 'Closed Restaurant',
      cuisine: 'Local',
      rating: 4.5,
      reviews: 12,
      time: '20–30 min',
      fee: 'Free delivery',
      distance: '1 km',
      image: '',
      open: false,
    );
    final pages = <Widget>[
      const RestaurantSearchScreen(),
      const SearchResultsScreen(query: 'Habesha'),
      const AllRestaurantsScreen(),
      const PopularRestaurantsScreen(),
      const RecommendedRestaurantsScreen(),
      const NearbyRestaurantsScreen(),
      const TopRatedRestaurantsScreen(),
      const RecentlyViewedScreen(),
      const FavoriteRestaurantsScreen(),
      RestaurantListScreen(
        title: 'Search results',
        subtitle: 'Hossana',
        restaurants: const [restaurant],
      ),
      const SearchFilterScreen(),
      const RestaurantInformationScreen(restaurant),
      const RestaurantDetailsScreen(restaurant: restaurant),
      const RestaurantClosedScreen(restaurant: closedRestaurant),
    ];

    await tester.pumpWidget(const MaterialApp(home: MainShell(isGuest: true)));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    for (final page in pages) {
      unawaited(navigator.push(AppRoutes.feature(page)));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('main-navigation-bar')), findsNothing);
      expect(find.byKey(const Key('inner-navigation-bar')), findsNothing);
      final screenScaffold = tester.widget<Scaffold>(
        find.byType(Scaffold).last,
      );
      expect(
        screenScaffold.bottomNavigationBar,
        isNull,
        reason:
            '${page.runtimeType} should not reserve space for tab navigation',
      );

      navigator.pop();
      await tester.pumpAndSettle();
    }

    unawaited(navigator.push(AppRoutes.feature(const AllRestaurantsScreen())));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Filter'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('main-navigation-bar')), findsNothing);
    expect(find.byKey(const Key('inner-navigation-bar')), findsNothing);
    navigator.pop();
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('main-navigation-bar')), findsNothing);
    expect(find.byKey(const Key('inner-navigation-bar')), findsNothing);
  });

  testWidgets('menu flow keeps shared navigation and returns to selected tab', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: MainShell(isGuest: true)));

    const restaurant = PhaseRestaurant(
      name: 'Test Restaurant',
      cuisine: 'Local',
      rating: 4.8,
      reviews: 20,
      time: '20–30 min',
      fee: 'Free delivery',
      distance: '1 km',
      image: '',
    );
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    unawaited(
      navigator.push(
        AppRoutes.feature(const RestaurantHomeScreen(restaurant: restaurant)),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('main-navigation-bar')), findsNothing);
    expect(find.byKey(const Key('inner-navigation-bar')), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Offers'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('View All  →'), findsNothing);
    expect(find.text('View All'), findsNothing);
    expect(
      tester
          .widget<Icon>(
            find.descendant(
              of: find.byKey(const Key('inner-navigation-bar')),
              matching: find.byIcon(Icons.home_outlined),
            ),
          )
          .color,
      AppColors.ember,
    );
    expect(find.text('285 ETB'), findsOneWidget);
    expect(find.byTooltip('Add Special Beyaynet to cart'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('restaurant-home-food-menu')),
        matching: find.byType(GridView),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('restaurant-home-food-menu')),
        matching: find.byType(PageView),
      ),
      findsNothing,
    );

    final homeScrollFinder = find.byKey(
      const PageStorageKey<String>('restaurant-home-Test Restaurant'),
    );
    final observedNames = <String>{};
    for (var index = 0; index < 30; index++) {
      final visibleCards = find.descendant(
        of: homeScrollFinder,
        matching: find.byType(MenuFoodCard),
      );
      for (final element in visibleCards.evaluate()) {
        observedNames.add((element.widget as MenuFoodCard).food.name);
      }
      await tester.drag(homeScrollFinder, const Offset(0, -280));
      await tester.pumpAndSettle();
    }
    expect(observedNames.length, greaterThanOrEqualTo(30));
    expect(observedNames, contains('Kitfo'));
    expect(observedNames, contains('Doro Wot'));
    expect(observedNames, contains('Shiro'));
    expect(observedNames, contains('Awaze Tibs'));
    expect(observedNames, contains('Special Beyaynet'));
    expect(observedNames, contains('Firfir'));
    expect(observedNames, contains('Chechebsa'));
    expect(observedNames, contains('Gored Gored'));
    expect(observedNames, contains('Dulet'));
    expect(observedNames, contains('Bozena Shiro'));
    expect(observedNames, contains('Enkulal Firfir'));
    expect(observedNames, contains('Pasta'));
    expect(observedNames, contains('Margherita Pizza'));
    expect(observedNames, contains('Beef Burger'));
    expect(observedNames, contains('Fried Chicken'));
    expect(observedNames, contains('Chicken Sandwich'));
    expect(observedNames, contains('French Fries'));
    expect(observedNames, contains('Grilled Fish'));
    expect(observedNames, contains('Rice with Vegetables'));

    await tester.drag(homeScrollFinder, const Offset(0, 30000));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Special Beyaynet'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Special Beyaynet'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('inner-navigation-bar')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.byTooltip('Add Special Beyaynet to cart'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Add Special Beyaynet to cart'));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('inner-navigation-bar')), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('inner-navigation-bar')),
        matching: find.text('Offers'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Offers & Promotions'), findsOneWidget);
    expect(find.byKey(const Key('main-navigation-bar')), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('main-navigation-bar')),
        matching: find.text('Orders'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Sign in to keep your order history synced across devices.'),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('main-navigation-bar')),
        matching: find.text('Profile'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Sign in to access your profile and saved details.'),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(
        of: find.byKey(const Key('main-navigation-bar')),
        matching: find.text('Home'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('main-navigation-bar')), findsOneWidget);
  });

  testWidgets('Cart tab keeps shared cart data and updates its badge', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(CartService.instance.clearCart);

    CartService.instance.clearCart();
    expect(
      CartService.instance.addItem(
        CartItem(
          food: const MenuFood(
            name: 'Test Food',
            category: 'Meals',
            description: 'A test dish',
            price: 180,
            image: '',
          ),
          restaurant: const PhaseRestaurant(
            name: 'Test Restaurant',
            cuisine: 'Local',
            rating: 4.8,
            reviews: 20,
            time: '20–30 min',
            fee: 'Free delivery',
            distance: '1 km',
            image: '',
          ),
          quantity: 2,
        ),
      ),
      isTrue,
    );

    await tester.pumpWidget(const MaterialApp(home: MainShell(isGuest: true)));
    final navigation = find.byKey(const Key('main-navigation-bar'));
    expect(find.byKey(const Key('cart-tab-badge')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const Key('cart-tab-badge')),
        matching: find.text('2'),
      ),
      findsOneWidget,
    );

    await tester.tap(
      find.descendant(of: navigation, matching: find.text('Cart')),
    );
    await tester.pumpAndSettle();
    expect(find.text('My Cart'), findsOneWidget);
    expect(find.text('Test Food'), findsOneWidget);

    await tester.tap(
      find.descendant(of: navigation, matching: find.text('Home')),
    );
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(of: navigation, matching: find.text('Cart')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Test Food'), findsOneWidget);
    expect(find.byKey(const Key('main-navigation-bar')), findsOneWidget);
    expect(find.byKey(const Key('inner-navigation-bar')), findsNothing);
  });

  testWidgets('restaurant home preserves loading, closed, and guest states', (
    WidgetTester tester,
  ) async {
    const closedRestaurant = PhaseRestaurant(
      name: 'Habesha Kitchen',
      cuisine: 'Traditional Ethiopian',
      rating: 4.8,
      reviews: 238,
      time: '25–35 min',
      fee: '40 ETB',
      distance: '1 km',
      image: '',
      open: false,
    );
    await tester.pumpWidget(const MaterialApp(home: MainShell(isGuest: true)));
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));

    unawaited(
      navigator.push(
        AppRoutes.feature(
          const RestaurantHomeScreen(
            restaurant: closedRestaurant,
            isLoading: true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('restaurant-home-skeleton')), findsOneWidget);
    expect(find.byKey(const Key('inner-navigation-bar')), findsOneWidget);

    navigator.pop();
    await tester.pumpAndSettle();
    unawaited(
      navigator.push(
        AppRoutes.feature(
          const RestaurantHomeScreen(restaurant: closedRestaurant),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Currently closed'), findsOneWidget);
    expect(find.text('ETB 40 delivery'), findsOneWidget);
    await tester.tap(find.byTooltip('Add to favorites'));
    await tester.pumpAndSettle();
    expect(find.text('Save your favorite'), findsOneWidget);
  });
}
