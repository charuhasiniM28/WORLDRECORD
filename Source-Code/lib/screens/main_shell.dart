import 'package:material_ui/material_ui.dart';

import '../models/auth_user.dart';
import '../providers/learning_controller.dart';
import '../providers/settings_controller.dart';
import 'dictionary_screen.dart';
import 'home_screen.dart';
import 'practice_screen.dart';
import 'profile_screen.dart';
import 'saved_screen.dart';

/// Root 5-tab navigation shell hosting Home, Dictionary, Practice, Saved,
/// and Profile sections inside an [IndexedStack] to preserve tab state.
class MainShell extends StatefulWidget {
  const MainShell({
    super.key,
    required this.learningController,
    this.settingsController,
    this.session,
    this.isDarkMode = false,
    this.initialIndex = 0,
    this.onToggleTheme,
    this.onReplayOnboarding,
    this.onOpenLogin,
    this.onLogout,
  });

  final LearningController learningController;
  final AppSettingsController? settingsController;
  final AuthSession? session;
  final bool isDarkMode;
  final int initialIndex;
  final VoidCallback? onToggleTheme;
  final VoidCallback? onReplayOnboarding;
  final VoidCallback? onOpenLogin;
  final VoidCallback? onLogout;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _selectTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeScreen(
        session: widget.session,
        learningController: widget.learningController,
        onToggleTheme: widget.onToggleTheme,
        onReplayOnboarding: widget.onReplayOnboarding,
        onOpenLogin: widget.onOpenLogin,
        onLogout: widget.onLogout,
        onOpenSaved: () => _selectTab(3),
      ),
      DictionaryScreen(controller: widget.learningController),
      PracticeScreen(controller: widget.learningController),
      SavedScreen(
        controller: widget.learningController,
        onBrowseDictionary: () => _selectTab(1),
      ),
      ProfileScreen(
        learningController: widget.learningController,
        settingsController: widget.settingsController,
        session: widget.session,
        isDarkMode: widget.isDarkMode,
        onToggleTheme: widget.onToggleTheme,
        onReplayOnboarding: widget.onReplayOnboarding,
        onOpenLogin: widget.onOpenLogin,
        onLogout: widget.onLogout,
        onOpenSaved: () => _selectTab(3),
      ),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: pages,
      ),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.learningController,
        builder: (context, _) {
          final savedCount = widget.learningController.stats.savedWords;
          return NavigationBar(
            selectedIndex: _selectedIndex,
            onDestinationSelected: _selectTab,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: 'Dictionary',
              ),
              const NavigationDestination(
                icon: Icon(Icons.quiz_outlined),
                selectedIcon: Icon(Icons.quiz_rounded),
                label: 'Practice',
              ),
              NavigationDestination(
                icon: Badge.count(
                  count: savedCount,
                  isLabelVisible: savedCount > 0,
                  child: const Icon(Icons.bookmark_border_rounded),
                ),
                selectedIcon: Badge.count(
                  count: savedCount,
                  isLabelVisible: savedCount > 0,
                  child: const Icon(Icons.bookmark_rounded),
                ),
                label: 'Saved',
              ),
              const NavigationDestination(
                icon: Icon(Icons.person_outline_rounded),
                selectedIcon: Icon(Icons.person_rounded),
                label: 'Profile',
              ),
            ],
          );
        },
      ),
    );
  }
}
