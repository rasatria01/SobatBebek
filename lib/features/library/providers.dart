// P4 (T3-05): the starter knowledge base on the phone, and M4 (T3-06): the
// search over it and the farmer's documents.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/logger.dart';
import '../../data/kb/kb_file.dart';
import '../../data/kb/retriever.dart';
import '../../domain/retrieval/params.dart';
import '../../llm/app_llm.dart';
import '../record/providers.dart';
import '../settings/ai/providers.dart';

final kbAssetProvider = FutureProvider<ByteData?>(
  (ref) => loadKbAsset(rootBundle),
);

final kbFolderProvider = FutureProvider<Directory>(
  (ref) => getApplicationSupportDirectory(),
);

/// The knowledge base as a file, or null if the app ships none.
final kbFileProvider = FutureProvider<File?>((ref) async {
  final asset = ref.watch(kbAssetProvider.future);
  final folder = ref.watch(kbFolderProvider.future);
  return installKb(await asset, await folder);
});

final kbInfoProvider = FutureProvider<KbInfo?>((ref) async {
  try {
    final file = await ref.watch(kbFileProvider.future);
    return file == null ? null : readKbInfo(file);
  } catch (error, stack) {
    Logger().error('knowledge base not readable', error, stack);
    rethrow;
  }
});

/// The shipped documents, for the list of guides; empty if the app ships none.
final builtinListingProvider = FutureProvider.autoDispose<List<KbListing>>((
  ref,
) async {
  final file = await ref.watch(kbFileProvider.future);
  return file == null ? const [] : readKbSources(file);
});

/// The shipped search parameters; a change is a new file named here.
const retrievalAsset = 'assets/params/retrieval_v1.json';

final retrievalParamsProvider = FutureProvider<RetrievalParams>(
  (ref) async => RetrievalParams.fromJson(
    jsonDecode(await rootBundle.loadString(retrievalAsset))
        as Map<String, dynamic>,
  ),
);

/// M4, used by the question pipeline (T3-08). A starter base that cannot be
/// installed leaves the farmer's documents searchable.
final retrieverProvider = FutureProvider<Retriever>((ref) async {
  final db = ref.watch(databaseProvider);
  final adapter = ref.watch(llmAdapterProvider);
  final farm = ref.watch(farmProvider.future);
  final guard = ref.watch(quotaGuardProvider.future);
  final params = ref.watch(retrievalParamsProvider.future);
  final blocklist = ref.watch(blocklistProvider.future);
  final starter = ref
      .watch(kbFileProvider.future)
      .then<File?>(
        (file) => file,
        onError: (Object error, StackTrace stack) {
          Logger().error('knowledge base not installed', error, stack);
          return null;
        },
      );
  final ready = await guard;
  final mine = (await farm)!;
  return Retriever(
    db,
    farmId: mine.id,
    // Switched off, the shipped guides are not searched at all.
    starter: mine.useBuiltinKb ? await starter : null,
    llm: appLlm(ready, adapter: adapter),
    guard: ready,
    params: await params,
    blocklist: await blocklist,
  );
});
