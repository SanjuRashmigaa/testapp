import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/auth_account.dart';
import '../utils/security_utils.dart';

class AuthService extends ChangeNotifier {
  AuthService({SharedPreferences? preferences}) : _prefs = preferences;

  SharedPreferences? _prefs;
  List<AuthAccount> _accounts = [];
  AuthAccount? _currentAccount;
  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  bool get isAuthenticated => _currentAccount != null;
  AuthAccount? get currentAccount => _currentAccount;
  int get registeredAccountCount => _accounts.length;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<void> initialize() async {
    final prefs = await _getPrefs();
    _accounts = _readAccounts(prefs);

    final sessionId = prefs.getString(AppConstants.sessionStorageKey);
    if (sessionId != null && sessionId.isNotEmpty) {
      for (final account in _accounts) {
        if (account.id == sessionId) {
          _currentAccount = account;
          break;
        }
      }
      if (_currentAccount == null) {
        await prefs.remove(AppConstants.sessionStorageKey);
      }
    }

    _isInitialized = true;
    notifyListeners();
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

  Future<void> _saveAccounts() async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(_accounts.map((a) => a.toJson()).toList());
    await prefs.setString(AppConstants.accountsStorageKey, encoded);
  }

  Future<AuthResult> register({
    required String fullName,
    required String email,
    required String phone,
    required String neighborhood,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final alreadyExists = _accounts.any((a) => a.email == normalizedEmail);
    if (alreadyExists) {
      return const AuthResult.fail(
        'An account with this email already exists. Please sign in instead.',
      );
    }

    final salt = SecurityUtils.generateSalt();
    final hash = SecurityUtils.hashPassword(password, salt);
    final now = DateTime.now();

    final account = AuthAccount(
      id: 'user-${now.microsecondsSinceEpoch}',
      fullName: fullName.trim(),
      email: normalizedEmail,
      phone: phone.trim(),
      neighborhood: neighborhood.trim(),
      passwordHash: hash,
      salt: salt,
      createdAt: now,
    );

    _accounts = [..._accounts, account];
    _currentAccount = account;

    final prefs = await _getPrefs();
    await _saveAccounts();
    await prefs.setString(AppConstants.sessionStorageKey, account.id);
    notifyListeners();
    return AuthResult.ok(account);
  }

  Future<AuthResult> login({
    required String email,
    required String password,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    AuthAccount? match;
    for (final account in _accounts) {
      if (account.email == normalizedEmail) {
        match = account;
        break;
      }
    }

    // Generic failure message prevents account enumeration.
    if (match == null ||
        !SecurityUtils.verifyPassword(
          password: password,
          salt: match.salt,
          expectedHash: match.passwordHash,
        )) {
      return const AuthResult.fail('Invalid email or password.');
    }

    _currentAccount = match;
    final prefs = await _getPrefs();
    await prefs.setString(AppConstants.sessionStorageKey, match.id);
    notifyListeners();
    return AuthResult.ok(match);
  }

  Future<void> logout() async {
    _currentAccount = null;
    final prefs = await _getPrefs();
    await prefs.remove(AppConstants.sessionStorageKey);
    notifyListeners();
  }
}
