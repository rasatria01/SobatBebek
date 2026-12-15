// D-3: when the text is too large for two things side by side.
import 'package:material_ui/material_ui.dart';

bool isLargeText(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(10) > 12;
