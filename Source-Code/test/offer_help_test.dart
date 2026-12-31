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

  testWidgets('Every available help request displays an Offer Help button that submits and withdraws',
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

    // First request in feed is an available open urgent request
    final target = controller.filteredRequests.firstWhere(
      (r) => !controller.isOwnedByMe(r) && r.status == RequestStatus.open,
    );

    final feedScroll = find.byType(CustomScrollView).first;
    await tester.drag(feedScroll, const Offset(0, -260));
    await tester.pumpAndSettle();

    final offerButtons = find.widgetWithText(FilledButton, 'Offer Help');
    expect(offerButtons, findsWidgets);

    // Tap Offer Help directly on the card
    await tester.tap(offerButtons.first);
    await tester.pumpAndSettle();

    // Submit validated offer message
    expect(find.byKey(const Key('offer-message-field')), findsOneWidget);
    await tester.enterText(
      find.byKey(const Key('offer-message-field')),
      'I can pick this up right now and drop it off safely.',
    );
    await tester.tap(find.byKey(const Key('send-offer-button')));
    await tester.pumpAndSettle();

    expect(controller.hasActiveOfferFromMe(target.id), isTrue);
    expect(
      controller.findRequestById(target.id)?.status,
      RequestStatus.inProgress,
    );
    expect(find.text('Offering Help • Withdraw'), findsWidgets);

    // Withdraw directly from the card button
    final withdrawButton =
        find.widgetWithText(OutlinedButton, 'Offering Help • Withdraw').first;
    await tester.ensureVisible(withdrawButton);
    await tester.tap(withdrawButton);
    await tester.pumpAndSettle();

    expect(controller.hasActiveOfferFromMe(target.id), isFalse);
    expect(controller.findRequestById(target.id)?.status, RequestStatus.open);
  });
}
