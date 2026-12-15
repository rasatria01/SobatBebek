// P1 record entry (D-01, D-02, D-03): inputs and helpers the screens share.
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/widgets/screen_header.dart';
import '../../core/logger.dart';
import '../../domain/indicators/entry_checks.dart';
import '../../l10n/app_localizations.dart';

/// A whole number field with the numeric keypad.
class CountField extends StatelessWidget {
  const CountField({
    super.key,
    required this.controller,
    required this.label,
    this.onChanged,
    this.autofocus = false,
    this.blocked,
    this.enabled = true,
    this.help,
  });

  final TextEditingController controller;
  final String label;
  final ValueChanged<String>? onChanged;
  final bool autofocus;
  final bool enabled;

  /// Why nothing may be entered, shown under the disabled field.
  final String? blocked;

  /// What belongs in the field, shown under it.
  final String? help;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      autofocus: autofocus,
      enabled: enabled && blocked == null,
      keyboardType: TextInputType.number,
      textInputAction: TextInputAction.next,
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(6),
      ],
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        helperText: blocked ?? help,
        helperMaxLines: 3,
      ),
    ),
  );
}

/// 12.0 as "12", 12.5 as "12,5".
String formatKg(double kg) =>
    (kg == kg.roundToDouble() ? '${kg.round()}' : '$kg').replaceAll('.', ',');

/// Empty is null (unobserved), never 0.
int? parseCount(String text) => int.tryParse(text.trim());

/// What an entry warning says about a day that starts with [liveStart] birds.
String entryWarningText(
  AppLocalizations l10n,
  EntryWarning warning, {
  required int liveStart,
  required EntryParams params,
  required double? feedKg,
}) => switch (warning) {
  EntryWarning.eggsOverLive => l10n.warnEggs(liveStart),
  EntryWarning.deathsOverLive => l10n.warnDeaths(liveStart),
  EntryWarning.cullsOverLive => l10n.warnCulls,
  EntryWarning.feedOutOfBand => l10n.warnFeed(
    feedGramsPerBird(feedKg, liveStart)!.round(),
    params.feedGMin.round(),
    params.feedGMax.round(),
  ),
};

/// A date row that opens the date picker; dates are date labels (midnight UTC).
class DateButton extends StatelessWidget {
  const DateButton({
    super.key,
    required this.label,
    required this.date,
    required this.first,
    required this.last,
    required this.onPicked,
  });

  final String label;
  final DateTime date;
  final DateTime first;
  final DateTime last;
  final ValueChanged<DateTime> onPicked;

  static DateTime _local(DateTime d) => DateTime(d.year, d.month, d.day);

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: _local(date),
          firstDate: _local(first),
          lastDate: _local(last),
          currentDate: _local(last),
        );
        if (picked != null) {
          onPicked(DateTime.utc(picked.year, picked.month, picked.day));
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(Icons.calendar_today),
        ),
        child: Text(MaterialLocalizations.of(context).formatFullDate(date)),
      ),
    ),
  );
}

/// A form screen with its button and warnings kept above the keyboard.
class FormScaffold extends StatelessWidget {
  const FormScaffold({
    super.key,
    required this.title,
    required this.children,
    required this.buttonLabel,
    required this.onPressed,
    this.warnings = const [],
    this.subtitle,
    this.leading,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final List<Widget> children;
  final String buttonLabel;
  final VoidCallback? onPressed;
  final List<String> warnings;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: ScreenHeader(title, subtitle: subtitle, leading: leading),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, body) => Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
              if (warnings.isNotEmpty)
                // At most half the height left above the keyboard.
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: body.maxHeight / 2),
                  child: Container(
                    width: double.infinity,
                    color: colors.errorContainer,
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final w in warnings)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 4),
                              child: Text(
                                w,
                                style: TextStyle(
                                  color: colors.onErrorContainer,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: onPressed,
                    child: Text(buttonLabel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Asks before unsaved input is thrown away; true to throw it away.
Future<bool> confirmDiscard(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(l10n.discardTitle),
      content: Text(l10n.discardBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(l10n.discard),
        ),
      ],
    ),
  );
  return yes == true && context.mounted;
}

/// Loading and failure states of an async provider.
Widget whenReady<T>(
  BuildContext context,
  AsyncValue<T> value,
  Widget Function(T data) builder,
) => switch (value) {
  AsyncValue(:final error?, :final stackTrace) => () {
    Logger().error('load failed', error, stackTrace);
    return Scaffold(
      appBar: AppBar(),
      body: Center(child: Text(AppLocalizations.of(context).loadFailed)),
    );
  }(),
  // A reload keeps showing the previous value, so a form is not torn down.
  AsyncValue(hasValue: true, :final value) => builder(value as T),
  _ => const Scaffold(body: Center(child: CircularProgressIndicator())),
};

/// Runs a save; a failure is logged and shown, and false is returned.
Future<bool> trySave(
  BuildContext context,
  Future<void> Function() action,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final failed = AppLocalizations.of(context).saveFailed;
  try {
    await action();
    return true;
  } catch (error, stack) {
    Logger().error('save failed', error, stack);
    messenger.showSnackBar(SnackBar(content: Text(failed)));
    return false;
  }
}
