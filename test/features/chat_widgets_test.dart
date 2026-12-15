// O-02 (D-4) chat widgets: the composer while a kandang loads, and the data
// sheet on a narrow screen with large text.
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sobat_bebek/domain/photo/photo_signs.dart';
import 'package:sobat_bebek/features/chat/chat_service.dart';
import 'package:sobat_bebek/features/chat/composer.dart';
import 'package:sobat_bebek/features/chat/data_sheet.dart';
import 'package:sobat_bebek/features/chat/photo/photo_controller.dart';
import 'package:sobat_bebek/features/chat/photo/photo_reply.dart';
import 'package:sobat_bebek/features/chat/photo/photo_text.dart';
import 'package:sobat_bebek/features/chat/voice/voice_controller.dart';
import 'package:sobat_bebek/llm/llm_provider.dart';
import 'package:sobat_bebek/l10n/app_localizations.dart';

import '../support/chat_seed.dart' show photoRules;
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
        photos: const [],
        photoNotice: null,
        alsoRejected: 0,
        checkingPhoto: false,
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
        onDropPhoto: (_) {},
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
        photos: const [],
        photoNotice: null,
        alsoRejected: 0,
        checkingPhoto: false,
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
        onDropPhoto: (_) {},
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

  testWidgets('M3 the signs of a photo: sure and unsure apart, the vet line', (
    tester,
  ) async {
    usePhone(tester);
    final rules = photoRules();
    final reading = PhotoReading.of(const [
      (code: 'ruffled_feathers', confidence: 0.9),
      (code: 'droppings_watery', confidence: 0.5),
    ], rules);
    await tester.pumpWidget(_app(PhotoReply(PhotoEntry(reading))));

    expect(find.text(l10n.photoSeenTitle), findsOneWidget);
    expect(find.text('• ${l10n.photoSignRuffledFeathers}'), findsOneWidget);
    expect(find.text(l10n.photoUnsureTitle), findsOneWidget);
    expect(find.text('• ${l10n.photoSignDroppingsWatery}'), findsOneWidget);
    expect(find.text(l10n.photoVet), findsOneWidget);
    expect(find.textContaining('_'), findsNothing);
  });

  testWidgets(
    'M3 a photo with nothing clear, or not read, still has the vet line',
    (tester) async {
      usePhone(tester);
      for (final (entry, said) in [
        (PhotoEntry(PhotoReading.none), () => l10n.photoNothing),
        (
          const PhotoEntry(null, failure: LlmFailure.network),
          () => l10n.photoNotReadOffline,
        ),
        (
          const PhotoEntry(null, failure: LlmFailure.quota),
          () => l10n.photoQuota,
        ),
        (
          const PhotoEntry(null, failure: LlmFailure.invalidResponse),
          () => l10n.photoNotRead,
        ),
      ]) {
        await tester.pumpWidget(_app(PhotoReply(entry)));
        expect(find.text(said()), findsOneWidget);
        expect(find.text(l10n.photoVet), findsOneWidget);
      }
    },
  );

  testWidgets('M3 the composer: photos, notice, and no send while checking', (
    tester,
  ) async {
    usePhone(tester);
    var dropped = -1;
    var sent = 0;
    final input = TextEditingController();
    addTearDown(input.dispose);
    final picture = Uint8List.fromList(
      img.encodePng(img.Image(width: 4, height: 4)),
    );
    Widget composer({required bool checking, PhotoNotice? notice}) => _app(
      Composer(
        input: input,
        kandang: null,
        photos: [picture, picture],
        photoNotice: notice,
        alsoRejected: 0,
        checkingPhoto: checking,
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
        onDropPhoto: (i) => dropped = i,
        onSend: () => sent++,
      ),
    );

    await tester.pumpWidget(
      composer(checking: false, notice: PhotoNotice.blurry),
    );
    expect(find.text(l10n.chatPhotoChip(1, 2)), findsOneWidget);
    expect(find.text(l10n.chatPhotoChip(2, 2)), findsOneWidget);
    expect(find.text(l10n.chatPhotoGoes), findsOneWidget);
    expect(find.text(l10n.photoBlurry), findsOneWidget);
    await tester.tap(find.byTooltip(l10n.chatDropPhoto(2, 2)));
    expect(dropped, 1);
    // A photo alone can be sent.
    await tester.tap(find.byTooltip(l10n.chatSend));
    expect(sent, 1);

    // A held kandang sends nothing, so no line says photos go to Google.
    await tester.pumpWidget(
      _app(
        Composer(
          input: input,
          kandang: (name: 'Petak 1', held: true, loading: false),
          photos: [picture],
          photoNotice: null,
          alsoRejected: 0,
          checkingPhoto: false,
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
          onDropPhoto: (_) {},
          onSend: () {},
        ),
      ),
    );
    expect(find.text(l10n.chatPhotoGoes), findsNothing);

    await tester.pumpWidget(composer(checking: true));
    expect(find.text(l10n.chatPhotoChecking), findsOneWidget);
    // No photo is removed, and no recording starts, while they are checked.
    expect(
      tester
          .widgetList<InputChip>(find.byType(InputChip))
          .every((chip) => chip.onDeleted == null),
      isTrue,
    );
    expect(
      tester
          .widget<IconButton>(find.widgetWithIcon(IconButton, Icons.mic_none))
          .onPressed,
      isNull,
    );
    await tester.tap(find.byTooltip(l10n.chatSend), warnIfMissed: false);
    expect(sent, 1);
  });

  test(
    'M3 the notice of refused photos names the first reason and the count',
    () {
      expect(
        photoNoticeText(l10n, PhotoNotice.blurry, alsoRejected: 2),
        '${l10n.photoBlurry} ${l10n.photoAlsoRejected(2)}',
      );
      expect(photoNoticeText(l10n, PhotoNotice.blurry), l10n.photoBlurry);
      // Nothing says "sent" when a photo could not be read.
      expect(l10n.photoNotReadOffline, isNot(contains('dikirim')));
    },
  );
}
