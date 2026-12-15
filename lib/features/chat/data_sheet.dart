// O-02 (D-4): what a question with this kandang sends of its records, shown
// from the same packet the request is made of.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/orchestrator/records_packet.dart';
import '../../l10n/app_localizations.dart';
import 'providers.dart';
import 'sheet_header.dart';

/// [held]: the kandang has a danger sign, so nothing is sent.
Future<void> showDataSheet(
  BuildContext context, {
  required String cageId,
  required String cageName,
  required bool held,
}) => showChatSheet<void>(
  context,
  (context) => _DataSheet(cageId, cageName, held: held),
);

class _DataSheet extends ConsumerWidget {
  const _DataSheet(this.cageId, this.cageName, {required this.held});

  final String cageId;
  final String cageName;
  final bool held;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final records = held ? null : ref.watch(attachedRecordsProvider(cageId));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(l10n.chatDataTitle),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: switch (records) {
            null => Text(l10n.chatHeldNothingSent(cageName)),
            AsyncValue(:final value?) => AttachedRecords(value),
            AsyncValue(hasError: true) => Text(l10n.chatDataUnread),
            AsyncValue(isLoading: false) => Text(l10n.chatKandangEmpty),
            _ => const LinearProgressIndicator(),
          },
        ),
      ],
    );
  }
}

class AttachedRecords extends StatelessWidget {
  const AttachedRecords(this.records, {super.key});

  final RecordsPacket records;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final unknown = l10n.answerValueUnknown;
    final age = records.ageWeeks;
    String percent(double? v) =>
        v == null ? '' : l10n.answerPercent(idNumber(v));
    Widget cell(String value, {TextStyle? style}) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 2),
      child: Text(value, style: style ?? text.bodySmall),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.chatDataIntro(
            records.batch,
            age == null ? unknown : l10n.answerAge('$age'),
            l10n.answerBirds('${records.liveBirds}'),
          ),
        ),
        const SizedBox(height: 12),
        // Five columns do not fit a narrow screen at a large text size.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Table(
            defaultColumnWidth: const IntrinsicColumnWidth(),
            border: TableBorder(
              horizontalInside: BorderSide(
                color: Theme.of(context).dividerColor,
              ),
            ),
            children: [
              TableRow(
                children: [
                  for (final label in [
                    l10n.chatColDate,
                    l10n.chatColLay,
                    l10n.chatColEggs,
                    l10n.chatColFeed,
                    l10n.chatColDeaths,
                  ])
                    cell(label, style: text.labelSmall),
                ],
              ),
              for (final d in records.days)
                TableRow(
                  children: [
                    cell(d.date),
                    cell(percent(d.layPct)),
                    cell(d.eggs?.toString() ?? ''),
                    cell(
                      d.feedKg == null ? '' : idNumber(d.feedKg!, decimals: 2),
                    ),
                    cell(d.deaths?.toString() ?? ''),
                  ],
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Text(
          l10n.chatDataAverage(
            records.hdp7 == null ? unknown : percent(records.hdp7),
          ),
        ),
        Text(l10n.chatDataChange(records.change ?? unknown)),
        if (records.check case final check?) ...[
          const SizedBox(height: 12),
          Text(l10n.chatDataCheck, style: text.titleSmall),
          Text(l10n.answerFactCause(check.cause)),
          if (check.confidence case final confidence?) Text(confidence),
          for (final step in check.steps) ...[
            const SizedBox(height: 4),
            Text(step.title, style: text.labelLarge),
            Text(step.plan),
          ],
        ],
        const SizedBox(height: 12),
        Text(l10n.chatDataAlso, style: text.bodySmall),
        const SizedBox(height: 8),
        Text(l10n.chatDataOffline, style: text.bodySmall),
      ],
    );
  }
}
