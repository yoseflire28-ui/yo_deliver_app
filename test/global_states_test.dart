import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yo_deliver_app/app/app.dart';

const _restaurant = PhaseRestaurant(
  name: 'Habesha Kitchen',
  cuisine: 'Traditional Ethiopian',
  rating: 4.8,
  reviews: 120,
  time: '20–30 min',
  fee: 'Free delivery',
  distance: '1 km',
  image: '',
);

void main() {
  test(
    'QR payload validation rejects malformed and mismatched restaurants',
    () {
      final valid = parseDineInQrPayload(
        'YODELIVER:Habesha-Kitchen:12-A',
        _restaurant,
      );
      final malformed = parseDineInQrPayload(
        'YODELIVER:HabeshaKitchen:12:extra',
        _restaurant,
      );
      final mismatch = parseDineInQrPayload(
        'YODELIVER:OtherRestaurant:12-A',
        _restaurant,
      );

      expect(valid.status, DineInQrStatus.valid);
      expect(valid.tableNumber, '12-A');
      expect(malformed.status, DineInQrStatus.invalid);
      expect(mismatch.status, DineInQrStatus.wrongRestaurant);
    },
  );

  testWidgets('offline recovery includes food imagery and working actions', (
    tester,
  ) async {
    var retryCount = 0;
    var continuedBrowsing = false;

    await tester.pumpWidget(
      MaterialApp(
        home: NoInternetView(
          onRetry: () async {
            retryCount++;
            return false;
          },
          onContinueBrowsing: () => continuedBrowsing = true,
        ),
      ),
    );

    expect(find.byType(FoodDishIllustration), findsOneWidget);
    expect(find.byIcon(Icons.wifi_off_rounded), findsOneWidget);

    await tester.tap(find.text('Retry connection'));
    await tester.pumpAndSettle();
    expect(retryCount, 1);

    await tester.tap(find.text('Continue browsing offline'));
    expect(continuedBrowsing, isTrue);
  });
}
