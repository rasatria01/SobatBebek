// P1 kandang (D-2): waits for the kandang and the vet flags together.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/cage_store.dart';
import '../record/widgets.dart';
import 'providers.dart';

Widget whenCages(
  BuildContext context,
  WidgetRef ref,
  Widget Function(CageData data, VetFlags flags) builder,
) => whenReady(
  context,
  ref.watch(cageDataProvider),
  (data) => whenReady(
    context,
    ref.watch(vetFlagsProvider),
    (flags) => builder(data, flags),
  ),
);
