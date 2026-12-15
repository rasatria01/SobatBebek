// O-02 (D-4) chat widgets: the composer while a kandang loads, and the data
// sheet on a narrow screen with large text.
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/features/chat/composer.dart';
import 'package:sobat_bebek/features/chat/data_sheet.dart';
import 'package:sobat_bebek/features/chat/voice/voice_controller.dart';
import 'package:sobat_bebek/l10n/app_localizations.dart';

import '../support/packet.dart';
import '../support/record_app.dart';

Widget _app(Widget child, {double textScale = 1}) => MaterialApp(
  localizationsDelegates: const [
    AppLocalizations.delegate,
    ...GlobalMaterialLocalizations.delegates,
  ],
  supportedLocales: AppLocalizations.supportedLocales,
  locale: const Locale('id'),
  builder: (context, home) => MediaQuery(
    data: MediaQuery.of(context)
        .copyWith(textScaler: TextScaler.linear(textScale)),
    child: home!,
  ),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  final l10n = lookupAppLocalizations(const Locale('id'));

  testWidgets('O-02 send waits while the kandang is still loading', (
    tester,
  ) async {
    var sent = 0;
    final input = TextEditingController(text: 'Kenapa telur turun?');
    addTearDown(input.dispose);
    Widget composer(AttachedKandang? kandang) => _app(
      Composer(
        input: input,
        kandang: kandang,
        photo: false,
        busy: false,
        voice: const VoiceState(),
        maxVoiceSeconds: 60,
        transcribed: false,
        onMic: () {},
        onStopVoice: () {},
        onCancelVoice: () {},
        onAttach: () {},
        onShowData: () {},
        onDropKandang: () {},
        onDropPhoto: () {},
        onSend: () => sent++,
      ),
    );

    await tester.pumpWidget(
      composer((name: 'Kandang', held: false, loading: true)),
    );
    expect(find.text(l10n.chatChipLoading), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.chatSend), warnIfMissed: false);
    expect(sent, 0);

    await tester.pumpWidget(
      composer((name: 'Petak 1', held: false, loading: false)),
    );
    await tester.tap(find.byTooltip(l10n.chatSend));
    expect(sent, 1);
  });

  testWidgets('P2 R4 a held kandang: no mic, and no banner over a recording', (
    tester,
  ) async {
    var mic = 0;
    final input = TextEditingController();
    addTearDown(input.dispose);
    Widget composer(AttachedKandang? kandang, VoiceState voice) => _app(
      Composer(
        input: input,
        kandang: kandang,
        photo: false,
        busy: false,
        voice: voice,
        maxVoiceSeconds: 60,
        transcribed: false,
        onMic: () => mic++,
        onStopVoice: () {},
        onCancelVoice: () {},
        onAttach: () {},
        onShowData: () {},
        onDropKandang: () {},
        onDropPhoto: () {},
        onSend: () {},
      ),
    );

    await tester.pumpWidget(
      composer((
        name: 'Petak 1',
        held: true,
        loading: false,
      ), const VoiceState()),
    );
    await tester.tap(find.byTooltip(l10n.voiceMic), warnIfMissed: false);
    expect(mic, 0);
    expect(find.text(l10n.chatHeldNothingSent('Petak 1')), findsOneWidget);

    await tester.pumpWidget(
      composer((
        name: 'Petak 1',
        held: true,
        loading: false,
      ), const VoiceState(phase: VoicePhase.recording, seconds: 2)),
    );
    expect(find.text(l10n.voiceSentNote), findsOneWidget);
    expect(find.text(l10n.chatHeldNothingSent('Petak 1')), findsNothing);

    await tester.pumpWidget(
      composer((
        name: 'Petak 1',
        held: false,
        loading: true,
      ), const VoiceState()),
    );
    await tester.tap(find.byTooltip(l10n.voiceMic), warnIfMissed: false);
    expect(mic, 0);
  });

  testWidgets('O-02 the data table does not break at 360dp, large text', (
    tester,
  ) async {
    usePhone(tester);
    await tester.pumpWidget(_app(AttachedRecords(testPacket()), textScale: 2));
    expect(tester.takeException(), isNull);
    expect(find.text(l10n.chatColDeaths), findsOneWidget);
  });
}
