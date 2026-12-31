import 'package:material_ui/material_ui.dart';

import 'core/constants.dart';
import 'providers/helpria_controller.dart';
import 'screens/activity_screen.dart';
import 'screens/create_request_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/profile_screen.dart';
import 'theme/app_theme.dart';

class HelpriaApp extends StatefulWidget {
  const HelpriaApp({super.key, this.controller});

  final HelpriaController? controller;

  @override
  State<HelpriaApp> createState() => _HelpriaAppState();
}

class _HelpriaAppState extends State<HelpriaApp> {
  late final HelpriaController _controller;
  late final bool _ownsController;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? HelpriaController();
    if (_ownsController) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _goToTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final destinations = <Widget>[
          FeedScreen(
            controller: _controller,
            onCreateTap: () => _goToTab(1),
          ),
          CreateRequestScreen(
            controller: _controller,
            onSaved: () => _goToTab(0),
          ),
          ActivityScreen(
            controller: _controller,
            onCreateTap: () => _goToTab(1),
          ),
          ProfileScreen(controller: _controller),
        ];

        return MaterialApp(
          title: AppConstants.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: _controller.settings.themeMode,
          home: Scaffold(
            body: _controller.isLoading
                ? const Center(child: CircularProgressIndicator())
                : IndexedStack(
                    index: _selectedIndex,
                    children: destinations,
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
                    icon: Icon(Icons.explore_outlined),
                    selectedIcon: Icon(Icons.explore_rounded),
                    label: 'Feed',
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
          ),
        );
      },
    );
  }
}
