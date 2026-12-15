// K-03 expert settings (T2-09): the editable groups of numbers and the log of
// their changes.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/list_row.dart';
import '../../app/widgets/screen_body.dart';
import '../../app/widgets/section_card.dart';
import '../../app/widgets/screen_header.dart';
import '../../core/clock.dart';
import '../../data/database.dart';
import '../../data/params/param_store.dart';
import '../../domain/reasoning/param_edit.dart';
import '../../l10n/app_localizations.dart';
import '../record/widgets.dart';
import 'labels.dart';
import 'proposals_providers.dart';
import 'providers.dart';

class ExpertScreen extends ConsumerWidget {
  const ExpertScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: ScreenHeader(l10n.expertTitle),
      body: ScreenBody(
        children: [
          Text(l10n.expertIntro),
          for (final kind in editableKinds)
            ListRow(
              title: kindTitle(l10n, kind),
              subtitle: switch (ref.watch(kindFormProvider(kind)).value) {
                null => null,
                final form => [
                  versionText(
                    l10n,
                    form.active.changedBy == userAuthor,
                    form.active.version,
                  ),
                  if (form.setAside) l10n.expertSetAside,
                ].join('\n'),
              },
              onTap: () => context.push('/expert/values/${kind.code}'),
            ),
          ListRow(
            leading: Icons.lightbulb_outline,
            title: l10n.proposalsRow,
            subtitle: switch (ref.watch(proposalsProvider).value?.open.length) {
              null || 0 => null,
              final n => l10n.proposalsWaiting(n),
            },
            onTap: () => context.push('/expert/proposals'),
          ),
          ListRow(
            leading: Icons.history,
            title: l10n.expertHistory,
            onTap: () => context.push('/expert/history'),
          ),
        ],
      ),
    );
  }
}

class ExpertHistoryScreen extends ConsumerWidget {
  const ExpertHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final dates = MaterialLocalizations.of(context);
    return whenReady(
      context,
      ref.watch(paramChangesProvider),
      (changes) => Scaffold(
        appBar: ScreenHeader(l10n.expertHistory),
        body: changes.isEmpty
            ? Center(child: Text(l10n.expertHistoryEmpty))
            : ScreenBody(
                children: [
                  for (final change in changes)
                    SectionCard(
                      children: [
                        Text(
                          l10n.expertChangeTitle(
                            kindTitle(l10n, change.next.kind),
                            versionText(
                              l10n,
                              change.next.changedBy == userAuthor,
                              change.next.version,
                            ),
                          ),
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        Text(dates.formatMediumDate(jakartaDate(change.at))),
                        ValueChangeList(
                          change.next,
                          valueChanges(
                            change.old == null
                                ? const {}
                                : valuesOf(change.old!),
                            valuesOf(change.next),
                          ),
                        ),
                      ],
                    ),
                ],
              ),
      ),
    );
  }
}

/// Old and new value of every number in [changes].
class ValueChangeList extends StatelessWidget {
  const ValueChangeList(this.row, this.changes, {super.key});

  /// The version whose kind and age limits the labels follow.
  final ParamSet row;
  final List<ValueChange> changes;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (changes.isEmpty) return Text(l10n.expertNoDifference);
    String line(ValueChange c) {
      final field = valueField(l10n, row.kind, c.path, ages: ageLimitsOf(row));
      final values = l10n.expertOldNew(
        valueText(l10n, field, c.old),
        valueText(l10n, field, c.next),
      );
      return '${field.section}\n${field.label}\n$values';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final c in changes)
          Padding(padding: const EdgeInsets.only(top: 8), child: Text(line(c))),
      ],
    );
  }
}
