import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yo_deliver_app/app/app.dart';

const _testRestaurant = PhaseRestaurant(
  name: 'Habesha Restaurant',
  cuisine: 'Traditional Ethiopian',
  rating: 4.9,
  reviews: 482,
  time: '20–30 min',
  fee: '40 ETB',
  distance: '1.2 km',
  image: '',
);

const _alternateTestRestaurant = PhaseRestaurant(
  name: 'Pizza House',
  cuisine: 'Italian & Pizza',
  rating: 4.6,
  reviews: 210,
  time: '25–35 min',
  fee: '35 ETB',
  distance: '2.5 km',
  image: '',
);

void _loadTestCart() {
  final cart = CartService.instance;
  cart.clearCart();
  cart.setOrderType(OrderTypeOption.delivery);
  for (final item in [
    CartItem(
      food: const MenuFood(
        name: 'Special Tibs',
        category: 'Main Dishes',
        description:
            'Tender sautéed beef with onions, peppers and Ethiopian spices.',
        price: 350,
        image: '',
      ),
      restaurant: _testRestaurant,
    ),
    CartItem(
      food: const MenuFood(
        name: 'Kitfo',
        category: 'Main Dishes',
        description: 'Finely minced beef tartare seasoned with mitmita.',
        price: 420,
        image: '',
      ),
      restaurant: _testRestaurant,
      quantity: 2,
    ),
    CartItem(
      food: const MenuFood(
        name: 'Doro Wot',
        category: 'Main Dishes',
        description: 'Slow-cooked chicken in berbere gravy.',
        price: 280,
        image: '',
      ),
      restaurant: _testRestaurant,
    ),
    CartItem(
      food: const MenuFood(
        name: 'Shiro',
        category: 'Ethiopian Food',
        description: 'Spiced chickpea stew.',
        price: 180,
        image: '',
      ),
      restaurant: _testRestaurant,
    ),
    CartItem(
      food: const MenuFood(
        name: 'Fresh Juice',
        category: 'Drinks',
        description: 'Fresh tropical juice.',
        price: 120,
        image: '',
      ),
      restaurant: _testRestaurant,
      quantity: 2,
    ),
  ]) {
    cart.addItem(item);
  }
}

void main() {
  setUp(() {
    CartService.instance.clearCart();
  });

  group('Phase 6 — Cart Service & Calculations Unit Tests', () {
    test('Test 1 — Normal Cart with 5 demo items', () {
      final cart = CartService.instance;
      _loadTestCart();

      expect(cart.items.length, 5);
      expect(cart.restaurant?.name, 'Habesha Restaurant');

      // 1x Special Tibs (350) = 350
      // 2x Kitfo (420) = 840
      // 1x Doro Wot (280) = 280
      // 1x Shiro (180) = 180
      // 2x Fresh Juice (120) = 240
      // Subtotal = 350 + 840 + 280 + 180 + 240 = 1890
      expect(cart.subtotal, 1890);
      expect(cart.deliveryFee, 40);
      expect(cart.serviceFee, 10);
      expect(cart.total, 1890 + 40 + 10); // 1940 ETB
    });

    test('Test 2 — Quantity Change (Kitfo 2 -> 3)', () {
      final cart = CartService.instance;
      _loadTestCart();
      final kitfo = cart.items.firstWhere((i) => i.food.name == 'Kitfo');

      cart.increaseQty(kitfo.id);
      expect(kitfo.quantity, 3);
      expect(kitfo.lineTotal, 3 * 420); // 1260
      expect(cart.subtotal, 1890 + 420); // 2310
      expect(cart.total, 2310 + 40 + 10); // 2360 ETB
    });

    test('Test 3 — Edit Item customization', () {
      final cart = CartService.instance;
      _loadTestCart();
      final tibs = cart.items.firstWhere((i) => i.food.name == 'Special Tibs');

      // Change size to Large (+50 ETB) and extra injera (+30 ETB)
      cart.updateItem(
        tibs.id,
        tibs.copyWith(size: 'Large', extraInjera: true, spiceLevel: 'Spicy'),
      );

      final updated = cart.items.firstWhere((i) => i.id == tibs.id);
      expect(updated.unitPrice, 350 + 50 + 30); // 430 ETB
      expect(updated.lineTotal, 430);
    });

    test('Test 4 — Remove Item (Doro Wot)', () {
      final cart = CartService.instance;
      _loadTestCart();
      final doro = cart.items.firstWhere((i) => i.food.name == 'Doro Wot');

      cart.removeItem(doro.id);
      expect(cart.items.any((i) => i.food.name == 'Doro Wot'), isFalse);
      expect(cart.subtotal, 1890 - 280); // 1610 ETB
      expect(cart.total, 1610 + 40 + 10); // 1660 ETB
    });

    test('Test 5 — Empty Cart', () {
      final cart = CartService.instance;
      _loadTestCart();
      expect(cart.isEmpty, isFalse);

      cart.clearCart();
      expect(cart.isEmpty, isTrue);
      expect(cart.total, 0);
      expect(cart.deliveryFee, 0);
      expect(cart.serviceFee, 0);
    });

    test('Test 6 — Restaurant Switching Restriction', () {
      final cart = CartService.instance;
      _loadTestCart();

      // Try adding item from Pizza House
      final pizzaItem = CartItem(
        food: const MenuFood(
          name: 'Special Pizza',
          category: 'Pizza',
          description: 'Cheese pizza',
          price: 350,
          image: '',
        ),
        restaurant: _alternateTestRestaurant,
        quantity: 1,
      );

      final added = cart.addItem(pizzaItem);
      expect(
        added,
        isFalse,
      ); // rejected because cart already has Habesha Restaurant items

      // Clear & switch
      cart.clearAndAdd(pizzaItem);
      expect(cart.items.length, 1);
      expect(cart.restaurant?.name, 'Pizza House');
      expect(cart.subtotal, 350);
    });

    test('Test 7 — Order Instructions', () {
      final cart = CartService.instance;
      _loadTestCart();

      cart.setOrderInstructions('Less spicy, please.');
      expect(cart.orderInstructions, 'Less spicy, please.');
    });

    test('Test 8 — Discounts (YO100 & FREESHIP)', () {
      final cart = CartService.instance;
      _loadTestCart();

      // Apply YO100
      final err = cart.applyCoupon('YO100');
      expect(err, isNull);
      expect(cart.couponDiscount, 100);
      expect(cart.discount, 100);
      expect(cart.total, 1890 + 40 + 10 - 100); // 1840 ETB

      // Apply FREESHIP
      cart.applyCoupon('FREESHIP');
      expect(cart.freeDelivery, isTrue);
      expect(cart.deliveryFee, 0);
      expect(cart.total, 1890 + 0 + 10); // 1900 ETB
    });

    test('Dine-in and Pickup have no delivery fee', () {
      final cart = CartService.instance;
      _loadTestCart();

      cart.setOrderType(OrderTypeOption.dineIn);
      expect(cart.deliveryFee, 0);
      expect(cart.total, 1890 + 0 + 10);

      cart.setOrderType(OrderTypeOption.pickup);
      expect(cart.deliveryFee, 0);
      expect(cart.total, 1890 + 0 + 10);
    });
  });

  group('Phase 6 — Cart Widget UI Tests', () {
    testWidgets('Screen 62 — Empty Cart screen displays correctly', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: CartScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Your Cart is Empty'), findsOneWidget);
      expect(find.text('Browse Restaurants'), findsOneWidget);
      expect(find.text('Load Demo Cart (5 Items)'), findsNothing);
    });

    testWidgets(
      'Screen 58 — Cart screen with items and no developer controls',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        _loadTestCart();

        await tester.pumpWidget(const MaterialApp(home: CartScreen()));
        await tester.pumpAndSettle();

        expect(find.text('My Cart'), findsOneWidget);
        expect(find.text('Habesha Restaurant'), findsOneWidget);
        expect(find.text('Special Tibs'), findsOneWidget);
        expect(find.text('Kitfo'), findsOneWidget);

        expect(find.text('🧪 Test Mode'), findsNothing);
        expect(find.textContaining('Mock Test'), findsNothing);
      },
    );

    testWidgets('Screen 59 & 60 — Item Details and Edit Screen', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _loadTestCart();
      final tibs = CartService.instance.items.firstWhere(
        (i) => i.food.name == 'Special Tibs',
      );

      await tester.pumpWidget(
        MaterialApp(home: CartItemDetailsScreen(item: tibs)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cart Item Details'), findsOneWidget);
      expect(find.text('Special Tibs'), findsOneWidget);
      expect(find.text('Portion / Size'), findsOneWidget);
      expect(find.text('Edit Item'), findsOneWidget);
      expect(find.text('Remove'), findsOneWidget);
    });

    testWidgets('Screen 64 — Cart Price Summary Screen', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      _loadTestCart();

      await tester.pumpWidget(
        const MaterialApp(home: CartPriceSummaryScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Price Breakdown'), findsOneWidget);
      expect(find.text('Itemized Breakdown'), findsOneWidget);

      await tester.ensureVisible(find.text('Grand Total'));
      await tester.pumpAndSettle();
      expect(find.text('Grand Total'), findsOneWidget);
      expect(find.text('Back to Cart'), findsOneWidget);
    });

    testWidgets('Screen 65 — Order Instructions Screen', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: OrderInstructionsScreen()),
      );
      await tester.pumpAndSettle();

      expect(find.text('Order Instructions'), findsOneWidget);
      expect(find.text('Less spicy'), findsOneWidget);
      expect(find.text('No onions'), findsOneWidget);
      expect(find.text('Save Instructions'), findsOneWidget);

      await tester.tap(find.text('Less spicy'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save Instructions'));
      await tester.pumpAndSettle();

      expect(CartService.instance.orderInstructions, 'Less spicy');
    });

    testWidgets('Sign-in screen has no developer shortcuts', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(const MaterialApp(home: SignInScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Sign In'), findsOneWidget);
      expect(find.textContaining('Mock'), findsNothing);
      expect(find.byIcon(Icons.science_rounded), findsNothing);
    });
  });
}
