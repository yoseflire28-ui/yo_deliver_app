import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yo_deliver_app/app/app.dart';

void main() {
  test('order statuses only move through valid local transitions', () {
    final service = OwnerOrdersService.instance;
    final pending = service.orderById('YD-2051')!;

    service.updateStatus(pending.id, OwnerOrderStatus.accepted);
    expect(service.orderById(pending.id)?.status, OwnerOrderStatus.accepted);
    expect(
      () => service.updateStatus(pending.id, OwnerOrderStatus.pending),
      throwsStateError,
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
