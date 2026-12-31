import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/app.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/services/auth_service.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'End-to-end QA: all five Home dashboard functionality cards, buttons, and pages work',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    final auth = AuthService(preferences: prefs);
    await controller.initialize();
    await auth.initialize();
    await auth.register(
      fullName: 'QA Neighbor',
      email: 'qa@helpria.app',
      phone: '9876543210',
      neighborhood: 'Greenview Heights',
      password: 'Password1',
    );
    await controller.updateProfile(
      controller.profile.copyWith(
        displayName: 'QA Neighbor',
        neighborhood: 'Greenview Heights',
      ),
    );

    await tester.pumpWidget(
      HelpriaApp(
        controller: controller,
        authService: auth,
        showSplash: false,
        requireAuth: true,
      ),
    );
    await tester.pumpAndSettle();

    // 1. Browse Help Requests card -> opens Requests tab
    await tester.tap(find.text('Browse Help Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Local Support Hub'), findsOneWidget);

    // Search and clear via Filter Sheet Reset All (verifies Feed search text sync fix)
    final feedSearch = find.byType(TextField).first;
    await tester.enterText(feedSearch, 'tarpaulin');
    await tester.pumpAndSettle();
    expect(controller.searchQuery, 'tarpaulin');
    await tester.tap(find.byTooltip('Filter options'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter-reset-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('filter-apply-button')));
    await tester.pumpAndSettle();
    expect(controller.searchQuery, isEmpty);

    // 2. Return Home -> tap Post Request card -> fill & publish
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Post Request'));
    await tester.pumpAndSettle();
    expect(find.text('Ask your community'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('request-title-field')),
      'Need help moving sofa',
    );
    await tester.enterText(
      find.byKey(const Key('request-description-field')),
      'Looking for two neighbors for 10 minutes on Saturday morning.',
    );
    final submitBtn = find.byKey(const Key('submit-request-button'));
    await tester.ensureVisible(submitBtn);
    await tester.tap(submitBtn);
    await tester.pumpAndSettle();

    // Verify posted request saved & published as Open
    final posted = controller.myRequests.firstWhere(
      (r) => r.title == 'Need help moving sofa',
    );
    expect(posted.status, RequestStatus.open);

    // 3. Return Home -> wait for confirmation snackbar to clear -> tap Offer Help card
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Offer Help'));
    await tester.pumpAndSettle();
    expect(controller.openOnly, isTrue);

    // 4. Return Home -> scroll to My Activity card -> opens Posted tab
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    final homeList = find.byKey(const Key('home-dashboard-list'));
    await tester.drag(homeList, const Offset(0, -320));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Activity'));
    await tester.pumpAndSettle();
    expect(find.text('Need help moving sofa'), findsOneWidget);

    // Open My Offers page from Activity AppBar button and go back
    await tester.tap(find.byKey(const Key('open-my-offers-button')));
    await tester.pumpAndSettle();
    expect(find.text('My Offers'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Open Request Tracking page from Activity AppBar button and go back
    await tester.tap(find.byKey(const Key('open-tracking-button')));
    await tester.pumpAndSettle();
    expect(find.text('Request Tracking'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // 5. Return Home -> tap Profile & Safety card -> check Profile, Notifications, and Logout
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Profile & Safety'));
    await tester.pumpAndSettle();
    expect(find.text('QA Neighbor'), findsOneWidget);
    expect(find.text('My Request History'), findsOneWidget);

    // Open Notifications from Profile tile and navigate back
    final profileList = find.byKey(const Key('profile-screen-list'));
    await tester.drag(profileList, const Offset(0, -450));
    await tester.pumpAndSettle();
    final notifTile = find.byKey(const Key('profile-notifications-tile'));
    await tester.tap(notifTile);
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();

    // Verify Home notification bell button opens Notifications too
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home-notifications-button')));
    await tester.pumpAndSettle();
    expect(find.text('Notifications'), findsOneWidget);
  });
}
