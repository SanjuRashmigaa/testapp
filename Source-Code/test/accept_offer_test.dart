import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/help_offer.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/request_detail_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('non-owners cannot accept, decline, or complete offers', () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final otherRequest = controller.requests.firstWhere(
      (r) => !controller.isOwnedByMe(r) && r.status == RequestStatus.open,
    );
    final offer = await controller.submitOffer(
      requestId: otherRequest.id,
      message: 'Happy to assist with this today.',
    );

    expect(
      await controller.acceptOffer(
        requestId: otherRequest.id,
        offerId: offer.id,
      ),
      isFalse,
    );
    expect(
      await controller.declineOffer(
        requestId: otherRequest.id,
        offerId: offer.id,
      ),
      isFalse,
    );
    expect(
      await controller.completeOffer(
        requestId: otherRequest.id,
        offerId: offer.id,
      ),
      isFalse,
    );
  });

  testWidgets('requester can view, accept, and mark community offers completed',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final myReq = await controller.createRequest(
      title: 'Need help setting up Wi-Fi router',
      description: 'My home router stopped connecting after a power outage.',
      category: HelpCategory.repairs,
      urgency: HelpUrgency.medium,
      neighborhood: 'Greenview Heights',
      timeframe: 'This evening',
    );

    // Simulate incoming community offer from another neighbor
    final offer = await controller.submitOffer(
      requestId: myReq.id,
      message: 'I work in networking and can stop by at 6 PM.',
    );
    // Reset request back to open to verify Accept moves it to In Progress
    await controller.updateRequestStatus(myReq.id, RequestStatus.open);

    expect(controller.pendingOffersOnMyRequests, 1);

    await tester.pumpWidget(
      MaterialApp(
        home: RequestDetailScreen(
          requestId: myReq.id,
          controller: controller,
        ),
      ),
    );
    await tester.pumpAndSettle();

    final listView = find.byType(ListView).first;
    await tester.drag(listView, const Offset(0, -650));
    await tester.pumpAndSettle();

    expect(
      find.text('I work in networking and can stop by at 6 PM.'),
      findsOneWidget,
    );
    expect(find.byKey(Key('accept-offer-${offer.id}')), findsOneWidget);
    expect(find.byKey(Key('decline-offer-${offer.id}')), findsOneWidget);

    // Accept the offer
    await tester.tap(find.byKey(Key('accept-offer-${offer.id}')));
    await tester.pumpAndSettle();

    expect(
      controller.offersForRequest(myReq.id).first.status,
      OfferStatus.accepted,
    );
    expect(
      controller.findRequestById(myReq.id)?.status,
      RequestStatus.inProgress,
    );

    // Mark help completed
    final completeBtn = find.byKey(Key('complete-offer-${offer.id}'));
    expect(completeBtn, findsOneWidget);
    await tester.tap(completeBtn);
    await tester.pumpAndSettle();

    expect(
      controller.offersForRequest(myReq.id).first.status,
      OfferStatus.completed,
    );
    expect(
      controller.findRequestById(myReq.id)?.status,
      RequestStatus.completed,
    );
  });
}
