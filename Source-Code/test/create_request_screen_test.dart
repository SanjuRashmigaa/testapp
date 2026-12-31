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

    // Submit empty form to trigger validation
    final submitButton = find.byKey(const Key('submit-request-button'));
    await tester.scrollUntilVisible(
      submitButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    // Scroll back up to verify validation message on title field
    final titleField = find.byKey(const Key('request-title-field'));
    await tester.scrollUntilVisible(
      titleField,
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Please enter a brief title for your request.'), findsOneWidget);

    // Fill title and description
    await tester.enterText(titleField, 'Help carry drinking water cans');
    await tester.enterText(
      find.byKey(const Key('request-description-field')),
      'Need help moving two 20L water cans up to the second floor.',
    );

    // Select category chip (Elderly Care)
    final categoryChip = find.widgetWithText(ChoiceChip, 'Elderly Care');
    await tester.scrollUntilVisible(
      categoryChip,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(categoryChip);
    await tester.pumpAndSettle();

    // Select urgency level (High)
    final highSegment = find.text('High');
    await tester.scrollUntilVisible(
      highSegment,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(highSegment);
    await tester.pumpAndSettle();

    // Update location
    final locationField = find.byKey(const Key('request-location-field'));
    await tester.scrollUntilVisible(
      locationField,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.enterText(locationField, 'Maple Avenue, Block A');

    // Submit form
    await tester.scrollUntilVisible(
      submitButton,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(savedCalled, isTrue);
    final created = controller.myRequests.first;
    expect(created.title, 'Help carry drinking water cans');
    expect(created.category, HelpCategory.elderlyCare);
    expect(created.urgency, HelpUrgency.high);
    expect(created.neighborhood, 'Maple Avenue, Block A');
  });
}
