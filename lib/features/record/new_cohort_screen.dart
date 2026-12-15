// P1 cohorts (D-01): a new cohort, step 1 of 2. Step 2 gives it its kandang
// (lib/features/cage, D-2).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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

class _Form extends StatefulWidget {
  const _Form(this.store, this.breeds);

  final RecordStore store;
  final Map<String, String> breeds;

  @override
  State<_Form> createState() => _FormState();
}

class _FormState extends State<_Form> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _count = TextEditingController();
  late String _breed = widget.breeds.keys.first;
  late DateTime _arrival = widget.store.today;
  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _count.dispose();
    super.dispose();
  }

  bool get _complete =>
      _name.text.trim().isNotEmpty && (parseCount(_count.text) ?? 0) > 0;

  /// Step 2 stores the batch with its kandang, so backing out keeps nothing.
  void _next() => context.push<void>(
    '/new-cohort/place',
    extra: (
      name: _name.text,
      breedId: _breed,
      arrivalDate: _arrival,
      ageAtArrivalWk: parseCount(_age.text),
      startCount: parseCount(_count.text)!,
    ),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FormScaffold(
      title: l10n.cohortNew,
      buttonLabel: l10n.nextSplit,
      onPressed: _complete ? _next : null,
      children: [
        Text(l10n.newCohortStep),
        const SizedBox(height: 12),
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
        Text(l10n.nextSplitNote),
      ],
    );
  }
}
