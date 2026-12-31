import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/app_notification.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/notifications_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('generates notifications on accepted offer and new message, tracks unread state',
      () async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final emitted = <NotificationType>[];
    final sub = controller.notificationStream.listen((n) => emitted.add(n.type));

    final myReq = await controller.createRequest(
      title: 'Need help watering balcony plants',
      description: 'Traveling for three days and need a quick evening check.',
      category: HelpCategory.elderlyCare,
      urgency: HelpUrgency.low,
      neighborhood: 'Greenview Heights',
      timeframe: 'This week',
    );
    final offer = await controller.submitOffer(
      requestId: myReq.id,
      message: 'Happy to water your plants every evening.',
    );

    await controller.acceptOffer(requestId: myReq.id, offerId: offer.id);
    await controller.receiveMessage(
      requestId: myReq.id,
      offerId: offer.id,
      senderId: 'helper-9',
      senderName: 'Divya N.',
      body: 'Great! I will come around 6 PM tomorrow.',
    );
    await Future<void>.delayed(Duration.zero);

    expect(controller.notifications.length, 2);
    expect(controller.unreadNotificationsCount, 2);
    expect(emitted, [
      NotificationType.offerAccepted,
      NotificationType.newMessage,
    ]);

    await controller.markNotificationRead(controller.notifications.first.id);
    expect(controller.unreadNotificationsCount, 1);

    await controller.markAllNotificationsRead();
    expect(controller.unreadNotificationsCount, 0);

    await sub.cancel();
    controller.dispose();
  });

  testWidgets('NotificationsScreen renders alerts, filters unread, and marks all read',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    final myReq = await controller.createRequest(
      title: 'Borrow small toolbox',
      description: 'Need a screwdriver set for fixing a cabinet hinge.',
      category: HelpCategory.repairs,
      urgency: HelpUrgency.low,
      neighborhood: 'Greenview Heights',
      timeframe: 'Today',
    );
    final offer = await controller.submitOffer(
      requestId: myReq.id,
      message: 'I have a complete toolbox ready.',
    );
    await controller.acceptOffer(requestId: myReq.id, offerId: offer.id);
    await controller.receiveMessage(
      requestId: myReq.id,
      offerId: offer.id,
      senderId: 'helper-5',
      senderName: 'Arjun K.',
      body: 'Dropping the toolbox at your gate now.',
    );

    await tester.pumpWidget(
      MaterialApp(home: NotificationsScreen(controller: controller)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications (2)'), findsOneWidget);
    expect(find.text('Offer accepted!'), findsOneWidget);
    expect(find.text('New message from Arjun K.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('notifications-mark-all-read')));
    await tester.pumpAndSettle();
    expect(controller.unreadNotificationsCount, 0);
    expect(find.text('Notifications'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilterChip, 'Unread (0)'));
    await tester.pumpAndSettle();
    expect(find.text('No unread notifications'), findsOneWidget);
  });
}
