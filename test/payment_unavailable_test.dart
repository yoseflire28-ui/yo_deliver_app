import 'package:flutter_test/flutter_test.dart';
import 'package:yo_deliver_app/app/app.dart';

void main() {
  test('unconfigured Telebirr cannot report a successful payment', () async {
    final status = await MockPaymentService.instance.simulatePayment(
      PaymentMethod.telebirr,
      100,
    );

    expect(status, PaymentStatus.failed);
  });
}
