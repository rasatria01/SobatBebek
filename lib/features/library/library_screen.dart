// P-07 (T3-07, D-5) Pustaka: the farmer's documents, the way to add one, and the
// switch of the guides shipped with the app. Opened from Settings and from the
// bottom bar. A document's title is scanned again before it is shown.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/list_row.dart';
import '../../app/widgets/screen_body.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_card.dart';
import '../../app/widgets/section_title.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';
import 'add_sheet.dart';
import 'labels.dart';
import 'library_controller.dart';
import 'part_tile.dart';
import 'providers.dart';

class LibraryScreen extends ConsumerWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => whenReady(
    context,
    ref.watch(documentsProvider),
    (documents) => whenReady(context, ref.watch(blocklistProvider), (list) {
      final l10n = AppLocalizations.of(context);
      final farm = ref.watch(farmProvider).value;
      final builtin = ref.watch(builtinListingProvider).value ?? const [];
      final version = ref.watch(kbInfoProvider).value?.version;
      final empty = documents.isEmpty;
      return Scaffold(
        appBar: ScreenHeader(l10n.libraryTitle),
        body: ScreenBody(
          children: [
            if (empty) ...[
              _Empty(l10n),
            ] else ...[
              SectionCard(
                children: [
                  Text(
                    l10n.libraryHowTitle,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(l10n.libraryHowBody),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Text(
                      l10n.libraryMine,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(l10n.libraryCount(documents.length)),
                ],
              ),
              for (final d in documents)
                ListRow(
                  leading: Icons.description,
                  title: shownText(d.source.title, list, l10n),
                  subtitle: l10n.libraryDocLine(
                    originLabel(l10n, d.source.origin),
                    d.ready + d.excluded,
                    addedOn(context, d.source.createdAt),
                  ),
                  badge: StatePills(stateLabels(l10n, d)),
                  onTap: () => context.push('/library/${d.source.id}'),
                ),
            ],
            FilledButton.icon(
              icon: const Icon(Icons.add),
              label: Text(empty ? l10n.libraryEmptyAdd : l10n.libraryAdd),
              onPressed: () => showAddSheet(context, ref),
            ),
            const Divider(),
            SectionTitle(l10n.libraryBuiltinTitle),
            if (builtin.isEmpty)
              Text(l10n.libraryBuiltinNone)
            else ...[
              SwitchListTile(
                title: Text(l10n.libraryBuiltinSwitch),
                subtitle: Text(
                  l10n.libraryBuiltinSwitchHelp(builtin.length, version ?? ''),
                ),
                value: farm?.useBuiltinKb ?? true,
                onChanged: farm == null
                    ? null
                    : (on) => trySave(
                        context,
                        () =>
                            ref.read(libraryControllerProvider).setBuiltin(on),
                      ),
              ),
              if (farm?.useBuiltinKb ?? true)
                ListRow(
                  leading: Icons.menu_book,
                  title: l10n.libraryBuiltinList,
                  subtitle: l10n.libraryBuiltinListHelp,
                  onTap: () => context.push('/library/builtin'),
                ),
            ],
          ],
        ),
      );
    }),
  );
}

class _Empty extends StatelessWidget {
  const _Empty(this.l10n);

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        const SizedBox(height: 16),
        Icon(Icons.menu_book, size: 48, color: theme.colorScheme.primary),
        Text(
          l10n.libraryEmptyTitle,
          style: theme.textTheme.titleMedium,
          textAlign: TextAlign.center,
        ),
        Text(l10n.libraryEmptyBody, textAlign: TextAlign.center),
        SectionCard(
          title: l10n.libraryKindsTitle,
          children: [Text(l10n.libraryKindsBody)],
        ),
      ],
    );
  }
}
