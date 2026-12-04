// D-05 (T2-10) settings: the desa code and coordinates the weather is asked
// with, what is sent and to whom, and the credit the sources require.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/evidence/weather.dart';
import '../../l10n/app_localizations.dart';
import '../record/providers.dart';
import '../record/widgets.dart';

String _degrees(double value) => roundDegrees(value).toStringAsFixed(2);

class WeatherPlaceTile extends ConsumerWidget {
  const WeatherPlaceTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final place = ref.watch(weatherPlaceProvider).value;
    final at = place?.at;
    return ListTile(
      leading: const Icon(Icons.cloud),
      title: Text(l10n.weatherTitle),
      subtitle: Text(
        [
          if (place?.adm4 case final code?) l10n.weatherAdm4Value(code),
          if (at != null)
            l10n.weatherCoordsValue(_degrees(at.lat), _degrees(at.lon)),
          if (place?.adm4 == null && at == null) l10n.weatherUnset,
          l10n.weatherSourcesShort,
        ].join('\n'),
      ),
      onTap: place == null
          ? null
          : () async {
              final controller = ref.read(recordControllerProvider);
              final entered = await showDialog<WeatherPlace>(
                context: context,
                builder: (_) => _PlaceDialog(place),
              );
              if (entered == null || !context.mounted) return;
              await trySave(context, () => controller.setWeatherPlace(entered));
            },
    );
  }
}

/// Pops what was entered, empty fields as null; nothing on cancel.
class _PlaceDialog extends StatefulWidget {
  const _PlaceDialog(this.place);

  final WeatherPlace place;

  @override
  State<_PlaceDialog> createState() => _PlaceDialogState();
}

class _PlaceDialogState extends State<_PlaceDialog> {
  late final _adm4 = TextEditingController(text: widget.place.adm4);
  late final _lat = TextEditingController(
    text: switch (widget.place.at) {
      null => null,
      final at => _degrees(at.lat),
    },
  );
  late final _lon = TextEditingController(
    text: switch (widget.place.at) {
      null => null,
      final at => _degrees(at.lon),
    },
  );
  var _badAdm4 = false;
  var _badCoords = false;

  @override
  void dispose() {
    _adm4.dispose();
    _lat.dispose();
    _lon.dispose();
    super.dispose();
  }

  void _save() {
    final code = _adm4.text.trim();
    double? number(TextEditingController c) =>
        double.tryParse(c.text.trim().replaceAll(',', '.'));
    final noCoords = _lat.text.trim().isEmpty && _lon.text.trim().isEmpty;
    final at = validLocation(number(_lat), number(_lon));
    setState(() {
      _badAdm4 = code.isNotEmpty && validAdm4(code) == null;
      _badCoords = !noCoords && at == null;
    });
    if (_badAdm4 || _badCoords) return;
    Navigator.pop<WeatherPlace>(context, (adm4: validAdm4(code), at: at));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    Widget input(
      TextEditingController controller,
      String label, {
      String? error,
    }) => TextField(
      controller: controller,
      // A number keyboard on some Android phones lacks the minus sign or takes
      // one dot only.
      keyboardType: TextInputType.text,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: label,
        errorText: error,
        errorMaxLines: 3,
      ),
    );
    return AlertDialog(
      scrollable: true,
      title: Text(l10n.weatherTitle),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Text(l10n.weatherSent),
          Text(l10n.weatherSources),
          input(
            _adm4,
            l10n.weatherAdm4Label,
            error: _badAdm4 ? l10n.weatherAdm4Invalid : null,
          ),
          Text(l10n.weatherAdm4Help),
          input(_lat, l10n.weatherLatLabel),
          input(
            _lon,
            l10n.weatherLonLabel,
            error: _badCoords ? l10n.weatherCoordsInvalid : null,
          ),
          Text(l10n.weatherCoordsHelp),
          Text(l10n.weatherChangeNote),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(MaterialLocalizations.of(context).cancelButtonLabel),
        ),
        FilledButton(onPressed: _save, child: Text(l10n.settingsPriceSave)),
      ],
    );
  }
}
