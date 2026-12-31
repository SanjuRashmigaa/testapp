import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/services/auth_service.dart';
import 'package:helpria/utils/security_utils.dart';
import 'package:helpria/utils/validators.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SecurityUtils', () {
    test('salted SHA-256 hashes uniquely and verifies accurately', () {
      final salt1 = SecurityUtils.generateSalt();
      final salt2 = SecurityUtils.generateSalt();
      final hash1 = SecurityUtils.hashPassword('HelpPass123', salt1);
      final hash2 = SecurityUtils.hashPassword('HelpPass123', salt2);

      expect(hash1, isNot(equals(hash2)));
      expect(hash1, isNot(contains('HelpPass123')));
      expect(
        SecurityUtils.verifyPassword(
          password: 'HelpPass123',
          salt: salt1,
          expectedHash: hash1,
        ),
        isTrue,
      );
      expect(
        SecurityUtils.verifyPassword(
          password: 'WrongPassword1',
          salt: salt1,
          expectedHash: hash1,
        ),
        isFalse,
      );
    });

    test('estimates password strength accurately', () {
      expect(SecurityUtils.passwordStrength(''), 0.0);
      expect(SecurityUtils.passwordStrength('abc'), lessThan(0.4));
      expect(SecurityUtils.passwordStrength('StrongPass1!'), greaterThanOrEqualTo(0.9));
    });
  });

  group('Auth validators', () {
    test('validates email, phone, password, and confirmation', () {
      expect(Validators.validateEmail('bad-email'), isNotNull);
      expect(Validators.validateEmail('sanju@example.com'), isNull);

      expect(Validators.validatePhone('123'), isNotNull);
      expect(Validators.validatePhone('+91 98765 43210'), isNull);

      expect(Validators.validatePassword('short'), isNotNull);
      expect(Validators.validatePassword('alllowercase1'), isNotNull);
      expect(Validators.validatePassword('NoDigitsHere'), isNotNull);
      expect(Validators.validatePassword('ValidPass1'), isNull);

      expect(Validators.validateConfirmPassword('Mismatch1', 'ValidPass1'), isNotNull);
      expect(Validators.validateConfirmPassword('ValidPass1', 'ValidPass1'), isNull);
    });
  });

  group('AuthService', () {
    test('registers, prevents duplicates, persists session, logs out, and logs in',
        () async {
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthService(preferences: prefs);
      await auth.initialize();

      expect(auth.isAuthenticated, isFalse);

      // Register account
      final reg = await auth.register(
        fullName: 'Sanju Neighbor',
        email: 'Sanju@Example.com',
        phone: '9876543210',
        neighborhood: 'Greenview Heights',
        password: 'Password1',
      );
      expect(reg.success, isTrue);
      expect(auth.isAuthenticated, isTrue);
      expect(auth.currentAccount?.email, 'sanju@example.com');

      // Duplicate email rejected case-insensitively
      final dup = await auth.register(
        fullName: 'Other Name',
        email: 'sanju@example.com',
        phone: '9876543210',
        neighborhood: 'Oak Park',
        password: 'Password1',
      );
      expect(dup.success, isFalse);

      // Session persists in a new AuthService instance
      final restored = AuthService(preferences: prefs);
      await restored.initialize();
      expect(restored.isAuthenticated, isTrue);
      expect(restored.currentAccount?.fullName, 'Sanju Neighbor');

      // Logout clears session
      await restored.logout();
      expect(restored.isAuthenticated, isFalse);

      // Wrong password fails with generic message
      final badLogin = await restored.login(
        email: 'sanju@example.com',
        password: 'WrongPassword1',
      );
      expect(badLogin.success, isFalse);
      expect(badLogin.errorMessage, 'Invalid email or password.');

      // Correct login succeeds
      final goodLogin = await restored.login(
        email: 'sanju@example.com',
        password: 'Password1',
      );
      expect(goodLogin.success, isTrue);
      expect(restored.isAuthenticated, isTrue);
    });
  });
}
