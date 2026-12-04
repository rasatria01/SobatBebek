// P4 (T3-05): the starter knowledge base on the phone. No network, no key.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../core/logger.dart';
import '../../data/kb/kb_file.dart';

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
