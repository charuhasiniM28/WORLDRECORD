import 'package:flutter_test/flutter_test.dart';
import 'package:translia/utils/validators.dart';

void main() {
  group('Validators.email', () {
    test('rejects empty and invalid emails', () {
      expect(Validators.email(''), isNotNull);
      expect(Validators.email('   '), isNotNull);
      expect(Validators.email('not-an-email'), isNotNull);
      expect(Validators.email('user@domain'), isNotNull);
    });

    test('accepts valid email addresses', () {
      expect(Validators.email('user@example.com'), isNull);
      expect(Validators.email('  name.tag+1@translia.app  '), isNull);
    });
  });

  group('Validators.password', () {
    test('rejects empty and short passwords', () {
      expect(Validators.password(''), isNotNull);
      expect(Validators.password('12345'), isNotNull);
    });

    test('accepts passwords meeting minimum length', () {
      expect(Validators.password('123456'), isNull);
      expect(Validators.password('strong-pass'), isNull);
    });
  });
}
