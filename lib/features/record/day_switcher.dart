// D-3: steps the daily list one day back or forward.
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

class DaySwitcher extends StatelessWidget {
  const DaySwitcher({
    super.key,
    required this.date,
    required this.today,
    required this.first,
    required this.onChanged,
  });

  final DateTime date;
  final DateTime today;

  /// The earliest day anything can be written for.
  final DateTime first;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final full = MaterialLocalizations.of(context).formatFullDate(date);
    return Row(
      children: [
        IconButton(
          tooltip: l10n.dayPrevious,
          icon: const Icon(Icons.chevron_left),
          onPressed: date.isAfter(first)
              ? () => onChanged(date.subtract(const Duration(days: 1)))
              : null,
        ),
        Expanded(
          child: Text(
            date == today ? l10n.dailyToday(full) : full,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleSmall,
          ),
        ),
        IconButton(
          tooltip: l10n.dayNext,
          icon: const Icon(Icons.chevron_right),
          onPressed: date.isBefore(today)
              ? () => onChanged(date.add(const Duration(days: 1)))
              : null,
        ),
      ],
    );
  }
}
