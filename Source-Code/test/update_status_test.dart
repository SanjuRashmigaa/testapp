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

  test('only the requester can update status to Open, In Progress, or Completed',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final otherRequest = controller.requests.firstWhere(
      (r) => !controller.isOwnedByMe(r) && r.status == RequestStatus.open,
    );

    // Non-owner blocked
    expect(
      await controller.updateOwnRequestStatus(
        otherRequest.id,
        RequestStatus.completed,
      ),
      isFalse,
    );
    expect(
      controller.findRequestById(otherRequest.id)?.status,
      RequestStatus.open,
    );

    // Owner allowed through all 3 statuses
    final mine = await controller.createRequest(
      title: 'Need help fixing porch light',
      description: 'Bulb socket is high and I need a steady ladder.',
      category: HelpCategory.repairs,
      urgency: HelpUrgency.low,
      neighborhood: 'Greenview Heights',
      timeframe: 'This weekend',
    );

    expect(
      await controller.updateOwnRequestStatus(mine.id, RequestStatus.draft),
      isFalse,
    );
    expect(
      await controller.updateOwnRequestStatus(
        mine.id,
        RequestStatus.inProgress,
      ),
      isTrue,
    );
    expect(
      controller.findRequestById(mine.id)?.status,
      RequestStatus.inProgress,
    );
    expect(
      await controller.updateOwnRequestStatus(mine.id, RequestStatus.completed),
      isTrue,
    );
    expect(
      controller.findRequestById(mine.id)?.status,
      RequestStatus.completed,
    );
    expect(
      await controller.updateOwnRequestStatus(mine.id, RequestStatus.open),
      isTrue,
    );
    expect(controller.findRequestById(mine.id)?.status, RequestStatus.open);
  });

  testWidgets('requester can update status inline from Activity Posted tab',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final mine = await controller.createRequest(
      title: 'Need pickup from bus station',
      description: 'Arriving around 7 PM with two small bags.',
      category: HelpCategory.transport,
      urgency: HelpUrgency.medium,
      neighborhood: 'Greenview Heights',
      timeframe: 'Tonight',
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

    // Tap In Progress chip directly on the card
    await tester.tap(find.byKey(Key('card-status-${mine.id}-inProgress')));
    await tester.pumpAndSettle();
    expect(
      controller.findRequestById(mine.id)?.status,
      RequestStatus.inProgress,
    );

    // Tap Completed chip directly on the card
    await tester.tap(find.byKey(Key('card-status-${mine.id}-completed')));
    await tester.pumpAndSettle();
    expect(
      controller.findRequestById(mine.id)?.status,
      RequestStatus.completed,
    );
    expect(
      find.text('Request status updated to Completed.'),
      findsOneWidget,
    );
  });
}
