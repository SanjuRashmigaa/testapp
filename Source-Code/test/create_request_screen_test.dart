import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/create_request_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
      'Help request form validates required fields and creates request with all 5 fields',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();
    var savedCalled = false;

    await tester.pumpWidget(
      MaterialApp(
        home: CreateRequestScreen(
          controller: controller,
          onSaved: () => savedCalled = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Submit empty form to trigger validation even for off-screen top fields
    final submitButton = find.byKey(const Key('submit-request-button'));
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(
      find.text('Please enter a brief title for your request.'),
      findsOneWidget,
    );
    expect(
      find.text('Please describe what kind of help is needed.'),
      findsOneWidget,
    );

    // Fill title and description
    final titleField = find.byKey(const Key('request-title-field'));
    await tester.ensureVisible(titleField);
    await tester.enterText(titleField, 'Help carry drinking water cans');
    await tester.enterText(
      find.byKey(const Key('request-description-field')),
      'Need help moving two 20L water cans up to the second floor.',
    );

    // Select category chip (Elderly Care)
    final categoryChip = find.widgetWithText(ChoiceChip, 'Elderly Care');
    await tester.ensureVisible(categoryChip);
    await tester.tap(categoryChip);
    await tester.pumpAndSettle();

    // Select urgency level (High)
    final highSegment = find.text('High');
    await tester.ensureVisible(highSegment);
    await tester.tap(highSegment);
    await tester.pumpAndSettle();

    // Update location
    final locationField = find.byKey(const Key('request-location-field'));
    await tester.ensureVisible(locationField);
    await tester.enterText(locationField, 'Maple Avenue, Block A');

    // Submit form
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(savedCalled, isTrue);
    final created = controller.myRequests.first;
    expect(created.title, 'Help carry drinking water cans');
    expect(created.category, HelpCategory.elderlyCare);
    expect(created.urgency, HelpUrgency.high);
    expect(created.status, RequestStatus.open);
    expect(created.neighborhood, 'Maple Avenue, Block A');
  });

  testWidgets('Save as Draft saves privately and stays out of public feed',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: CreateRequestScreen(
          controller: controller,
          onSaved: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byKey(const Key('request-title-field')),
      'Borrow folding ladder',
    );
    await tester.enterText(
      find.byKey(const Key('request-description-field')),
      'Need a small step ladder for fixing a curtain rod this Sunday.',
    );

    final draftButton = find.byKey(const Key('save-draft-button'));
    await tester.ensureVisible(draftButton);
    await tester.tap(draftButton);
    await tester.pumpAndSettle();

    final draft = controller.myRequests.firstWhere(
      (r) => r.title == 'Borrow folding ladder',
    );
    expect(draft.status, RequestStatus.draft);
    expect(
      controller.filteredRequests.any((r) => r.id == draft.id),
      isFalse,
    );

    await controller.publishRequest(draft.id);
    expect(
      controller.filteredRequests.any((r) => r.id == draft.id),
      isTrue,
    );
  });
}
