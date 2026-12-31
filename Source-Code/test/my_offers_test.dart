import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/help_offer.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/my_offers_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('MyOffersScreen displays submitted offers, filters by status, and withdraws',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    // Verify empty state initially
    await tester.pumpWidget(
      MaterialApp(home: MyOffersScreen(controller: controller)),
    );
    await tester.pumpAndSettle();
    expect(find.text('No offers submitted yet'), findsOneWidget);

    // Submit an offer on an open request
    final target = controller.requests.firstWhere(
      (r) => !controller.isOwnedByMe(r) && r.status == RequestStatus.open,
    );
    final offer = await controller.submitOffer(
      requestId: target.id,
      message: 'Happy to pick up and deliver before 6 PM.',
    );
    await tester.pumpAndSettle();

    expect(find.text(target.title), findsOneWidget);
    expect(
      find.text('Happy to pick up and deliver before 6 PM.'),
      findsOneWidget,
    );

    // Filter to Accepted (none yet)
    await tester.tap(find.widgetWithText(FilterChip, 'Accepted'));
    await tester.pumpAndSettle();
    expect(find.text('No accepted offers'), findsOneWidget);

    // Back to All
    await tester.tap(find.text('Show all offers'));
    await tester.pumpAndSettle();
    expect(find.text(target.title), findsOneWidget);

    // Withdraw offer from My Offers page
    await tester.tap(find.byKey(Key('my-offer-withdraw-${offer.id}')));
    await tester.pumpAndSettle();

    expect(controller.myOffers.first.status, OfferStatus.withdrawn);
    expect(find.text('Your offer was withdrawn.'), findsOneWidget);
  });
}
