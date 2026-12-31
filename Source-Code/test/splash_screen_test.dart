import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/app.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:helpria/widgets/helpria_logo.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Splash screen displays Helpria logo and tagline then navigates to feed',
      (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    await tester.pumpWidget(
      HelpriaApp(
        controller: controller,
        showSplash: true,
        requireAuth: false,
        splashDuration: const Duration(milliseconds: 250),
      ),
    );

    // Advance one frame to show splash screen content.
    await tester.pump();
    expect(find.byType(HelpriaLogo), findsOneWidget);
    expect(find.text('Helpria'), findsOneWidget);
    expect(find.text('Connect , Help , Support.'), findsOneWidget);

    // Advance past splash duration and transition animation.
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    expect(find.text('Local Support Hub'), findsOneWidget);
    expect(find.text('Feed'), findsOneWidget);
  });
}
