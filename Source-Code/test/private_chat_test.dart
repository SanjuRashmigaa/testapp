import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/private_chat_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('private messaging is blocked until offer is accepted and restricted to participants',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final myReq = await controller.createRequest(
      title: 'Pick up printer ink cartridge',
      description: 'Need a black ink cartridge dropped off before 5 PM.',
      category: HelpCategory.groceries,
      urgency: HelpUrgency.low,
      neighborhood: 'Greenview Heights',
      timeframe: 'Today',
    );

    final offer = await controller.submitOffer(
      requestId: myReq.id,
      message: 'Passing by the shop at 4 PM.',
    );

    // Still pending -> messaging blocked
    expect(controller.canMessageForOffer(offer), isFalse);
    expect(
      await controller.sendMessage(
        requestId: myReq.id,
        offerId: offer.id,
        body: 'Should be rejected',
      ),
      isNull,
    );

    // Seeded offer owned by two other neighbors -> blocked for local user
    final otherAccepted = controller.offers.firstWhere(
      (o) => o.helperId != controller.profile.id && o.id != offer.id,
    );
    expect(controller.canMessageForOffer(otherAccepted), isFalse);

    // Accept offer -> messaging allowed
    await controller.acceptOffer(requestId: myReq.id, offerId: offer.id);
    final acceptedOffer = controller.findOfferById(offer.id)!;
    expect(controller.canMessageForOffer(acceptedOffer), isTrue);

    final sent = await controller.sendMessage(
      requestId: myReq.id,
      offerId: offer.id,
      body: 'Thanks! Please leave it with Block B security.',
    );
    expect(sent, isNotNull);
    expect(controller.messagesForOffer(offer.id).length, 1);
  });

  testWidgets('PrivateChatScreen sends and renders private messages',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final myReq = await controller.createRequest(
      title: 'Borrow folding chairs',
      description: 'Hosting a small study group and need 4 chairs.',
      category: HelpCategory.repairs,
      urgency: HelpUrgency.low,
      neighborhood: 'Greenview Heights',
      timeframe: 'Saturday',
    );

    final offer = await controller.submitOffer(
      requestId: myReq.id,
      message: 'I have 4 extra chairs you can borrow.',
    );
    await controller.acceptOffer(requestId: myReq.id, offerId: offer.id);

    await tester.pumpWidget(
      MaterialApp(
        home: PrivateChatScreen(
          controller: controller,
          requestId: myReq.id,
          offerId: offer.id,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Start coordinating safely'), findsOneWidget);
    expect(find.text('Borrow folding chairs'), findsOneWidget);

    await tester.enterText(
      find.byKey(const Key('chat-message-input')),
      'See you at 10 AM near the main lobby!',
    );
    await tester.tap(find.byKey(const Key('chat-send-button')));
    await tester.pumpAndSettle();

    expect(
      find.text('See you at 10 AM near the main lobby!'),
      findsOneWidget,
    );
  });
}
