import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/home_dashboard_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Home search bar filters help requests by title and category',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: HomeDashboardScreen(
          controller: controller,
          onBrowseRequests: () {},
          onPostRequest: () {},
          onOfferHelp: () {},
          onOpenActivity: () {},
          onOpenProfile: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final homeList = find.byKey(const Key('home-dashboard-list'));
    await tester.drag(homeList, const Offset(0, -500));
    await tester.pumpAndSettle();

    final searchBar = find.byKey(const Key('home-search-bar'));
    await tester.ensureVisible(searchBar);

    // Search by title
    await tester.enterText(searchBar, 'tarpaulin');
    await tester.pumpAndSettle();
    expect(find.text('1 request available'), findsOneWidget);

    // Clear search
    await tester.tap(find.byKey(const Key('home-search-clear')));
    await tester.pumpAndSettle();
    expect(
      find.text('${controller.requests.length} requests available'),
      findsOneWidget,
    );

    // Search by category label
    await tester.enterText(searchBar, 'Medical');
    await tester.pumpAndSettle();
    expect(find.text('1 request available'), findsOneWidget);

    // Unmatched search shows empty state with Clear search action
    await tester.enterText(searchBar, 'zzzz-no-match');
    await tester.pumpAndSettle();
    expect(find.text('No matching requests'), findsOneWidget);

    await tester.drag(homeList, const Offset(0, -180));
    await tester.pumpAndSettle();
    final clearAction = find.text('Clear search');
    await tester.tap(clearAction);
    await tester.pumpAndSettle();
    expect(
      find.text('${controller.requests.length} requests available'),
      findsOneWidget,
    );
  });
}
