import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yo_deliver_app/app/app.dart';

void main() {
  test('orders start empty instead of loading fabricated demo records', () {
    final service = OwnerOrdersService.instance;
    expect(service.orders, isEmpty);
    expect(service.dashboard, isNull);
  });

  test('owner order status transition rules match the backend workflow', () {
    final service = OwnerOrdersService.instance;
    expect(
      service.canTransition(
        OwnerOrderStatus.pending,
        OwnerOrderStatus.accepted,
      ),
      isTrue,
    );
    expect(
      service.canTransition(
        OwnerOrderStatus.preparing,
        OwnerOrderStatus.accepted,
      ),
      isFalse,
    );
    expect(
      service.canTransition(
        OwnerOrderStatus.readyForPickup,
        OwnerOrderStatus.completed,
      ),
      isTrue,
    );
  });

  testWidgets('orders screen exposes date and status filters responsively', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MaterialApp(home: OwnerOrdersScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Filter by status'), findsOneWidget);
    expect(find.text('Date range'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
