import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yo_deliver_app/app/app.dart';

void main() {
  setUp(() {
    CartService.instance.clearCart();
  });

  group('Phase 8 — Orders Service & Calculations Unit Tests', () {
    test('Orders are empty until a checkout completes', () {
      final service = OrdersService();
      expect(service.allOrders, isEmpty);
      expect(service.currentOrder, isNull);

      final order = _addOrder(service);
      expect(service.allOrders, [order]);
      expect(service.activeOrders, [order]);
      expect(service.currentOrder, same(order));
    });

    test('Checkout and review services start without seeded data', () {
      expect(CheckoutService.instance.addresses, isEmpty);
      expect(CheckoutService.instance.selectedAddress, isNull);
      expect(ReviewsService.instance.restaurantReviews, isEmpty);
      expect(ReviewsService.instance.riderReviews, isEmpty);
    });

    test('Test 4 — Cancel Order with Reason', () {
      final service = OrdersService();
      final pickupOrd = _addOrder(
        service,
        orderType: OrderTypeOption.pickup,
        status: OrderStatus.readyForPickup,
      );
      service.cancelOrder(pickupOrd.id, 'Ordered by mistake');

      expect(pickupOrd.status, OrderStatus.cancelled);
      expect(pickupOrd.status.isCancelled, isTrue);
      expect(pickupOrd.cancellationReason, 'Ordered by mistake');
    });

    test('Test 5 — Complete Order for Dine-in and Delivery', () {
      final service = OrdersService();
      final dineInOrd = _addOrder(service, orderType: OrderTypeOption.dineIn);
      service.completeOrder(dineInOrd.id);
      expect(dineInOrd.status, OrderStatus.served);

      final delivOrd = _addOrder(service, orderType: OrderTypeOption.delivery);
      service.completeOrder(delivOrd.id);
      expect(delivOrd.status, OrderStatus.delivered);
    });

    test('Test 6 — Rate Order and Tip', () {
      final service = OrdersService();
      final ord = _addOrder(service);
      service.rateOrder(ord.id, food: 5, delivery: 4, tip: 50);

      expect(ord.foodRating, 5);
      expect(ord.deliveryRating, 4);
      expect(ord.tippedAmount, 50);
    });

    test('Test 7 — Reorder Items to Cart Service', () {
      final service = OrdersService();
      final cart = CartService.instance;
      final ord = _addOrder(service);

      final success = service.reorderToCart(ord);
      expect(success, isTrue);
      expect(cart.isNotEmpty, isTrue);
      expect(cart.itemCount, ord.itemCount);
      expect(cart.restaurant?.name, ord.restaurant.name);
    });
  });

  group('Phase 8 — Orders & Tracking Widget UI Tests (Screens 81–99)', () {
    testWidgets(
      'Screen 81 — Orders Home screen renders without test controls',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          const MaterialApp(home: OrdersHomeScreen(isGuest: true)),
        );
        await tester.pumpAndSettle();

        expect(find.text('My Orders'), findsOneWidget);
        expect(find.text('No Orders Yet'), findsOneWidget);
        expect(
          find.text(
            'Sign in to keep your order history synced across devices.',
          ),
          findsOneWidget,
        );
        expect(find.textContaining('Demo Mode'), findsNothing);
        expect(find.text('🧪 Test Mode'), findsNothing);
        expect(find.textContaining('Mock Test'), findsNothing);
        expect(find.textContaining('Screen 81'), findsNothing);
      },
    );

    testWidgets('Screen 82 & 83 — Active Orders and Order History screens', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: ActiveOrdersScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Active Orders'), findsOneWidget);
      expect(find.text('No Active Orders'), findsOneWidget);
      expect(find.text('View Order History'), findsNothing);

      await tester.pumpWidget(const MaterialApp(home: OrderHistoryScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Order History'), findsOneWidget);
      expect(find.textContaining('All Past'), findsOneWidget);
    });

    testWidgets('Screen 84 & 85 — Order Details and Status Timeline screens', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final order = _makeTrackedOrder(status: OrderStatus.preparing);

      await tester.pumpWidget(
        MaterialApp(home: OrderDetailsScreen(order: order)),
      );
      await tester.pumpAndSettle();

      expect(find.text(order.orderNumber), findsOneWidget);
      expect(find.text('Habesha Restaurant'), findsOneWidget);
      expect(find.text('View Timeline'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(home: OrderStatusTimelineScreen(order: order)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Order Timeline'), findsOneWidget);
      expect(find.text('Order Placed'), findsOneWidget);
      expect(find.text('Preparing Food'), findsWidgets);
    });

    testWidgets('Screen 86 & 87 — Live Tracking and Delivery Map screens', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final order = _makeTrackedOrder(status: OrderStatus.onTheWay);

      await tester.pumpWidget(
        MaterialApp(home: OrderTrackingScreen(order: order)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Live Tracking'), findsOneWidget);
      expect(find.text('Live Delivery Route'), findsOneWidget);
      expect(find.text('Your Delivery Partner'), findsOneWidget);
      expect(find.text('Abebe Kebede'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(home: DeliveryMapScreen(order: order)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Move Rider'), findsNothing);
      expect(find.text('Call Rider'), findsOneWidget);
    });

    testWidgets(
      'Screen 88 & 89 — Rider Details and Contact Rider chat screen',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final order = _makeTrackedOrder(status: OrderStatus.onTheWay);

        await tester.pumpWidget(
          MaterialApp(home: RiderDetailsScreen(order: order)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Rider Profile'), findsOneWidget);
        expect(find.text('Abebe Kebede'), findsOneWidget);
        expect(find.text('Vehicle & Equipment'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(home: ContactRiderScreen(order: order)),
        );
        await tester.pumpAndSettle();

        expect(find.text("I'm at the blue gate"), findsOneWidget);
      },
    );

    testWidgets(
      'Screen 90 & 91 — Contact Restaurant and Delivery PIN screens',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final order = _makeTrackedOrder(status: OrderStatus.onTheWay);

        await tester.pumpWidget(
          MaterialApp(home: ContactRestaurantScreen(order: order)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Contact Restaurant'), findsOneWidget);
        expect(find.text('Habesha Restaurant'), findsOneWidget);

        await tester.pumpWidget(
          MaterialApp(home: DeliveryPinScreen(order: order)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Your Secure Delivery PIN'), findsOneWidget);
        expect(find.text('Copy PIN'), findsOneWidget);
      },
    );

    testWidgets('Screen 92 & 93 — Pickup and Dine-in Tracking screens', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final pickupOrd = _makeTrackedOrder(
        orderType: OrderTypeOption.pickup,
        status: OrderStatus.readyForPickup,
      );
      await tester.pumpWidget(
        MaterialApp(home: PickupTrackingScreen(order: pickupOrd)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pickup Tracking'), findsOneWidget);
      expect(find.text('Pickup Order Code'), findsOneWidget);
      expect(find.text('I Have Arrived at Restaurant'), findsOneWidget);

      final dineInOrd = _makeTrackedOrder(
        orderType: OrderTypeOption.dineIn,
        status: OrderStatus.preparing,
      );
      await tester.pumpWidget(
        MaterialApp(home: DineInTrackingScreen(order: dineInOrd)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dine-in Tracking'), findsOneWidget);
      expect(find.text('Table Information'), findsOneWidget);
      expect(find.text('Call Waiter to Table'), findsOneWidget);
    });

    testWidgets('Screen 94, 95 & 96 — Cancellation flow screens', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final order = _makeTrackedOrder();

      await tester.pumpWidget(
        MaterialApp(home: CancelOrderScreen(order: order)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Are you sure you want to cancel?'), findsOneWidget);
      expect(find.text('Keep My Order'), findsOneWidget);
      expect(find.text('Continue to Cancellation'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(home: CancellationReasonScreen(order: order)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Changed my mind'), findsOneWidget);
      expect(find.text('Confirm Cancellation'), findsOneWidget);

      await tester.pumpWidget(
        MaterialApp(
          home: CancellationConfirmationScreen(
            order: order,
            reason: 'Changed my mind',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Order Cancelled'), findsOneWidget);
      expect(find.text('Browse Other Restaurants'), findsOneWidget);
    });

    testWidgets(
      'Screen 97, 98 & 99 — Order Completed, Reorder and Order Not Found',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final order = _makeTrackedOrder(status: OrderStatus.delivered);

        await tester.pumpWidget(
          MaterialApp(home: OrderCompletedScreen(order: order)),
        );
        await tester.pumpAndSettle();

        expect(find.text('Order Delivered! 🎉'), findsOneWidget);
        expect(find.text('Rate the Food'), findsOneWidget);
        expect(find.text('Submit Rating'), findsOneWidget);

        await tester.pumpWidget(MaterialApp(home: ReorderScreen(order: order)));
        await tester.pumpAndSettle();

        expect(find.text('Reorder Meal'), findsOneWidget);
        expect(find.text('Select Items to Add to Cart'), findsOneWidget);
        expect(find.text('Add Selected to Cart & Checkout'), findsOneWidget);

        await tester.pumpWidget(
          const MaterialApp(home: OrderNotFoundScreen(query: 'YO-99999')),
        );
        await tester.pumpAndSettle();

        expect(find.text('Order Not Found'), findsOneWidget);
        expect(find.text('Return to Orders Home'), findsOneWidget);
      },
    );
  });
}

int _fixtureSequence = 0;

TrackedOrder _addOrder(
  OrdersService service, {
  OrderTypeOption orderType = OrderTypeOption.delivery,
  OrderStatus status = OrderStatus.placed,
}) {
  final sequence = ++_fixtureSequence;
  final deliveryFee = orderType == OrderTypeOption.delivery ? 40 : 0;
  final mockOrder = MockOrder(
    orderNumber: 'YO-TEST-${sequence.toString().padLeft(5, '0')}',
    placedAt: DateTime(2026, 1, 1),
    restaurant: _testRestaurant,
    orderType: orderType,
    paymentMethod: orderType == OrderTypeOption.delivery
        ? PaymentMethod.cashOnDelivery
        : PaymentMethod.cashAtRestaurant,
    address: orderType == OrderTypeOption.delivery
        ? DeliveryAddress(
            id: 'test-address-$sequence',
            label: 'Home',
            recipientName: 'Test Customer',
            phone: '+251900000000',
            area: 'Hossana',
            street: 'Test Street',
          )
        : null,
    tableNumber: orderType == OrderTypeOption.dineIn ? 'Table 04' : null,
    pickupTime: orderType == OrderTypeOption.pickup ? 'Ready now' : null,
    items: [
      CartItem(
        id: 'test-item-$sequence',
        food: _testFood,
        restaurant: _testRestaurant,
        quantity: 1,
      ),
    ],
    subtotal: _testFood.price,
    deliveryFee: deliveryFee,
    serviceFee: 10,
    discount: 0,
    total: _testFood.price + deliveryFee + 10,
    paymentRef: 'TEST-$sequence',
  );
  service.addOrderFromCheckout(mockOrder);
  final order = service.allOrders.first;
  order.status = status;
  return order;
}

TrackedOrder _makeTrackedOrder({
  OrderTypeOption orderType = OrderTypeOption.delivery,
  OrderStatus status = OrderStatus.placed,
}) {
  return _addOrder(OrdersService(), orderType: orderType, status: status);
}

const _testRestaurant = PhaseRestaurant(
  name: 'Habesha Restaurant',
  cuisine: 'Ethiopian',
  rating: 4.8,
  reviews: 120,
  time: '20-30 min',
  fee: '40 ETB',
  distance: '1 km',
  image:
      'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600&fit=crop&auto=format',
);

const _testFood = MenuFood(
  name: 'Special Tibs',
  category: 'Main Dishes',
  description: 'Sautéed beef with onions and spices.',
  price: 350,
  image:
      'https://images.unsplash.com/photo-1544025162-d76694265947?w=600&fit=crop&auto=format',
);
