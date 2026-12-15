// P1 daily records (D-3): what the daily list reads.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/database.dart';
import '../../data/record_store.dart';
import '../cage/providers.dart';
import 'providers.dart';

/// The stored records of one day that hold something, by batch.
typedef DayRecords = Map<String, DailyRecord>;

final recordsOnProvider = FutureProvider.autoDispose
    .family<DayRecords, DateTime>((ref, date) async {
      final db = ref.watch(databaseProvider);
      // Read again whenever the kandang screens are: after any write.
      final data = await ref.watch(cageDataProvider.future);
      final records = <String, DailyRecord>{};
      for (final id in data.cohorts.keys) {
        final r = await db.dailyRecordDao.forDay(id, date);
        if (r != null && hasDayData(r)) records[id] = r;
      }
      return records;
    });
