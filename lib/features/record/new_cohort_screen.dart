// P1 cohorts (D-01): create a cohort.
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/notifications.dart';
import '../../core/logger.dart';
import '../../data/record_store.dart';
import '../../l10n/app_localizations.dart';
import 'providers.dart';
import 'widgets.dart';

class NewCohortScreen extends ConsumerWidget {
  const NewCohortScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(recordStoreProvider),
    (store) => whenReady(
      context,
      ref.watch(breedsProvider),
      (breeds) => _Form(store, breeds),
    ),
  );
}

class _Form extends ConsumerStatefulWidget {
  const _Form(this.store, this.breeds);

  final RecordStore store;
  final Map<String, String> breeds;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _count = TextEditingController();
  late String _breed = widget.breeds.keys.first;
  late DateTime _arrival = widget.store.today;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _count.dispose();
    super.dispose();
  }

  bool get _complete =>
      _name.text.trim().isNotEmpty && (parseCount(_count.text) ?? 0) > 0;

  Future<void> _save() async {
    setState(() => _busy = true);
    final controller = ref.read(recordControllerProvider);
    final saved = await trySave(
      context,
      () => controller.write(
        (store) => store.createCohort(
          name: _name.text,
          breedId: _breed,
          arrivalDate: _arrival,
          ageAtArrivalWk: parseCount(_age.text),
          startCount: parseCount(_count.text)!,
        ),
      ),
    );
    if (!mounted) return;
    if (saved) {
      // D-07: the background job cannot ask, so ask once there is a cohort.
      unawaited(_askToNotify(ref.read(alertNotifierProvider)));
      context.pop();
    } else {
      setState(() => _busy = false);
    }
  }

  Future<void> _askToNotify(AlertNotifier notifier) async {
    try {
      await notifier.requestPermission();
    } catch (error, stack) {
      Logger().error('notification permission not asked', error, stack);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormScaffold(
      title: l10n.cohortNew,
      buttonLabel: l10n.save,
      onPressed: _busy || !_complete ? null : _save,
      children: [
        TextField(
          controller: _name,
          textCapitalization: TextCapitalization.sentences,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          decoration: InputDecoration(
            labelText: l10n.cohortName,
            border: const OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          initialValue: _breed,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: l10n.breedProfile,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (final b in widget.breeds.entries)
              DropdownMenuItem(
                value: b.key,
                child: Text(b.value, overflow: TextOverflow.ellipsis),
              ),
          ],
          onChanged: (v) => _breed = v!,
        ),
        DateButton(
          label: l10n.arrivalDate,
          date: _arrival,
          first: DateTime.utc(widget.store.today.year - 5),
          last: widget.store.today,
          onPicked: (d) => setState(() => _arrival = d),
        ),
        CountField(controller: _age, label: l10n.ageAtArrival),
        CountField(
          controller: _count,
          label: l10n.startCount,
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }
}
