import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/feed_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('controller filters independently and combined by location, category, urgency, and status',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    expect(controller.availableLocations, isNotEmpty);

    // 1. Location filter
    controller.setLocationFilter('Greenview Heights');
    expect(controller.activeFilterCount, 1);
    expect(
      controller.filteredRequests
          .every((r) => r.neighborhood == 'Greenview Heights'),
      isTrue,
    );

    // 2. Category filter
    controller.clearFilters();
    controller.setCategoryFilter(HelpCategory.medical);
    expect(controller.activeFilterCount, 1);
    expect(
      controller.filteredRequests.every((r) => r.category == HelpCategory.medical),
      isTrue,
    );

    // 3. Urgency filter
    controller.clearFilters();
    controller.setUrgencyFilter(HelpUrgency.urgent);
    expect(controller.activeFilterCount, 1);
    expect(
      controller.filteredRequests.every((r) => r.urgency == HelpUrgency.urgent),
      isTrue,
    );

    // 4. Request status filter
    controller.clearFilters();
    controller.setStatusFilter(RequestStatus.completed);
    expect(controller.activeFilterCount, 1);
    expect(controller.filteredRequests, isNotEmpty);
    expect(
      controller.filteredRequests.every((r) => r.status == RequestStatus.completed),
      isTrue,
    );

    // Combined filter: Location + Status + Urgency
    controller.clearFilters();
    controller.setLocationFilter('Greenview Heights');
    controller.setStatusFilter(RequestStatus.open);
    controller.setUrgencyFilter(HelpUrgency.urgent);
    expect(controller.activeFilterCount, 3);
    expect(controller.filteredRequests.length, 1);
    expect(controller.filteredRequests.first.category, HelpCategory.medical);

    // Reset all
    controller.clearFilters();
    expect(controller.activeFilterCount, 0);
    expect(controller.filteredRequests.length, controller.requests.length);
  });

  testWidgets('FeedScreen opens 4-filter sheet and displays removable active filter chips',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: ListenableBuilder(
          listenable: controller,
          builder: (context, child) => FeedScreen(
            controller: controller,
            onCreateTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Open filter sheet
    await tester.tap(find.byTooltip('Filter options'));
    await tester.pumpAndSettle();

    expect(find.text('Filter Requests'), findsOneWidget);
    expect(find.text('Location'), findsOneWidget);
    expect(find.text('Category'), findsOneWidget);

    // Scroll inside the filter sheet to view Urgency Level and Request Status
    final sheetList = find.byKey(const Key('filter-sheet-list'));
    await tester.drag(sheetList, const Offset(0, -350));
    await tester.pumpAndSettle();
    expect(find.text('Urgency Level'), findsOneWidget);

    await tester.drag(sheetList, const Offset(0, -250));
    await tester.pumpAndSettle();
    expect(find.text('Request Status'), findsOneWidget);

    // Apply Urgency = Urgent and close sheet
    final urgentChip = find.widgetWithText(ChoiceChip, 'Urgent');
    await tester.ensureVisible(urgentChip);
    await tester.tap(urgentChip);
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('filter-apply-button')));
    await tester.pumpAndSettle();

    expect(controller.selectedUrgency, HelpUrgency.urgent);
    expect(find.text('Urgency: Urgent'), findsOneWidget);
  });
}
