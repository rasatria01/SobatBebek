// D-1: the design system's colours, type and shapes, light and dark. The values
// are copied from the design tokens; widgets read them from Theme.of(context).
import 'package:material_ui/material_ui.dart';

/// The design's font, bundled for offline use (assets/fonts/, pubspec.yaml).
const appFontFamily = 'PlusJakartaSans';

const lightColors = ColorScheme(
  brightness: Brightness.light,
  primary: Color(0xFF1F5A66),
  onPrimary: Color(0xFFFFFFFF),
  primaryContainer: Color(0xFFCFE7E1),
  onPrimaryContainer: Color(0xFF0D3A41),
  secondary: Color(0xFF76522F),
  onSecondary: Color(0xFFFFFFFF),
  secondaryContainer: Color(0xFFF1E1C4),
  onSecondaryContainer: Color(0xFF3A2812),
  tertiary: Color(0xFF8A5300),
  onTertiary: Color(0xFFFFFFFF),
  tertiaryContainer: Color(0xFFFFDFA8),
  onTertiaryContainer: Color(0xFF3A2300),
  error: Color(0xFFA8261D),
  onError: Color(0xFFFFFFFF),
  errorContainer: Color(0xFFFBDCD7),
  onErrorContainer: Color(0xFF5C130D),
  surface: Color(0xFFFBF8F2),
  onSurface: Color(0xFF29241F),
  onSurfaceVariant: Color(0xFF5B5248),
  surfaceContainerLow: Color(0xFFF6F1E8),
  surfaceContainer: Color(0xFFF1EBE0),
  surfaceContainerHigh: Color(0xFFEBE4D7),
  surfaceContainerHighest: Color(0xFFE4DCCD),
  outline: Color(0xFF857A6D),
  outlineVariant: Color(0xFFD6CDBF),
  inverseSurface: Color(0xFF332E28),
  onInverseSurface: Color(0xFFF6EFE5),
  inversePrimary: Color(0xFF94D1D9),
);

const darkColors = ColorScheme(
  brightness: Brightness.dark,
  primary: Color(0xFF94D1D9),
  onPrimary: Color(0xFF00363D),
  primaryContainer: Color(0xFF1C4C55),
  onPrimaryContainer: Color(0xFFCFEEF1),
  secondary: Color(0xFFE3C29C),
  onSecondary: Color(0xFF412B12),
  secondaryContainer: Color(0xFF5B4126),
  onSecondaryContainer: Color(0xFFF6DFC2),
  tertiary: Color(0xFFFFBA52),
  onTertiary: Color(0xFF442A00),
  tertiaryContainer: Color(0xFF653F00),
  onTertiaryContainer: Color(0xFFFFDFA8),
  error: Color(0xFFFFB4AA),
  onError: Color(0xFF690A05),
  errorContainer: Color(0xFF8C1D16),
  onErrorContainer: Color(0xFFFFDAD5),
  surface: Color(0xFF16130F),
  onSurface: Color(0xFFECE5DA),
  onSurfaceVariant: Color(0xFFCDC3B5),
  surfaceContainerLow: Color(0xFF1E1A16),
  surfaceContainer: Color(0xFF231F1A),
  surfaceContainerHigh: Color(0xFF2D2823),
  surfaceContainerHighest: Color(0xFF38322C),
  outline: Color(0xFF988D80),
  outlineVariant: Color(0xFF4B443C),
  inverseSurface: Color(0xFFECE5DA),
  onInverseSurface: Color(0xFF332E28),
  inversePrimary: Color(0xFF1F5A66),
);

/// The status colours a ColorScheme has no role for.
@immutable
class StatusColors extends ThemeExtension<StatusColors> {
  const StatusColors({
    required this.normal,
    required this.drop,
    required this.onDrop,
  });

  /// The Normal icon and word, on any surface.
  final Color normal;

  /// The Turun badge fill and what is on it.
  final Color drop;
  final Color onDrop;

  static const light = StatusColors(
    normal: Color(0xFF2D6A3A),
    drop: Color(0xFFB5400F),
    onDrop: Color(0xFFFFFFFF),
  );
  static const dark = StatusColors(
    normal: Color(0xFF9FD69C),
    drop: Color(0xFFFF9B6E),
    onDrop: Color(0xFF3B1100),
  );

  @override
  StatusColors copyWith({Color? normal, Color? drop, Color? onDrop}) =>
      StatusColors(
        normal: normal ?? this.normal,
        drop: drop ?? this.drop,
        onDrop: onDrop ?? this.onDrop,
      );

  @override
  StatusColors lerp(StatusColors? other, double t) => other == null
      ? this
      : StatusColors(
          normal: Color.lerp(normal, other.normal, t)!,
          drop: Color.lerp(drop, other.drop, t)!,
          onDrop: Color.lerp(onDrop, other.onDrop, t)!,
        );
}

final lightTheme = _theme(lightColors, StatusColors.light);
final darkTheme = _theme(darkColors, StatusColors.dark);

const _cardRadius = 16.0;
const _dialogRadius = 28.0;
const _fieldRadius = 8.0;
const _snackBarRadius = 12.0;

/// Tall enough for a thumb in a work glove.
const _buttonSize = Size(64, 52);

ThemeData _theme(ColorScheme colors, StatusColors status) {
  final text = _textTheme();
  const button = ButtonStyle(
    minimumSize: WidgetStatePropertyAll(_buttonSize),
    shape: WidgetStatePropertyAll(StadiumBorder()),
  );
  return ThemeData(
    colorScheme: colors,
    fontFamily: appFontFamily,
    textTheme: text,
    extensions: [status],
    appBarTheme: const AppBarThemeData(
      scrolledUnderElevation: 0,
      toolbarHeight: 64,
    ),
    navigationBarTheme: NavigationBarThemeData(
      height: 80,
      backgroundColor: colors.surfaceContainer,
      indicatorColor: colors.primaryContainer,
      labelTextStyle: WidgetStateProperty.resolveWith(
        (states) => states.contains(WidgetState.selected)
            ? text.labelMedium?.copyWith(color: colors.onPrimaryContainer)
            : text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: colors.surfaceContainerHigh,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_dialogRadius),
      ),
    ),
    cardTheme: CardThemeData(
      color: colors.surfaceContainerLow,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_cardRadius),
      ),
    ),
    filledButtonTheme: const FilledButtonThemeData(style: button),
    outlinedButtonTheme: const OutlinedButtonThemeData(style: button),
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: colors.primary,
      foregroundColor: colors.onPrimary,
      shape: const StadiumBorder(),
    ),
    inputDecorationTheme: InputDecorationThemeData(
      floatingLabelBehavior: FloatingLabelBehavior.always,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_fieldRadius),
      ),
    ),
    chipTheme: const ChipThemeData(shape: StadiumBorder()),
    snackBarTheme: SnackBarThemeData(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_snackBarRadius),
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: colors.surfaceContainerHigh,
    ),
    progressIndicatorTheme: ProgressIndicatorThemeData(
      linearTrackColor: colors.primaryContainer,
    ),
  );
}

/// The design's type scale: one step larger than Material's, to be read
/// outdoors. Colours come from the colour scheme.
TextTheme _textTheme() {
  TextStyle style(double size, double lineHeight, FontWeight weight) =>
      TextStyle(
        fontSize: size,
        height: lineHeight / size,
        fontWeight: weight,
        letterSpacing: 0,
      );
  return TextTheme(
    // The one number a screen is about.
    displaySmall: style(40, 44, FontWeight.w800).copyWith(
      letterSpacing: -0.5,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
    headlineSmall: style(24, 32, FontWeight.w700),
    titleLarge: style(22, 28, FontWeight.w700),
    titleMedium: style(18, 26, FontWeight.w700),
    titleSmall: style(16, 22, FontWeight.w600),
    bodyLarge: style(17, 26, FontWeight.w400),
    bodyMedium: style(15, 22, FontWeight.w400),
    bodySmall: style(13, 18, FontWeight.w500),
    labelLarge: style(16, 20, FontWeight.w700),
    labelMedium: style(13, 16, FontWeight.w700),
  );
}
