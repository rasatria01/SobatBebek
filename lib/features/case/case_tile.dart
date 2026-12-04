// R3 R4 case screens (T2-06): the way to a case from the home and cohort
// screens.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/database.dart';
import '../../domain/record_types.dart';
import '../../l10n/app_localizations.dart';
import '../referral/referral_screen.dart';
import 'providers.dart';

/// [leading] is the one case that matters most, [vet] the same only if it sends
/// to the vet, [all] the history. Those that send to the vet come first.
enum ShownCases { leading, vet, all }

/// The cases of a cohort. A list that cannot be read is said, never left out.
class CohortCases extends ConsumerWidget {
  const CohortCases(this.cohortId, {super.key, required this.show});

  final String cohortId;
  final ShownCases show;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final unjudged = ref.watch(unjudgedCasesProvider);
    final read = ref.watch(casesProvider(cohortId));
    if (read.hasError) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: VetCard([l10n.casesNotOpened]),
      );
    }
    final cases = vetFirst(read.value ?? const [], unjudged);
    if (cases.isEmpty ||
        show == ShownCases.vet && !sendsToVet(cases.first, unjudged)) {
      return const SizedBox.shrink();
    }
    if (show != ShownCases.all) return CaseTile(cases.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        Text(l10n.casesTitle, style: Theme.of(context).textTheme.titleMedium),
        for (final row in cases) CaseTile(row),
      ],
    );
  }
}

class CaseTile extends ConsumerWidget {
  const CaseTile(this.row, {super.key});

  final CaseRecord row;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final vet = sendsToVet(row, ref.watch(unjudgedCasesProvider));
    return ListTile(
      tileColor: vet ? colors.errorContainer : null,
      leading: Icon(vet ? Icons.medical_services : Icons.assignment),
      title: Text(
        vet
            ? l10n.caseStatusReferred
            : switch (row.status) {
                CaseStatus.open => l10n.caseStatusOpen,
                CaseStatus.asked => l10n.caseStatusAsked,
                CaseStatus.closed => l10n.caseStatusClosed,
                _ => l10n.caseStatusRecommended,
              },
      ),
      subtitle: Text(
        l10n.caseDataDate(
          MaterialLocalizations.of(context).formatMediumDate(caseDate(row)),
        ),
      ),
      trailing: const Icon(Icons.chevron_right),
      onTap: () => context.push('/cases/${row.id}'),
    );
  }
}
