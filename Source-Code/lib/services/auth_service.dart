import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_error.dart';
import '../core/constants.dart';
import '../models/auth_account.dart';
import '../utils/security_utils.dart';

class _LoginAttemptState {
  const _LoginAttemptState({required this.failedCount, this.lockedUntil});

  final int failedCount;
  final DateTime? lockedUntil;

  Map<String, dynamic> toJson() => {
        'failedCount': failedCount,
        if (lockedUntil != null) 'lockedUntil': lockedUntil!.toIso8601String(),
      };

  factory _LoginAttemptState.fromJson(Map<String, dynamic> json) {
    return _LoginAttemptState(
      failedCount: json['failedCount'] is int ? json['failedCount'] as int : 0,
      lockedUntil: json['lockedUntil'] is String
          ? DateTime.tryParse(json['lockedUntil'] as String)
          : null,
    );
  }
}

class AuthService extends ChangeNotifier {
  AuthService({
    SharedPreferences? preferences,
    DateTime Function()? nowProvider,
  })  : _prefs = preferences,
        _now = nowProvider ?? DateTime.now;

  SharedPreferences? _prefs;
  final DateTime Function() _now;
  List<AuthAccount> _accounts = [];
  Map<String, _LoginAttemptState> _attemptsByEmail = {};
  AuthAccount? _currentAccount;
  DateTime? _sessionExpiresAt;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _currentAccount != null && !_isSessionExpired();
  AuthAccount? get currentAccount => isAuthenticated ? _currentAccount : null;
  DateTime? get sessionExpiresAt => _sessionExpiresAt;
  int get registeredAccountCount => _accounts.length;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  bool _isSessionExpired() {
    final expiry = _sessionExpiresAt;
    if (expiry == null) return false;
    return _now().isAfter(expiry);
  }

  Future<void> initialize() async {
    try {
      final prefs = await _getPrefs();
      _accounts = _readAccounts(prefs);
      _attemptsByEmail = _readAttempts(prefs);

      final sessionId = prefs.getString(AppConstants.sessionStorageKey);
      final expiryRaw = prefs.getString(AppConstants.sessionExpiryStorageKey);
      _sessionExpiresAt =
          expiryRaw != null ? DateTime.tryParse(expiryRaw) : null;

      if (sessionId != null && sessionId.isNotEmpty) {
        if (_isSessionExpired()) {
          await _clearSession(prefs);
        } else {
          for (final account in _accounts) {
            if (account.id == sessionId) {
              _currentAccount = account;
              break;
            }
          }
          if (_currentAccount == null) {
            await _clearSession(prefs);
          }
        }
      }
    } catch (_) {
      _currentAccount = null;
      _sessionExpiresAt = null;
    } finally {
      _isInitialized = true;
      notifyListeners();
    }
  }

  List<AuthAccount> _readAccounts(SharedPreferences prefs) {
    final raw = prefs.getString(AppConstants.accountsStorageKey);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final list = <AuthAccount>[];
      for (final item in decoded) {
        if (item is Map<String, dynamic>) {
          try {
            list.add(AuthAccount.fromJson(item));
          } catch (_) {
            // Skip malformed account records safely.
          }
        }
      }
      return list;
    } catch (_) {
      return [];
    }
  }

  Map<String, _LoginAttemptState> _readAttempts(SharedPreferences prefs) {
    final raw = prefs.getString(AppConstants.authLockoutStorageKey);
    if (raw == null || raw.trim().isEmpty) return {};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! Map<String, dynamic>) return {};
      final result = <String, _LoginAttemptState>{};
      decoded.forEach((key, value) {
        if (value is Map<String, dynamic>) {
          result[key] = _LoginAttemptState.fromJson(value);
        }
      });
      return result;
    } catch (_) {
      return {};
    }
  }

  Future<void> _saveAttempts() async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(
      _attemptsByEmail.map((key, value) => MapEntry(key, value.toJson())),
    );
    await prefs.setString(AppConstants.authLockoutStorageKey, encoded);
  }

  Future<void> _saveAccounts() async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(_accounts.map((a) => a.toJson()).toList());
    await prefs.setString(AppConstants.accountsStorageKey, encoded);
  }

  Future<void> _startSession(AuthAccount account, SharedPreferences prefs) async {
    final expiresAt = _now().add(AppConstants.sessionDuration);
    _currentAccount = account;
    _sessionExpiresAt = expiresAt;
    await prefs.setString(AppConstants.sessionStorageKey, account.id);
    await prefs.setString(
      AppConstants.sessionExpiryStorageKey,
      expiresAt.toIso8601String(),
    );
  }

  Future<void> _clearSession(SharedPreferences prefs) async {
    _currentAccount = null;
    _sessionExpiresAt = null;
    await prefs.remove(AppConstants.sessionStorageKey);
    await prefs.remove(AppConstants.sessionExpiryStorageKey);
  }

  /// Returns remaining lockout duration for [email], or null if not locked.
  Duration? remainingLockoutFor(String email) {
    final normalizedEmail = SecurityUtils.sanitizeInput(email).toLowerCase();
    final state = _attemptsByEmail[normalizedEmail];
    final lockedUntil = state?.lockedUntil;
    if (lockedUntil == null) return null;
    final remaining = lockedUntil.difference(_now());
    return remaining.isNegative || remaining == Duration.zero
        ? null
        : remaining;
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String neighborhood,
    required String password,
  }) async {
    try {
      final normalizedEmail = SecurityUtils.sanitizeInput(email).toLowerCase();
      final cleanName = SecurityUtils.sanitizeInput(fullName);
      final cleanPhone = SecurityUtils.sanitizeInput(phone);
      final cleanNeighborhood = SecurityUtils.sanitizeInput(neighborhood);

      final alreadyExists = _accounts.any((a) => a.email == normalizedEmail);
      if (alreadyExists) {
        return const AuthResult.fail(
          'An account with this email already exists. Please sign in instead.',
        );
      }

      final salt = SecurityUtils.generateSalt();
      final hash = SecurityUtils.hashPassword(password, salt);
      final now = _now();

      final account = AuthAccount(
        id: 'user-${now.microsecondsSinceEpoch}',
        fullName: cleanName,
        email: normalizedEmail,
        phone: cleanPhone,
        neighborhood: cleanNeighborhood,
        passwordHash: hash,
        salt: salt,
        createdAt: now,
      );

      _accounts = [..._accounts, account];
      final prefs = await _getPrefs();
      await _saveAccounts();
      await _startSession(account, prefs);
      notifyListeners();
      return AuthResult.ok(account);
    } catch (error) {
      return AuthResult.fail(AppErrorHandler.fromException(error).message);
    }
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    try {
      final normalizedEmail = SecurityUtils.sanitizeInput(email).toLowerCase();
      final lockout = remainingLockoutFor(normalizedEmail);
      if (lockout != null) {
        final seconds = lockout.inSeconds.clamp(1, 3600);
        return AuthResult.fail(
          'Too many failed attempts. Please wait ${seconds}s and try again.',
        );
      }

      AuthAccount? match;
      for (final account in _accounts) {
        if (account.email == normalizedEmail) {
          match = account;
          break;
        }
      }

      final passwordValid = match != null &&
          SecurityUtils.verifyPassword(
            password: password,
            salt: match.salt,
            expectedHash: match.passwordHash,
          );

      // Generic failure message prevents account enumeration.
      if (!passwordValid) {
        final previous = _attemptsByEmail[normalizedEmail]?.failedCount ?? 0;
        final nextCount = previous + 1;
        if (nextCount >= AppConstants.maxFailedLoginAttempts) {
          _attemptsByEmail[normalizedEmail] = _LoginAttemptState(
            failedCount: nextCount,
            lockedUntil: _now().add(AppConstants.loginLockoutDuration),
          );
          await _saveAttempts();
          return AuthResult.fail(
            'Too many failed attempts. Account temporarily locked for ${AppConstants.loginLockoutDuration.inSeconds}s.',
          );
        } else {
          _attemptsByEmail[normalizedEmail] = _LoginAttemptState(
            failedCount: nextCount,
          );
          await _saveAttempts();
          return const AuthResult.fail('Invalid email or password.');
        }
      }

      // Reset failed attempt counter on successful login.
      if (_attemptsByEmail.remove(normalizedEmail) != null) {
        await _saveAttempts();
      }

      final prefs = await _getPrefs();
      await _startSession(match, prefs);
      notifyListeners();
      return AuthResult.ok(match);
    } catch (error) {
      return AuthResult.fail(AppErrorHandler.fromException(error).message);
    }
  }

  Future<void> logout() async {
    try {
      final prefs = await _getPrefs();
      await _clearSession(prefs);
    } finally {
      _currentAccount = null;
      _sessionExpiresAt = null;
      notifyListeners();
    }
  }
}
