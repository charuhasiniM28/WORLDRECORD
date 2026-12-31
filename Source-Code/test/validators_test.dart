import 'package:flutter_test/flutter_test.dart';
import 'package:translia/utils/validators.dart';

void main() {
  group('Validators.name', () {
    test('rejects empty and too-short names', () {
      expect(Validators.name(''), isNotNull);
      expect(Validators.name('   '), isNotNull);
      expect(Validators.name('A'), isNotNull);
    });

    test('accepts valid names', () {
      expect(Validators.name('Anitha'), isNull);
      expect(Validators.name('  Anitha Kumar  '), isNull);
    });
  });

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

  group('Validators.confirmPassword', () {
    test('rejects empty and mismatched passwords', () {
      expect(Validators.confirmPassword('', 'secret123'), isNotNull);
      expect(Validators.confirmPassword('different', 'secret123'), isNotNull);
    });

    test('accepts matching passwords', () {
      expect(Validators.confirmPassword('secret123', 'secret123'), isNull);
    });
  });
}
