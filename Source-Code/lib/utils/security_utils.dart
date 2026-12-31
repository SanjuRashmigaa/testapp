import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

abstract final class SecurityUtils {
  static final Random _secureRandom = Random.secure();
  static final RegExp _controlChars = RegExp(r'[\x00-\x08\x0B\x0C\x0E-\x1F\x7F]');

  /// Generates a cryptographically secure random salt encoded in base64Url.
  static String generateSalt({int length = 16}) {
    final bytes = List<int>.generate(length, (_) => _secureRandom.nextInt(256));
    return base64UrlEncode(bytes);
  }

  /// Strips unsafe ASCII control characters and trims surrounding whitespace.
  static String sanitizeInput(String input) {
    return input.replaceAll(_controlChars, '').trim();
  }

  /// Computes a salted HMAC-SHA256 stretched key for local offline auth storage.
  ///
  /// Production cloud authentication should always delegate password storage
  /// and verification to Firebase Auth (or Argon2id/scrypt server-side).
  static String hashPassword(String password, String salt, {int rounds = 2048}) {
    final key = utf8.encode(password);
    final hmac = Hmac(sha256, key);
    List<int> block = utf8.encode('$salt:helpria-kdf-v2');
    for (var i = 0; i < rounds; i++) {
      block = hmac.convert([...block, ...utf8.encode(salt)]).bytes;
    }
    return base64UrlEncode(block);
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
