import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yo_deliver_app/app/app.dart';

void main() {
  final service = OwnerSettingsService.instance;

  setUp(() {
    service.startDemoSession();
    service.setAllNotifications(true);
  });

  test('notification preferences and demo session update in memory', () {
    service.setNotification(OwnerNotificationPreference.promotions, false);
    expect(
      service.isNotificationEnabled(OwnerNotificationPreference.promotions),
      isFalse,
    );
    expect(service.allNotificationsEnabled, isFalse);

    service.setAllNotifications(false);
    expect(service.notificationPreferences.values, everyElement(isFalse));
    service.endDemoSession();
    expect(service.ownerSessionActive, isFalse);
    service.startDemoSession();
    expect(service.ownerSessionActive, isTrue);
  });

  testWidgets('Owner More exposes settings and notification toggles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OwnerMoreScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Owner Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Notification preferences'), findsOneWidget);

    await tester.tap(find.text('Notification preferences'));
    await tester.pumpAndSettle();
    expect(find.text('New customer orders'), findsOneWidget);
    await tester.tap(find.byType(SwitchListTile).at(1));
    await tester.pumpAndSettle();
    expect(
      service.isNotificationEnabled(OwnerNotificationPreference.newOrders),
      isFalse,
    );
  });

  testWidgets('owner account validates and saves updated demo details', (
    WidgetTester tester,
  ) async {
    final original = service.account;
    addTearDown(() {
      service.updateAccount(
        firstName: original.firstName,
        lastName: original.lastName,
        email: original.email,
        phoneDigits: original.phoneDigits,
      );
    });

    await tester.pumpWidget(const MaterialApp(home: OwnerAccountScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Edit owner account'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).first, 'Hana');
    await tester.enterText(find.byType(TextFormField).at(3), '91100000');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter a valid 9-digit Ethiopian mobile number.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextFormField).at(3), '911222333');
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();
    expect(find.text('Hana Owner'), findsOneWidget);
    expect(service.account.phoneDigits, '911222333');
  });

  testWidgets('password form validates and does not save credentials', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OwnerPasswordScreen()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Use at least 8 characters.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(0), 'old-demo');
    await tester.enterText(find.byType(TextFormField).at(1), 'new-demo-123');
    await tester.enterText(find.byType(TextFormField).at(2), 'not-matching');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).at(2), 'new-demo-123');
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Nothing was saved.'), findsOneWidget);
    expect(find.byType(TextFormField).first, findsOneWidget);
  });

  testWidgets('help contact is clearly simulated and does not send', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OwnerHelpScreen()));
    await tester.pumpAndSettle();

    expect(find.text('How do I manage table QR codes?'), findsOneWidget);
    await tester.tap(find.text('Contact support (demo)'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Demo support question');
    await tester.pump();
    await tester.tap(find.text('Submit demo message'));
    await tester.pumpAndSettle();

    expect(
      find.text('Demo message noted locally. Nothing was sent.'),
      findsOneWidget,
    );
  });

  testWidgets('About links open local legal information demos', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: OwnerAboutScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Version 1.0.0'), findsOneWidget);
    await tester.tap(find.text('Privacy information'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('does not define an official privacy policy'),
      findsOneWidget,
    );
  });

  testWidgets(
    'logout clears the demo session and the shared owner login reopens the shell',
    (WidgetTester tester) async {
      await tester.pumpWidget(const MaterialApp(home: OwnerSettingsScreen()));
      await tester.pumpAndSettle();

      await tester.scrollUntilVisible(find.text('Log Out'), 400);
      await tester.tap(find.text('Log Out'));
      await tester.pumpAndSettle();
      expect(find.text('Are you sure you want to log out?'), findsOneWidget);
      await tester.tap(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.widgetWithText(FilledButton, 'Log Out'),
        ),
      );
      await tester.pumpAndSettle();

      expect(service.ownerSessionActive, isFalse);
      expect(find.text('Restaurant Owner'), findsOneWidget);

      await tester.enterText(find.byType(TextFormField).first, '911000000');
      await tester.enterText(find.byType(TextFormField).last, 'demo-password');
      await tester.tap(find.text('Login'));
      await tester.pumpAndSettle();

      expect(service.ownerSessionActive, isTrue);
      expect(find.text('Owner Dashboard'), findsOneWidget);
      await tester.tap(find.text('More'));
      await tester.pumpAndSettle();
      expect(find.text('Restaurant Owner • More'), findsOneWidget);
    },
  );
}
