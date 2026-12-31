import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'services/firebase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Catch framework and uncaught async errors gracefully without exposing raw traces to users.
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
  };
  PlatformDispatcher.instance.onError = (error, stackTrace) {
    return true;
  };
  ErrorWidget.builder = (details) => const Material(
        color: Color(0xFFF3F4F6),
        child: Center(
          child: Padding(
            padding: EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.error_outline_rounded,
                  size: 44,
                  color: Color(0xFFDC2626),
                ),
                SizedBox(height: 12),
                Text(
                  'Something went wrong displaying this section.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Please return to the previous screen or restart Helpria.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF475569),
                  ),
                ),
              ],
            ),
          ),
        ),
      );

  await FirebaseBootstrap.tryInitialize();
  runApp(const HelpriaApp());
}
