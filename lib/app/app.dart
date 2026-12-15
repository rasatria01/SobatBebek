import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/logger.dart';
import '../features/case/providers.dart';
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

  Future<void> _listenForAlerts() async {
    try {
      await ref
          .read(alertNotifierProvider)
          .start((payload) => unawaited(_openWarning(payload)));
    } catch (error, stack) {
      Logger().error('notifications unavailable', error, stack);
    }
  }

  /// A tapped referral warning (R4) opens its case. An early warning (O-01)
  /// opens the cohort's case that sends to the vet, else its newest one, else
  /// its charts (O-03). If the cases cannot be read, the cohort says so.
  Future<void> _openWarning(String payload) async {
    String location;
    if (payload.startsWith(casePayload)) {
      location = '/cases/${payload.substring(casePayload.length)}';
    } else {
      try {
        final service = await ref.read(caseServiceProvider.future);
        final cases = await service.cases(cohortId: payload);
        if (!mounted) return;
        final first = vetFirst(
          cases,
          ref.read(unjudgedCasesProvider),
        ).firstOrNull;
        location = first == null
            ? '/cohorts/$payload/dashboard'
            : '/cases/${first.id}';
      } catch (error, stack) {
        Logger().error('cases not read', error, stack);
        location = '/cohorts/$payload';
      }
    }
    if (!mounted) return;
    unawaited(ref.read(routerProvider).push(location));
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appTitle,
      theme: lightTheme,
      darkTheme: darkTheme, // follows the phone's setting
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
