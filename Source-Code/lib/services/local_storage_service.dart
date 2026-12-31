import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants.dart';
import '../models/app_notification.dart';
import '../models/app_settings.dart';
import '../models/chat_message.dart';
import '../models/help_offer.dart';
import '../models/help_request.dart';
import '../models/request_history_entry.dart';
import '../models/user_profile.dart';
import 'seed_data.dart';

class LocalStorageService {
  LocalStorageService({SharedPreferences? preferences}) : _prefs = preferences;

  SharedPreferences? _prefs;

  Future<SharedPreferences> _getPrefs() async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<List<HelpRequest>> loadRequests() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(AppConstants.requestsStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      final seeded = SeedData.initialRequests();
      await saveRequests(seeded);
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return SeedData.initialRequests();
      final items = <HelpRequest>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          try {
            items.add(HelpRequest.fromJson(entry));
          } catch (_) {
            // Skip malformed individual records safely.
          }
        }
      }
      return items;
    } catch (_) {
      return SeedData.initialRequests();
    }
  }

  Future<void> saveRequests(List<HelpRequest> requests) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(requests.map((r) => r.toJson()).toList());
    await prefs.setString(AppConstants.requestsStorageKey, encoded);
  }

  Future<List<HelpOffer>> loadOffers() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(AppConstants.offersStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      final seeded = SeedData.initialOffers();
      await saveOffers(seeded);
      return seeded;
    }

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return SeedData.initialOffers();
      final items = <HelpOffer>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          try {
            items.add(HelpOffer.fromJson(entry));
          } catch (_) {
            // Skip malformed individual records safely.
          }
        }
      }
      return items;
    } catch (_) {
      return SeedData.initialOffers();
    }
  }

  Future<void> saveOffers(List<HelpOffer> offers) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(offers.map((o) => o.toJson()).toList());
    await prefs.setString(AppConstants.offersStorageKey, encoded);
  }

  Future<Set<String>> loadBookmarks() async {
    final prefs = await _getPrefs();
    final list = prefs.getStringList(AppConstants.bookmarksStorageKey);
    return list?.toSet() ?? <String>{};
  }

  Future<void> saveBookmarks(Set<String> ids) async {
    final prefs = await _getPrefs();
    await prefs.setStringList(AppConstants.bookmarksStorageKey, ids.toList());
  }

  Future<List<RequestFlag>> loadFlags() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(AppConstants.flagsStorageKey);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(RequestFlag.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFlags(List<RequestFlag> flags) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(flags.map((f) => f.toJson()).toList());
    await prefs.setString(AppConstants.flagsStorageKey, encoded);
  }

  Future<UserProfile> loadProfile() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(AppConstants.profileStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return UserProfile.defaultProfile;
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return UserProfile.fromJson(decoded);
      }
      return UserProfile.defaultProfile;
    } catch (_) {
      return UserProfile.defaultProfile;
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      AppConstants.profileStorageKey,
      jsonEncode(profile.toJson()),
    );
  }

  Future<AppSettings> loadSettings() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(AppConstants.settingsStorageKey);
    if (raw == null || raw.trim().isEmpty) {
      return const AppSettings();
    }
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        return AppSettings.fromJson(decoded);
      }
      return const AppSettings();
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> saveSettings(AppSettings settings) async {
    final prefs = await _getPrefs();
    await prefs.setString(
      AppConstants.settingsStorageKey,
      jsonEncode(settings.toJson()),
    );
  }

  Future<List<ChatMessage>> loadMessages() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(AppConstants.messagesStorageKey);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final items = <ChatMessage>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          try {
            items.add(ChatMessage.fromJson(entry));
          } catch (_) {
            // Skip malformed chat messages safely.
          }
        }
      }
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveMessages(List<ChatMessage> messages) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(messages.map((m) => m.toJson()).toList());
    await prefs.setString(AppConstants.messagesStorageKey, encoded);
  }

  Future<List<AppNotification>> loadNotifications() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(AppConstants.notificationsStorageKey);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final items = <AppNotification>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          try {
            items.add(AppNotification.fromJson(entry));
          } catch (_) {
            // Skip malformed notification entries safely.
          }
        }
      }
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveNotifications(List<AppNotification> notifications) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(notifications.map((n) => n.toJson()).toList());
    await prefs.setString(AppConstants.notificationsStorageKey, encoded);
  }

  Future<List<RequestHistoryEntry>> loadHistory() async {
    final prefs = await _getPrefs();
    final raw = prefs.getString(AppConstants.historyStorageKey);
    if (raw == null || raw.trim().isEmpty) return [];
    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List) return [];
      final items = <RequestHistoryEntry>[];
      for (final entry in decoded) {
        if (entry is Map<String, dynamic>) {
          try {
            items.add(RequestHistoryEntry.fromJson(entry));
          } catch (_) {
            // Skip malformed history entries safely.
          }
        }
      }
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveHistory(List<RequestHistoryEntry> history) async {
    final prefs = await _getPrefs();
    final encoded = jsonEncode(history.map((h) => h.toJson()).toList());
    await prefs.setString(AppConstants.historyStorageKey, encoded);
  }

  Future<void> clearAll() async {
    final prefs = await _getPrefs();
    await prefs.remove(AppConstants.requestsStorageKey);
    await prefs.remove(AppConstants.offersStorageKey);
    await prefs.remove(AppConstants.messagesStorageKey);
    await prefs.remove(AppConstants.notificationsStorageKey);
    await prefs.remove(AppConstants.historyStorageKey);
    await prefs.remove(AppConstants.bookmarksStorageKey);
    await prefs.remove(AppConstants.flagsStorageKey);
    await prefs.remove(AppConstants.profileStorageKey);
    await prefs.remove(AppConstants.settingsStorageKey);
  }
}
