import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/logger.dart';
import '../features/record/providers.dart';
import '../l10n/app_localizations.dart';
import 'notifications.dart';
import 'router.dart';
import 'theme.dart';

class SobatBebekApp extends ConsumerStatefulWidget {
  const SobatBebekApp({super.key});

  @override
  ConsumerState<SobatBebekApp> createState() => _SobatBebekAppState();
}

class _SobatBebekAppState extends ConsumerState<SobatBebekApp> {
  // The daily run (O-01) also happens at start and on coming back, so a run that
  // was cut off is made up. onShow, not onResume: the permission dialog alone
  // must not start the next run, which could ask again.
  late final _lifecycle = AppLifecycleListener(onShow: _recompute);

  @override
  void initState() {
    super.initState();
    _lifecycle; // starts listening
    _listenForAlerts();
    _recompute();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  void _recompute() =>
      unawaited(ref.read(recordControllerProvider).recompute());

  /// A tapped early warning (O-01) opens its cohort's charts (O-03).
  Future<void> _listenForAlerts() async {
    final router = ref.read(routerProvider);
    try {
      await ref
          .read(alertNotifierProvider)
          .start((cohortId) => router.push('/cohorts/$cohortId/dashboard'));
    } catch (error, stack) {
      Logger().error('notifications unavailable', error, stack);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: appTheme,
      locale: const Locale('id'),
      supportedLocales: AppLocalizations.supportedLocales,
      // Not AppLocalizations.localizationsDelegates: gen-l10n still lists the
      // pre-material_ui Material delegates there.
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: ref.watch(routerProvider),
    );
  }
}
