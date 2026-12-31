import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/app.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Helpria shell renders feed and navigates across tabs', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    await tester.pumpWidget(
      HelpriaApp(
        controller: controller,
        showSplash: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Helpria'), findsOneWidget);
    expect(find.text('Local Support Hub'), findsOneWidget);
    expect(find.text('Feed'), findsOneWidget);
    expect(find.text('Post'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('Ask your community'), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('My Activity'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Safety'), findsOneWidget);
  });
}
