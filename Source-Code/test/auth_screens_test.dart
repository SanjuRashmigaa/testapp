import 'package:flutter_test/flutter_test.dart';
import 'package:helpria/providers/helpria_controller.dart';
import 'package:helpria/screens/login_screen.dart';
import 'package:helpria/screens/logout_screen.dart';
import 'package:helpria/services/auth_service.dart';
import 'package:helpria/services/local_storage_service.dart';
import 'package:helpria/app.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('LoginScreen validates empty fields and navigates to RegisterScreen',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthService(preferences: prefs);
    await auth.initialize();

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          authService: auth,
          onAuthenticated: () {},
        ),
      ),
    );

    await tester.tap(find.text('Sign In').last);
    await tester.pumpAndSettle();

    expect(find.text('Please enter your email address.'), findsOneWidget);
    expect(find.text('Please enter your password.'), findsOneWidget);

    await tester.ensureVisible(find.text('Create Account'));
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    expect(find.text('Join your neighborhood'), findsOneWidget);
  });

  testWidgets('Full register, authenticated shell, and logout confirmation flow',
      (tester) async {
    final prefs = await SharedPreferences.getInstance();
    final auth = AuthService(preferences: prefs);
    final controller = HelpriaController(
      storage: LocalStorageService(preferences: prefs),
    );
    await auth.initialize();
    await controller.initialize();

    await tester.pumpWidget(
      HelpriaApp(
        controller: controller,
        authService: auth,
        showSplash: false,
        requireAuth: true,
      ),
    );
    await tester.pumpAndSettle();

    // Unauthenticated users land on Sign In screen.
    expect(find.text('Sign In'), findsWidgets);

    // Go to RegisterScreen
    await tester.tap(find.text('Create Account'));
    await tester.pumpAndSettle();

    // Fill registration form
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Kavya Neighbor');
    await tester.enterText(fields.at(1), 'kavya@example.com');
    await tester.enterText(fields.at(2), '9876543210');
    await tester.enterText(fields.at(3), 'Oak Park');
    await tester.enterText(fields.at(4), 'Helpria123');
    await tester.enterText(fields.at(5), 'Helpria123');

    await tester.ensureVisible(find.byType(CheckboxListTile));
    await tester.tap(find.byType(CheckboxListTile));
    await tester.pump();

    await tester.ensureVisible(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.tap(find.widgetWithText(FilledButton, 'Create Account'));
    await tester.pumpAndSettle();

    expect(auth.isAuthenticated, isTrue);
    expect(find.text('Local Support Hub'), findsOneWidget);

    // Navigate to LogoutScreen directly and confirm logout
    await tester.pumpWidget(
      MaterialApp(
        home: LogoutScreen(
          authService: auth,
          onLoggedOut: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Sign out of Helpria?'), findsOneWidget);
    expect(find.text('kavya@example.com'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Log Out'));
    await tester.pumpAndSettle();
    expect(auth.isAuthenticated, isFalse);
  });
}
