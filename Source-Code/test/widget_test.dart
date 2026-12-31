import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/app.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets(
      'Helpria home dashboard renders five functionality cards and navigates tabs',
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
        showSplash: false,
        requireAuth: false,
      ),
    );
    await tester.pumpAndSettle();

    final homeList = find.byKey(const Key('home-dashboard-list'));

    // Verify five main functionality cards on Home Dashboard
    expect(find.text('Browse Help Requests'), findsOneWidget);
    expect(find.text('Post Request'), findsOneWidget);
    expect(find.text('Offer Help'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('My Activity'),
      150,
      scrollable: find.descendant(
        of: homeList,
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('My Activity'), findsOneWidget);
    expect(find.text('Profile & Safety'), findsOneWidget);

    // Verify all available community requests appear on Home as cards
    final firstAvailable = controller.filteredRequests.first;
    await tester.scrollUntilVisible(
      find.text('Community Help Requests'),
      150,
      scrollable: find.descendant(
        of: homeList,
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Community Help Requests'), findsOneWidget);
    expect(
      find.text('${controller.filteredRequests.length} requests available'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text(firstAvailable.title),
      150,
      scrollable: find.descendant(
        of: homeList,
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text(firstAvailable.title), findsOneWidget);

    // Scroll back up to top of Home Dashboard
    await tester.scrollUntilVisible(
      find.text('Offer Help'),
      -200,
      scrollable: find.descendant(
        of: homeList,
        matching: find.byType(Scrollable),
      ),
    );

    // Verify five bottom navigation items
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Requests'), findsOneWidget);
    expect(find.text('Post'), findsOneWidget);
    expect(find.text('Activity'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Navigate via bottom bar
    await tester.tap(find.text('Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Local Support Hub'), findsOneWidget);

    await tester.tap(find.text('Post'));
    await tester.pumpAndSettle();
    expect(find.text('Ask your community'), findsOneWidget);

    await tester.tap(find.text('Activity'));
    await tester.pumpAndSettle();
    expect(find.text('My Activity'), findsWidgets);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile & Safety'), findsOneWidget);

    // Jump back to Home and tap Offer Help card
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offer Help'));
    await tester.pumpAndSettle();
    expect(controller.openOnly, isTrue);
    expect(find.text('Local Support Hub'), findsOneWidget);
  });
}
