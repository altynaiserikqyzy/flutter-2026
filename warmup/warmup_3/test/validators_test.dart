import 'package:flutter_test/flutter_test.dart';
import 'package:warmup_3/validators.dart';

void main() {
  group('validateEmail', () {
    test('accepts a valid email', () {
      expect(validateEmail('student@example.com'), isNull);
    });

    test('rejects an empty email', () {
      expect(validateEmail(''), 'Email is required');
      expect(validateEmail(null), 'Email is required');
    });

    test('rejects an invalid email format', () {
      expect(validateEmail('not-an-email'), 'Enter a valid email');
      expect(validateEmail('student@'), 'Enter a valid email');
    });
  });

  group('validatePassword', () {
    test('accepts a password with at least six characters', () {
      expect(validatePassword('secret'), isNull);
    });

    test('rejects an empty password', () {
      expect(validatePassword(''), 'Password is required');
      expect(validatePassword(null), 'Password is required');
    });

    test('rejects a password shorter than six characters', () {
      expect(
        validatePassword('12345'),
        'Password must be at least 6 characters',
      );
    });
  });
}
