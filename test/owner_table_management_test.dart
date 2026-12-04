import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:yo_deliver_app/app/app.dart';

void main() {
  group('Restaurant owner table management', () {
    final service = RestaurantTableService.instance;

    test('seed tables have unique local QR payloads in the requested format', () {
      final tables = service.tables;
      final tokens = tables.map((table) => table.qrToken).toSet();

      expect(tables, isNotEmpty);
      expect(tokens.length, tables.length);
      expect(
        service.qrPayload(tables.first),
        startsWith(
          'yodeliver://restaurant/${RestaurantTableService.restaurantId}/table/',
        ),
      );
      expect(service.qrPayload(tables.first), contains('?token='));
    });

    test('table number is unique and add/update/delete notify local state', () {
      var notifications = 0;
      void listener() => notifications++;
      service.addListener(listener);
      final startingLength = service.tables.length;

      service.add(
        number: 'TEST-900',
        capacity: 3,
        description: 'Test fixture',
        status: RestaurantTableStatus.available,
      );
      final added = service.tables.singleWhere(
        (table) => table.number == 'TEST-900',
      );

      expect(service.tables, hasLength(startingLength + 1));
      expect(service.isNumberAvailable('test-900'), isFalse);
      expect(
        () => service.add(
          number: 'test-900',
          capacity: 2,
          description: '',
          status: RestaurantTableStatus.available,
        ),
        throwsArgumentError,
      );

      service.update(
        added,
        number: 'TEST-901',
        capacity: 5,
        description: 'Updated fixture',
        status: RestaurantTableStatus.reserved,
      );
      expect(
        service.tables.singleWhere((table) => table.id == added.id).capacity,
        5,
      );
      service.delete(added.id);
      service.removeListener(listener);

      expect(service.tables, hasLength(startingLength));
      expect(notifications, 3);
    });

    test('regenerating a code changes its unique token and reactivates it', () {
      final table = service.tables.first;
      final oldToken = table.qrToken;
      service.setQrActive(table.id, false);

      final regenerated = service.regenerateQr(table.id);

      expect(regenerated.qrToken, isNot(oldToken));
      expect(regenerated.qrActive, isTrue);
      expect(
        service.tables.map((item) => item.qrToken).toSet().length,
        service.tables.length,
      );
    });

    testWidgets('table list opens a locally rendered QR preview', (
      WidgetTester tester,
    ) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const MaterialApp(home: OwnerTableListScreen()));
      await tester.pumpAndSettle();

      expect(find.text('Tables & QR Codes'), findsOneWidget);
      expect(find.text('Total'), findsOneWidget);
      await tester.tap(find.byTooltip('Manage QR code').first);
      await tester.pumpAndSettle();

      expect(find.text('Scan to View Menu'), findsOneWidget);
      expect(find.byType(QrImageView), findsOneWidget);
      expect(find.text('Open printable preview'), findsOneWidget);
    });
  });
}
