// P1 (D-3): the four main screens and the bar that switches between them.
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../cage/cage_list_screen.dart';
import '../library/library_screen.dart';
import 'daily_list_screen.dart';
import 'flock_list_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _screens = [
    CageListScreen(),
    FlockListScreen(),
    DailyListScreen(),
    LibraryScreen(),
  ];

  var _tab = 0;

  /// A screen is built when first opened, then kept with its day and scroll.
  final _opened = {0};

  void _open(int tab) => setState(() {
    _tab = tab;
    _opened.add(tab);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _open(0);
      },
      child: Scaffold(
        body: IndexedStack(
          index: _tab,
          sizing: StackFit.expand,
          children: [
            for (final (i, screen) in _screens.indexed)
              // A hidden button must not fly to the next route.
              HeroMode(
                enabled: i == _tab,
                child: _opened.contains(i) ? screen : const SizedBox.shrink(),
              ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: _open,
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.home_work_outlined),
              label: l10n.cagesTitle,
            ),
            NavigationDestination(
              icon: const Icon(Icons.egg_alt_outlined),
              label: l10n.navFlocks,
            ),
            NavigationDestination(
              icon: const Icon(Icons.edit_note),
              label: l10n.navDaily,
            ),
            NavigationDestination(
              icon: const Icon(Icons.library_books_outlined),
              label: l10n.navLibrary,
            ),
          ],
        ),
      ),
    );
  }
}
