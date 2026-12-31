import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/core/app_error.dart';
import 'package:helpria/core/constants.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/services/auth_service.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:helpria/utils/security_utils.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingStorageService extends LocalStorageService {
  @override
  Future<Never> loadRequests() async {
    throw const FormatException('corrupt JSON payload');
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('SecurityUtils hardening', () {
    test('strips unsafe control characters from user input', () {
      expect(SecurityUtils.sanitizeInput('  Hello\x00World\x07  '), 'HelloWorld');
    });

    test('computes salted HMAC-SHA256 hashes uniquely per salt', () {
      final salt1 = SecurityUtils.generateSalt();
      final salt2 = SecurityUtils.generateSalt();
      final hash1 = SecurityUtils.hashPassword('StrongPass1!', salt1);
      final hash2 = SecurityUtils.hashPassword('StrongPass1!', salt2);

      expect(hash1, isNot(equals(hash2)));
      expect(
        SecurityUtils.verifyPassword(
          password: 'StrongPass1!',
          salt: salt1,
          expectedHash: hash1,
        ),
        isTrue,
      );
      expect(
        SecurityUtils.verifyPassword(
          password: 'WrongPassword1!',
          salt: salt1,
          expectedHash: hash1,
        ),
        isFalse,
      );
    });
  });

  group('AuthService lockout and session expiry', () {
    test('locks account temporarily after max failed login attempts and clears after cooldown',
        () async {
      var clock = DateTime.utc(2026, 12, 31, 10, 0);
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthService(
        preferences: prefs,
        nowProvider: () => clock,
      );
      await auth.initialize();

      await auth.register(
        fullName: 'Sanju Neighbor',
        email: 'sanju@example.com',
        phone: '9876543210',
        neighborhood: 'Greenview Heights',
        password: 'Password1',
      );
      await auth.logout();

      // 4 wrong attempts return generic message
      for (var i = 0; i < AppConstants.maxFailedLoginAttempts - 1; i++) {
        final res = await auth.login(
          email: 'sanju@example.com',
          password: 'WrongPassword1',
        );
        expect(res.success, isFalse);
        expect(res.errorMessage, 'Invalid email or password.');
      }

      // 5th wrong attempt triggers temporary lockout
      final lockedRes = await auth.login(
        email: 'sanju@example.com',
        password: 'WrongPassword1',
      );
      expect(lockedRes.success, isFalse);
      expect(lockedRes.errorMessage, contains('temporarily locked'));
      expect(auth.remainingLockoutFor('sanju@example.com'), isNotNull);

      // Even correct password blocked while locked out
      final blockedRes = await auth.login(
        email: 'sanju@example.com',
        password: 'Password1',
      );
      expect(blockedRes.success, isFalse);
      expect(blockedRes.errorMessage, contains('wait'));

      // Advance clock past lockout duration -> login succeeds and resets count
      clock = clock.add(AppConstants.loginLockoutDuration + const Duration(seconds: 1));
      final recovered = await auth.login(
        email: 'sanju@example.com',
        password: 'Password1',
      );
      expect(recovered.success, isTrue);
      expect(auth.remainingLockoutFor('sanju@example.com'), isNull);
    });

    test('expires stale sessions automatically on initialize', () async {
      var clock = DateTime.utc(2026, 12, 1, 9, 0);
      final prefs = await SharedPreferences.getInstance();
      final auth = AuthService(
        preferences: prefs,
        nowProvider: () => clock,
      );
      await auth.initialize();

      await auth.register(
        fullName: 'Ananya K.',
        email: 'ananya@example.com',
        phone: '9876543210',
        neighborhood: 'Oak Park',
        password: 'Password1',
      );
      expect(auth.isAuthenticated, isTrue);

      // Advance beyond 7-day session TTL
      clock = clock.add(AppConstants.sessionDuration + const Duration(hours: 1));
      final restored = AuthService(
        preferences: prefs,
        nowProvider: () => clock,
      );
      await restored.initialize();
      expect(restored.isAuthenticated, isFalse);
      expect(restored.currentAccount, isNull);
    });
  });

  group('AppErrorHandler & controller error state', () {
    test('maps FirebaseAuth, Firebase, Format, and unknown errors safely', () {
      expect(
        AppErrorHandler.fromException(
          FirebaseAuthException(code: 'user-not-found'),
        ).message,
        'Invalid email or password.',
      );
      expect(
        AppErrorHandler.fromException(
          FirebaseException(plugin: 'cloud_firestore', code: 'permission-denied'),
        ).kind,
        AppErrorKind.permissionDenied,
      );
      expect(
        AppErrorHandler.fromException(const FormatException('raw')).kind,
        AppErrorKind.validation,
      );
      expect(
        AppErrorHandler.fromException(Exception('secret-stack')).message,
        'Something went wrong. Please try again.',
      );
    });

    test('HelpriaController catches initialization errors and supports clearError',
        () async {
      final controller = HelpriaController(storage: _FailingStorageService());
      await controller.initialize();

      expect(controller.isLoading, isFalse);
      expect(controller.lastError, isNotNull);
      expect(controller.lastError!.kind, AppErrorKind.validation);

      controller.clearError();
      expect(controller.lastError, isNull);
    });
  });
}
