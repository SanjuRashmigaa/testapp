import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/request_tracking_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('records persistent status history across create, offer, accept, and complete',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final req = await controller.createRequest(
      title: 'Pick up drinking water filter',
      description: 'Need a replacement filter cartridge from the hardware store.',
      category: HelpCategory.repairs,
      urgency: HelpUrgency.medium,
      neighborhood: 'Greenview Heights',
      timeframe: 'Today',
    );
    expect(controller.historyForRequest(req.id).length, 1);

    final offer = await controller.submitOffer(
      requestId: req.id,
      message: 'Going past the store in 30 minutes.',
    );
    await controller.acceptOffer(requestId: req.id, offerId: offer.id);
    await controller.completeOffer(requestId: req.id, offerId: offer.id);

    final entries = controller.historyForRequest(req.id);
    expect(entries.length, greaterThanOrEqualTo(4));
    expect(entries.first.status, RequestStatus.completed);
    expect(entries.last.status, RequestStatus.open);
  });

  testWidgets('RequestTrackingScreen filters requests and expands history timeline',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final req = await controller.createRequest(
      title: 'Assemble study desk',
      description: 'Need an extra hand holding pieces for 20 minutes.',
      category: HelpCategory.repairs,
      urgency: HelpUrgency.low,
      neighborhood: 'Greenview Heights',
      timeframe: 'Saturday',
    );
    await controller.updateOwnRequestStatus(req.id, RequestStatus.inProgress);

    await tester.pumpWidget(
      MaterialApp(home: RequestTrackingScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Request Tracking'), findsOneWidget);

    // Filter to My Requests
    await tester.tap(find.text('My Requests'));
    await tester.pumpAndSettle();
    expect(find.text('Assemble study desk'), findsOneWidget);

    // Expand history timeline
    await tester.tap(find.byKey(Key('toggle-history-${req.id}')));
    await tester.pumpAndSettle();

    expect(
      find.text('Status changed from Open to In Progress'),
      findsOneWidget,
    );
    expect(find.text('Posted and published as Open'), findsOneWidget);
  });
}
