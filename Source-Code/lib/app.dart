import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'models/app_notification.dart';
import 'providers/helpria_controller.dart';
import 'screens/activity_screen.dart';
import 'screens/create_request_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/home_dashboard_screen.dart';
import 'screens/login_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/splash_screen.dart';
import 'services/auth_service.dart';
import 'theme/app_theme.dart';

class HelpriaApp extends StatefulWidget {
  const HelpriaApp({
    super.key,
    this.controller,
    this.authService,
    this.showSplash = true,
    this.requireAuth = true,
    this.splashDuration = const Duration(milliseconds: 2200),
  });

  final HelpriaController? controller;
  final AuthService? authService;
  final bool showSplash;
  final bool requireAuth;
  final Duration splashDuration;

  @override
  State<HelpriaApp> createState() => _HelpriaAppState();
}

class _HelpriaAppState extends State<HelpriaApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  late final HelpriaController _controller;
  late final AuthService _authService;
  late final bool _ownsController;
  late final bool _ownsAuthService;
  StreamSubscription<AppNotification>? _notificationSub;
  late bool _splashDone;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _ownsAuthService = widget.authService == null;
    _controller = widget.controller ?? HelpriaController();
    _authService = widget.authService ?? AuthService();
    _splashDone = !widget.showSplash;

    _notificationSub = _controller.notificationStream.listen((notification) {
      if (!_controller.settings.urgentAlertsEnabled) return;
      _messengerKey.currentState
        ?..clearSnackBars()
        ..showSnackBar(
          SnackBar(
            content: Text('${notification.title} — ${notification.body}'),
          ),
        );
    });

    if (_ownsController) {
      _controller.initialize();
    }
    if (_ownsAuthService) {
      _authService.initialize();
    }
  }

  @override
  void dispose() {
    _notificationSub?.cancel();
    if (_ownsController) {
      _controller.dispose();
    }
    if (_ownsAuthService) {
      _authService.dispose();
    }
    super.dispose();
  }

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  void _syncProfileFromAccount() {
    final account = _authService.currentAccount;
    if (account == null) return;
    _controller.updateProfile(
      _controller.profile.copyWith(
        displayName: account.fullName,
        neighborhood: account.neighborhood,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([_controller, _authService]),
      builder: (context, _) {
        final ready = _splashDone &&
            !_controller.isLoading &&
            (!widget.requireAuth || _authService.isInitialized);

        final needsAuth = widget.requireAuth && !_authService.isAuthenticated;

        Widget currentScreen;
        if (!ready) {
          currentScreen = SplashScreen(
            key: const ValueKey('helpria-splash'),
            duration: widget.splashDuration,
            onFinished: () {
              if (mounted) {
                setState(() => _splashDone = true);
              }
            },
          );
        } else if (needsAuth) {
          currentScreen = LoginScreen(
            key: const ValueKey('helpria-login'),
            authService: _authService,
            onAuthenticated: () {
              _syncProfileFromAccount();
              setState(() => _selectedIndex = 0);
            },
          );
        } else {
          final destinations = <Widget>[
            HomeDashboardScreen(
              controller: _controller,
              onBrowseRequests: () => _goToTab(1),
              onPostRequest: () => _goToTab(2),
              onOfferHelp: () {
                _controller.clearFilters();
                _controller.setOpenOnly(true);
                _goToTab(1);
              },
              onOpenActivity: () => _goToTab(3),
              onOpenProfile: () => _goToTab(4),
            ),
            FeedScreen(
              controller: _controller,
              onCreateTap: () => _goToTab(2),
            ),
            CreateRequestScreen(
              controller: _controller,
              onSaved: () => _goToTab(1),
            ),
            ActivityScreen(
              controller: _controller,
              onCreateTap: () => _goToTab(2),
            ),
            ProfileScreen(
              controller: _controller,
              authService: widget.requireAuth ? _authService : null,
            ),
          ];

          currentScreen = Scaffold(
            key: const ValueKey('helpria-shell'),
            body: Column(
              children: [
                if (_controller.lastError != null)
                  MaterialBanner(
                    backgroundColor: const Color(0xFFFEE2E2),
                    leading: const Icon(
                      Icons.error_outline_rounded,
                      color: Color(0xFFDC2626),
                    ),
                    content: Text(
                      _controller.lastError!.message,
                      style: const TextStyle(
                        color: Color(0xFF991B1B),
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: _controller.clearError,
                        child: const Text('Dismiss'),
                      ),
                      TextButton(
                        onPressed: _controller.initialize,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: destinations,
                  ),
                ),
              ],
            ),
            bottomNavigationBar: Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: Theme.of(context).colorScheme.outlineVariant,
                  ),
                ),
              ),
              child: NavigationBar(
                selectedIndex: _selectedIndex,
                onDestinationSelected: _goToTab,
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.home_outlined),
                    selectedIcon: Icon(Icons.home_rounded),
                    label: 'Home',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore_rounded),
                    label: 'Requests',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.add_circle_outline_rounded),
                    selectedIcon: Icon(Icons.add_circle_rounded),
                    label: 'Post',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.volunteer_activism_outlined),
                    selectedIcon: Icon(Icons.volunteer_activism_rounded),
                    label: 'Activity',
                  ),
                  NavigationDestination(
                    icon: Icon(Icons.person_outline_rounded),
                    selectedIcon: Icon(Icons.person_rounded),
                    label: 'Profile',
                  ),
                ],
              ),
            ),
          );
        }

        return MaterialApp(
          scaffoldMessengerKey: _messengerKey,
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.settings.themeMode,
          home: AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOut,
            switchOutCurve: Curves.easeIn,
            child: currentScreen,
          ),
        );
      },
    );
  }
}
