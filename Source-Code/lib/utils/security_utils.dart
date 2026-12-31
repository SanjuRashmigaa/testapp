import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

abstract final class SecurityUtils {
  static final Random _secureRandom = Random.secure();

  /// Generates a cryptographically secure random salt encoded in base64Url.
  static String generateSalt({int length = 16}) {
    final bytes = List<int>.generate(length, (_) => _secureRandom.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Computes a salted SHA-256 hash using key stretching rounds for local storage.
  static String hashPassword(String password, String salt) {
    final saltBytes = utf8.encode(salt);
    List<int> digest = utf8.encode('$salt:$password');
    // Light iterative stretching (local offline auth; use Argon2/bcrypt server-side).
    for (var i = 0; i < 1024; i++) {
      digest = sha256.convert([...saltBytes, ...digest]).bytes;
    }
    return base64UrlEncode(digest);
  }

  /// Verifies a plaintext password against a stored salt and hash in constant time.
  static bool verifyPassword({
    required String password,
    required String salt,
    required String expectedHash,
  }) {
    final computed = hashPassword(password, salt);
    return _constantTimeEquals(computed, expectedHash);
  }

  static bool _constantTimeEquals(String a, String b) {
    final aBytes = utf8.encode(a);
    final bBytes = utf8.encode(b);
    if (aBytes.length != bBytes.length) return false;
    var diff = 0;
    for (var i = 0; i < aBytes.length; i++) {
      diff |= aBytes[i] ^ bBytes[i];
    }
    return diff == 0;
  }

  /// Returns a 0.0–1.0 password strength estimate for UI feedback.
  static double passwordStrength(String password) {
    if (password.isEmpty) return 0;
    var score = 0.0;
    if (password.length >= 8) score += 0.25;
    if (password.length >= 12) score += 0.15;
    if (RegExp(r'[A-Z]').hasMatch(password)) score += 0.2;
    if (RegExp(r'[a-z]').hasMatch(password)) score += 0.15;
    if (RegExp(r'\d').hasMatch(password)) score += 0.15;
    if (RegExp(r'[^A-Za-z0-9]').hasMatch(password)) score += 0.1;
    return score.clamp(0.0, 1.0);
  }
}
