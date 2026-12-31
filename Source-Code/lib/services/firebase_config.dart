import 'package:firebase_core/firebase_core.dart';

abstract final class FirestoreCollections {
  static const String users = 'users';
  static const String requests = 'requests';
  static const String offers = 'offers';
  static const String messages = 'messages';
  static const String history = 'history';
  static const String notifications = 'notifications';
}

class FirebaseBootstrap {
  FirebaseBootstrap._();

  static bool _isReady = false;
  static String _statusMessage =
      'Local offline mode (run flutterfire configure to link Firebase)';

  static bool get isReady => _isReady;
  static String get statusMessage => _statusMessage;

  /// Attempts to initialize Firebase using platform configuration
  /// (`android/app/google-services.json` or generated `firebase_options.dart`).
  ///
  /// Gracefully falls back to offline SharedPreferences mode when Firebase
  /// credentials have not been added yet, so the app runs cleanly in both modes.
  static Future<bool> tryInitialize({FirebaseOptions? options}) async {
    if (_isReady) return true;
    try {
      if (options != null) {
        await Firebase.initializeApp(options: options);
      } else {
        await Firebase.initializeApp();
      }
      _isReady = true;
      _statusMessage = 'Connected to Firebase Auth & Cloud Firestore';
      return true;
    } catch (_) {
      _isReady = false;
      _statusMessage =
          'Local offline mode (add google-services.json or run flutterfire configure)';
      return false;
    }
  }

  /// Resets cached state (useful for tests).
  static void resetForTest() {
    _isReady = false;
    _statusMessage =
        'Local offline mode (run flutterfire configure to link Firebase)';
  }
}
