// P-07 (D-5): the documents shipped with the app, as the shipped file lists
// them: source, year and the licence it is used under. Read only.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/list_row.dart';
import '../../app/widgets/screen_body.dart';
import '../../app/widgets/screen_header.dart';
import '../../app/widgets/section_card.dart';
import '../../l10n/app_localizations.dart';
import '../record/widgets.dart';
import 'providers.dart';

class BuiltinScreen extends ConsumerWidget {
  const BuiltinScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) =>
      whenReady(context, ref.watch(builtinListingProvider), (listing) {
        final l10n = AppLocalizations.of(context);
        final version = ref.watch(kbInfoProvider).value?.version ?? '';
        return Scaffold(
          appBar: ScreenHeader(l10n.libraryBuiltinTitle),
          body: ScreenBody(
            children: [
              Text(l10n.libraryBuiltinIntro),
              SectionCard(
                children: [
                  Text(l10n.libraryBuiltinVersion(version, listing.length)),
                ],
              ),
              for (final s in listing)
                ListRow(
                  leading: Icons.description,
                  title: [s.title, ?s.year].join(' · '),
                  subtitle: l10n.libraryBuiltinLine(
                    [?s.publisher].join(),
                    s.licence ?? l10n.libraryBuiltinNoLicence,
                  ),
                ),
              Text(
                l10n.libraryBuiltinFootnote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        );
      });
}
