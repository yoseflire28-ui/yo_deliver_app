import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yo_deliver_app/app/app.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});

  testWidgets('FAQ search and topic filters open readable answers', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: FaqScreen()));

    await tester.tap(find.text('Delivery').first);
    await tester.pumpAndSettle();
    expect(find.text('Where can I track my delivery?'), findsOneWidget);
    expect(find.text('How can I check my order status?'), findsNothing);

    await tester.enterText(find.byType(TextField).first, 'late');
    await tester.pumpAndSettle();
    expect(
      find.text('What should I do if my delivery is late?'),
      findsOneWidget,
    );
    expect(find.text('Where can I track my delivery?'), findsNothing);

    await tester.tap(find.text('What should I do if my delivery is late?'));
    await tester.pumpAndSettle();
    expect(find.text('Answer'), findsOneWidget);
    expect(find.text('Was this helpful?'), findsOneWidget);
    await tester.tap(find.text('Yes'));
    await tester.pumpAndSettle();
    expect(find.text('Thanks for your feedback.'), findsOneWidget);
  });

  testWidgets('contact form validates and saves the support request', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: ContactSupportScreen()));
    await tester.scrollUntilVisible(
      find.text('Submit'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a subject'), findsOneWidget);

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Aster Doe');
    await tester.enterText(fields.at(1), '+251911111111');
    await tester.enterText(fields.at(2), 'Order update');
    await tester.enterText(
      fields.at(3),
      'Please help me with my recent order.',
    );
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Submit'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();

    expect(find.text('Your message was saved on this device.'), findsOneWidget);
    expect(SupportService.instance.requests, hasLength(1));
  });

  testWidgets('complaint submission, messaging and search work together', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: MyComplaintsScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Create Complaint'));
    await tester.pumpAndSettle();

    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Order arrived cold');
    await tester.enterText(
      fields.at(1),
      'The food arrived cold and I would like help resolving this.',
    );
    await tester.scrollUntilVisible(
      find.text('Submit Complaint'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Submit Complaint'));
    await tester.pumpAndSettle();

    expect(find.text('Complaint Details'), findsOneWidget);
    expect(find.text('Submitted'), findsWidgets);
    expect(find.text('Order arrived cold'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Open Messages'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Open Messages'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).last, 'More information');
    await tester.tap(find.byTooltip('Send message'));
    await tester.pumpAndSettle();
    expect(find.text('More information'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).first, 'Order arrived');
    await tester.pumpAndSettle();
    expect(find.text('Order arrived cold'), findsOneWidget);
    expect(find.textContaining('YD-'), findsOneWidget);
  });

  testWidgets('about and legal information pages are available', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: AboutScreen()));
    expect(find.text('About YO Deliver'), findsOneWidget);
    expect(find.text('Our mission'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Terms & Conditions'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Terms & Conditions'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining(
        'These terms have not been configured for publication.',
      ),
      findsOneWidget,
    );
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy Policy'));
    await tester.pumpAndSettle();
    expect(find.text('Data collection'), findsOneWidget);
    expect(
      find.textContaining(
        'This privacy information has not been configured for publication.',
      ),
      findsOneWidget,
    );
  });
}
