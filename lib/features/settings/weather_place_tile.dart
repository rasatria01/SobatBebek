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
              final entered = await Navigator.push<WeatherPlace>(
                context,
                MaterialPageRoute(builder: (_) => _PlaceScreen(place)),
              );
              if (entered == null || !context.mounted) return;
              await trySave(context, () => controller.setWeatherPlace(entered));
            },
    );
  }
}

/// Pops what was entered, empty fields as null; nothing on going back.
class _PlaceScreen extends StatefulWidget {
  const _PlaceScreen(this.place);

  final WeatherPlace place;

  @override
  State<_PlaceScreen> createState() => _PlaceScreenState();
}

class _PlaceScreenState extends State<_PlaceScreen> {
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
  late final _opened = _typed();
  var _badAdm4 = false;
  var _badCoords = false;

  String _typed() => [_adm4.text, _lat.text, _lon.text].join('\n');

  @override
  void initState() {
    super.initState();
    _opened; // read before anything is typed
  }

  Future<void> _back() async {
    if (_typed() == _opened || await confirmDiscard(context)) {
      if (mounted) Navigator.pop(context);
    }
  }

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
    final form = FormScaffold(
      title: l10n.weatherTitle,
      buttonLabel: l10n.settingsPriceSave,
      onPressed: _save,
      children: [
        Text(l10n.weatherSent),
        const SizedBox(height: 16),
        input(
          _adm4,
          l10n.weatherAdm4Label,
          error: _badAdm4 ? l10n.weatherAdm4Invalid : null,
        ),
        Text(l10n.weatherAdm4Help),
        const SizedBox(height: 16),
        input(_lat, l10n.weatherLatLabel),
        const SizedBox(height: 12),
        input(
          _lon,
          l10n.weatherLonLabel,
          error: _badCoords ? l10n.weatherCoordsInvalid : null,
        ),
        Text(l10n.weatherCoordsHelp),
        const SizedBox(height: 12),
        Text(l10n.weatherChangeNote),
        const SizedBox(height: 12),
        Text(l10n.weatherSources),
      ],
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: form,
    );
  }
}
