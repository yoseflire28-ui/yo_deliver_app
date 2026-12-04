import 'package:flutter_test/flutter_test.dart';
import 'package:yo_deliver_app/shared/services/auth_api_service.dart';

void main() {
  group('normalizeEthiopianPhone', () {
    test('normalizes local, country-code, and formatted input', () {
      expect(normalizeEthiopianPhone('912345678'), '+251912345678');
      expect(normalizeEthiopianPhone('0912 345 678'), '+251912345678');
      expect(normalizeEthiopianPhone('251-912-345-678'), '+251912345678');
      expect(normalizeEthiopianPhone('+251 (9) 123-45678'), '+251912345678');
    });

    test('rejects invalid numbers and repeated country codes', () {
      expect(() => normalizeEthiopianPhone('12345'), throwsFormatException);
      expect(
        () => normalizeEthiopianPhone('+251+251912345678'),
        throwsFormatException,
      );
    });
  });
}
