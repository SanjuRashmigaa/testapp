import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/models/help_request.dart';
import 'package:helpria/models/user_profile.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/profile_screen.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:helpria/utils/validators.dart';
import 'package:helpria/widgets/user_avatar.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('UserProfile serializes avatarPresetId and optional photoUrl cleanly', () {
    const original = UserProfile(
      id: 'u-42',
      displayName: 'Priya S.',
      neighborhood: 'Oak Park',
      bio: 'Community helper',
      skills: ['Groceries & Errands'],
      avatarPresetId: 'helper',
      photoUrl: 'https://example.com/avatar.png',
    );
    final decoded = UserProfile.fromJson(original.toJson());
    expect(decoded.avatarPresetId, 'helper');
    expect(decoded.photoUrl, 'https://example.com/avatar.png');

    expect(Validators.validatePhotoUrl(''), isNull);
    expect(Validators.validatePhotoUrl('https://example.com/a.jpg'), isNull);
    expect(Validators.validatePhotoUrl('ftp://invalid.com/a.jpg'), isNotNull);
  });

  testWidgets(
      'ProfileScreen shows name, profile picture, location, request history, and edits profile',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await controller.initialize();

    await controller.createRequest(
      title: 'Need evening math tutoring',
      description: 'Looking for help reviewing algebra basics before Friday.',
      category: HelpCategory.tutoring,
      urgency: HelpUrgency.medium,
      neighborhood: 'Greenview Heights',
      timeframe: 'Tomorrow evening',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ListenableBuilder(
          listenable: controller,
          builder: (context, child) => ProfileScreen(controller: controller),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Name, profile picture, and location visible in header
    expect(find.text('Sanju Neighbor'), findsOneWidget);
    expect(find.byKey(const Key('profile-avatar')), findsOneWidget);
    expect(find.byType(UserAvatar), findsOneWidget);
    expect(find.text('Greenview Heights'), findsOneWidget);

    // Inline request history card shows posted request
    expect(find.text('My Request History'), findsOneWidget);
    expect(find.byKey(const Key('profile-request-history-list')), findsOneWidget);
    expect(find.text('Need evening math tutoring'), findsOneWidget);

    // Open Edit Profile sheet and update name, location, and avatar preset
    await tester.tap(find.byTooltip('Edit profile'));
    await tester.pumpAndSettle();

    expect(find.text('Choose profile picture'), findsOneWidget);

    final helperPreset = find.byKey(const Key('avatar-preset-helper'));
    await tester.ensureVisible(helperPreset);
    await tester.tap(helperPreset);
    await tester.pump();

    final nameField = find.byKey(const Key('edit-profile-name'));
    await tester.ensureVisible(nameField);
    await tester.enterText(nameField, 'Ananya K.');

    final locationField = find.byKey(const Key('edit-profile-location'));
    await tester.ensureVisible(locationField);
    await tester.enterText(locationField, 'Maple Avenue');

    final saveBtn = find.widgetWithText(FilledButton, 'Save Profile');
    await tester.ensureVisible(saveBtn);
    await tester.tap(saveBtn);
    await tester.pumpAndSettle();

    expect(controller.profile.displayName, 'Ananya K.');
    expect(controller.profile.neighborhood, 'Maple Avenue');
    expect(controller.profile.avatarPresetId, 'helper');
    expect(find.text('Ananya K.'), findsOneWidget);
    expect(find.text('Maple Avenue'), findsOneWidget);
  });
}
