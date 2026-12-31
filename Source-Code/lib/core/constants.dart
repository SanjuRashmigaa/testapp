abstract final class AppConstants {
  static const String appName = 'Helpria';
  static const String appTagline = 'Connect , Help , Support.';
  static const String appVersion = '1.0.0';

  // Local SharedPreferences storage keys
  static const String requestsStorageKey = 'helpria_requests_v1';
  static const String offersStorageKey = 'helpria_offers_v1';
  static const String bookmarksStorageKey = 'helpria_bookmarks_v1';
  static const String flagsStorageKey = 'helpria_flags_v1';
  static const String profileStorageKey = 'helpria_profile_v1';
  static const String settingsStorageKey = 'helpria_settings_v1';
  static const String accountsStorageKey = 'helpria_accounts_v1';
  static const String sessionStorageKey = 'helpria_session_v1';
  static const String sessionExpiryStorageKey = 'helpria_session_expiry_v1';
  static const String authLockoutStorageKey = 'helpria_auth_lockout_v1';
  static const String messagesStorageKey = 'helpria_messages_v1';
  static const String notificationsStorageKey = 'helpria_notifications_v1';
  static const String historyStorageKey = 'helpria_history_v1';

  // Security & session limits
  static const int maxFailedLoginAttempts = 5;
  static const Duration loginLockoutDuration = Duration(seconds: 30);
  static const Duration sessionDuration = Duration(days: 7);

  // Validation limits
  static const int minTitleLength = 5;
  static const int maxTitleLength = 80;
  static const int minDescriptionLength = 15;
  static const int maxDescriptionLength = 600;
  static const int maxNeighborhoodLength = 60;
  static const int maxOfferMessageLength = 300;
  static const int maxChatMessageLength = 500;
  static const int maxBioLength = 200;

  static const List<String> flagReasons = [
    'Spam or misleading post',
    'Unsafe or illegal request',
    'Personal sensitive info exposed',
    'Harassment or inappropriate content',
    'Duplicate request',
  ];

  static const List<String> defaultSkills = [
    'Groceries & Errands',
    'First Aid / Medical Pickup',
    'Elderly Companionship',
    'Local Transport',
    'Home Repairs',
    'Tutoring & Mentoring',
    'Pet Care',
    'Tech Help',
  ];
}
