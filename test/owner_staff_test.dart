import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yo_deliver_app/app/app.dart';

void main() {
  final service = OwnerStaffService.instance;

  test('staff data is scoped locally and duplicate phones are rejected', () {
    final initialCount = service.staff.length;
    const phone = '922334455';
    service.save(
      firstName: 'Demo',
      lastName: 'Waiter',
      phoneDigits: phone,
      email: '',
      role: OwnerStaffRole.waiter,
      status: OwnerStaffStatus.active,
    );
    final member = service.staff.singleWhere(
      (item) => item.phoneDigits == phone,
    );

    expect(member.role, OwnerStaffRole.waiter);
    expect(service.staff, hasLength(initialCount + 1));
    expect(
      () => service.save(
        firstName: 'Second',
        lastName: 'Demo',
        phoneDigits: phone,
        email: '',
        role: OwnerStaffRole.manager,
        status: OwnerStaffStatus.active,
      ),
      throwsArgumentError,
    );

    service.deactivate(member.id);
    expect(service.byId(member.id)?.status, OwnerStaffStatus.inactive);
  });

  testWidgets(
    'registration validates required fields and saves without credential',
    (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 2200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(const MaterialApp(home: OwnerStaffFormScreen()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Register staff'));
      await tester.pumpAndSettle();
      expect(find.text('This field is required.'), findsNWidgets(2));
      expect(
        find.text('Enter a valid Ethiopian mobile number.'),
        findsOneWidget,
      );

      await tester.enterText(find.byType(TextFormField).at(0), 'Mimi');
      await tester.enterText(find.byType(TextFormField).at(1), 'Demo');
      await tester.enterText(find.byType(TextFormField).at(2), '922334456');
      await tester.enterText(
        find.byType(TextFormField).at(4),
        'local-demo-only',
      );
      await tester.tap(find.text('Register staff'));
      await tester.pumpAndSettle();

      final member = service.staff.singleWhere(
        (item) => item.phoneDigits == '922334456',
      );
      expect(member.fullName, 'Mimi Demo');
      expect(find.text('local-demo-only'), findsNothing);
    },
  );
}
