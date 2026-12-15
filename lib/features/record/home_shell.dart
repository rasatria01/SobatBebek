// P1 (D-3): the four main screens and the bar that switches between them.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../cage/cage_list_screen.dart';
import '../library/library_screen.dart';
import 'daily_list_screen.dart';
import 'flock_list_screen.dart';
import 'providers.dart';

class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  // The app may come back on another day: "recorded today" is read again.
  late final _lifecycle = AppLifecycleListener(
    onResume: () => ref.invalidate(cohortsProvider),
  );
  var _tab = 0;

  @override
  void initState() {
    super.initState();
    _lifecycle; // starts listening
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: switch (_tab) {
        0 => const CageListScreen(),
        1 => const FlockListScreen(),
        2 => const DailyListScreen(),
        _ => const LibraryScreen(),
      },
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (tab) => setState(() => _tab = tab),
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
    );
  }
}
