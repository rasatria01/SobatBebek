// M-03 (T3-03): a farmer's message in, typed facts out. The message is searched
// for red flags without the model (R4), kept, then read by LLM call 1. Without a
// usable answer (offline, no key, no calls left, wrong shape) there is no
// extraction and the facts come from the pick lists: the red-flag signs screen
// and the follow-up questions of a case.
//
// Only the message goes to the model: no cohort names, records or farm.
//
// Nothing here changes a case, since a referral is never taken back. What is
// found is a suggestion the farmer confirms on the signs screen; the vet message
// is shown with it either way.
import 'dart:convert';

import 'package:drift/drift.dart';

import '../core/audit_log.dart';
import '../core/logger.dart';
import '../core/result.dart';
import '../domain/evidence/extraction.dart';
import '../domain/reasoning/red_flags.dart';
import '../domain/record_types.dart';
import '../domain/safety/blocklist.dart';
import '../llm/llm_params.dart';
import '../llm/llm_provider.dart';
import '../llm/prompts/extract_v1.dart';
import '../llm/schemas/extraction_v1.dart';
import 'case_service.dart' show heldFlags;
import 'database.dart';

/// A message was read; ref_id is the message and the hash covers it, the facts
/// taken from it and the red flags found.
const extractionKind = 'extraction';

/// The longest message that is kept and sent, in runes. Red flags are searched
/// in all of it.
const maxMessageRunes = 1000;

typedef ReadMessage = ({
  /// Null if the message could not be saved.
  String? messageId,

  /// The model's facts; null: ask from the pick lists.
  Extraction? extraction,

  /// Why there are none.
  LlmFailure? failure,

  /// From the words and from the model together. Any one sends to the vet.
  Set<RedFlag> redFlags,

  /// The active cohort the message means; null if that is not certain.
  String? cohortId,
});

class ExtractionService {
  ExtractionService(
    this._db, {
    required this.farmId,
    required this.llm,
    required this.words,
    required this.blocklist,
    Logger? log,
  }) : _log = log ?? Logger();

  final AppDatabase _db;
  final String farmId;
  final LlmProvider llm;
  final RedFlagWords words;
  final Blocklist blocklist;
  final Logger _log;

  /// The red flags of the words alone, at once and with no network.
  Set<RedFlag> screen(String text) => words.find(text, blocklist);

  /// Never fails for want of the model or the database: what was found in the
  /// words is always answered. Without [useModel] the message is only searched
  /// and kept (T3-08: the words have already sent it to the referral gate).
  Future<ReadMessage> read(
    String text, {
    String? caseId,
    bool useModel = true,
  }) async {
    final message = text.trim();
    if (message.isEmpty) throw ArgumentError.value(text, 'text', 'empty');
    final found = screen(message);
    final kept = String.fromCharCodes(message.runes.take(maxMessageRunes));
    final messageId = await _saving(
      'message',
      // In a transaction, which waits for the write lock the job may hold.
      () => _db.transaction(
        () => _db.messageDao.add(
          MessagesCompanion(
            farmId: Value(farmId),
            caseId: Value(caseId),
            role: const Value(MessageRole.farmer),
            body: Value(kept),
          ),
        ),
      ),
    );

    final reply = useModel
        ? await llm.generateJson(
            instruction: extractInstruction,
            input: kept,
            schema: extractionSchema,
            refId: messageId,
          )
        : null;
    Extraction? extraction;
    LlmFailure? failure;
    String? model;
    switch (reply) {
      case null:
        break;
      case Err(:final error):
        failure = error as LlmFailure;
      case Ok(:final value):
        model = value.model;
        extraction = parseExtraction(value.value);
        if (extraction == null) failure = LlmFailure.invalidResponse;
        found.addAll(extraction?.redFlags ?? namedRedFlags(value.value));
    }

    final facts = extraction == null
        ? null
        : jsonEncode(extractionJson(extraction));
    await _saving(
      'extraction',
      () => _db.transaction(() async {
        if (messageId != null) {
          await _db.extractionDao.add(
            ExtractionRowsCompanion(
              farmId: Value(farmId),
              messageId: Value(messageId),
              json: Value(facts),
              valid: Value(facts != null),
            ),
          );
        }
        await AuditLogWriter(_db).append(
          farmId: farmId,
          kind: extractionKind,
          refId: messageId,
          model: model,
          paramVersion:
              'extract:$extractPromptVersion,redflags:${words.version}',
          payload: jsonEncode({
            'message': kept,
            'extraction': facts,
            'red_flags': [for (final f in found) f.code],
          }),
        );
      }),
    );
    final cohortId = await _saving(
      'cohort match',
      () async => cohortNamed(
        {for (final c in await _db.cohortDao.active()) c.id: c.name},
        message: message,
        hint: extraction?.cohort,
      ),
    );
    return (
      messageId: messageId,
      extraction: extraction,
      failure: failure,
      redFlags: found,
      cohortId: cohortId,
    );
  }

  Future<T?> _saving<T>(String what, Future<T> Function() run) async {
    try {
      return await run();
    } catch (error) {
      // The type only: the message of a database fault can quote the text.
      _log.error('$what failed: ${error.runtimeType}');
      return null;
    }
  }
}

/// For a restored database (T1-13), whose rows are not trusted: throws on facts
/// that do not read back, and clears what the app never writes.
///
/// A farmer's own message is kept as typed, even with wording the blocklist
/// refuses, as on the phone it came from. ANY SCREEN THAT SHOWS [Messages.body],
/// AND ANY MODEL CALL THAT SENDS IT AGAIN, MUST SCAN IT WITH THE BLOCKLIST FIRST.
Future<void> verifyMessages(AppDatabase db, Blocklist blocklist) async {
  for (final row in await db.select(db.messages).get()) {
    final body = row.body;
    final model = row.llmModel;
    final tooLong = body != null && body.runes.length > maxMessageRunes;
    // The app's own words (T3-08) never hold blocked wording.
    // A reply of the app (T3-08) is not shown from a file, which could put any
    // words in the app's mouth: its case says it again.
    final badBody = tooLong || row.role != MessageRole.farmer && body != null;
    // R4: a hold comes in only as the app writes it.
    if (row.heldSigns case final signs?) {
      if (row.role != MessageRole.vet) {
        throw const FormatException('message: bad hold');
      }
      heldFlags(signs);
    }
    final badModel =
        model != null && (!isModelId(model) || blocklist.isBlocked(model));
    if (!badBody && !badModel) continue;
    await (db.update(db.messages)..where((t) => t.id.equals(row.id))).write(
      MessagesCompanion(
        body: badBody ? const Value(null) : const Value.absent(),
        llmModel: badModel ? const Value(null) : const Value.absent(),
      ),
    );
  }
  for (final row in await db.select(db.extractionRows).get()) {
    final text = row.json;
    if (text == null) continue;
    final facts = parseExtraction(jsonDecode(text));
    if (facts == null) throw const FormatException('extraction: bad facts');
    if (facts.cohort case final name? when blocklist.isBlocked(name)) {
      // Only the name goes: the rest of the facts stand.
      await (db.update(
        db.extractionRows,
      )..where((t) => t.id.equals(row.id))).write(
        ExtractionRowsCompanion(
          json: Value(jsonEncode({...extractionJson(facts), 'cohort': null})),
        ),
      );
    }
  }
}
