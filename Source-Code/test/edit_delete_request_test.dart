import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/activity_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('controller allows editing/deleting own requests and blocks non-owners',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final otherUsersRequest = controller.requests.firstWhere(
      (r) => !controller.isOwnedByMe(r),
    );

    // Non-owner cannot edit or delete
    expect(
      await controller.editOwnRequest(
        otherUsersRequest.copyWith(title: 'Hijacked title'),
      ),
      isFalse,
    );
    expect(await controller.deleteOwnRequest(otherUsersRequest.id), isFalse);
    expect(controller.findRequestById(otherUsersRequest.id), isNotNull);

    // Owner creates, edits, deletes, and restores
    final mine = await controller.createRequest(
      title: 'Need help moving bookshelf',
      description: 'Looking for one neighbor to help carry a wooden shelf.',
      category: HelpCategory.repairs,
      urgency: HelpUrgency.low,
      neighborhood: 'Greenview Heights',
      timeframe: 'Sunday',
    );

    final edited = await controller.editOwnRequest(
      mine.copyWith(
        title: 'Need two hands for bookshelf',
        urgency: HelpUrgency.medium,
      ),
    );
    expect(edited, isTrue);
    expect(
      controller.findRequestById(mine.id)?.title,
      'Need two hands for bookshelf',
    );
    expect(controller.findRequestById(mine.id)?.urgency, HelpUrgency.medium);

    final deleted = await controller.deleteOwnRequest(mine.id);
    expect(deleted, isTrue);
    expect(controller.findRequestById(mine.id), isNull);

    await controller.restoreRequest(mine);
    expect(controller.findRequestById(mine.id), isNotNull);
  });

  testWidgets('Activity Posted tab supports inline Edit and Delete with confirmation',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final created = await controller.createRequest(
      title: 'Borrow jumper cables',
      description: 'Need jumper cables for 15 minutes at Gate 1 parking.',
      category: HelpCategory.transport,
      urgency: HelpUrgency.high,
      neighborhood: 'Greenview Heights',
      timeframe: 'Today',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ListenableBuilder(
          listenable: controller,
          builder: (context, child) => ActivityScreen(
            controller: controller,
            onCreateTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Borrow jumper cables'), findsOneWidget);
    expect(find.byTooltip('Edit request'), findsOneWidget);
    expect(find.byTooltip('Delete request'), findsOneWidget);

    // Edit request inline
    await tester.tap(find.byTooltip('Edit request'));
    await tester.pumpAndSettle();
    expect(find.text('Edit Request'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('request-title-field')),
      'Borrow car jumper cables urgently',
    );
    final saveButton = find.byKey(const Key('submit-request-button'));
    await tester.ensureVisible(saveButton);
    await tester.tap(saveButton);
    await tester.pumpAndSettle();

    expect(
      controller.findRequestById(created.id)?.title,
      'Borrow car jumper cables urgently',
    );

    // Delete request via confirmation dialog
    await tester.tap(find.byTooltip('Delete request'));
    await tester.pumpAndSettle();
    expect(find.text('Delete request?'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Delete'));
    await tester.pumpAndSettle();

    expect(controller.findRequestById(created.id), isNull);
    expect(find.text('Request deleted.'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
  });
}
