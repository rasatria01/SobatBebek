// D-1: the themes carry the design tokens and stay readable.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sobat_bebek/app/theme.dart';

// The colour values of the design system's tokens, by token name.
const _light = <String, int>{
  'primary': 0xFF1F5A66,
  'on-primary': 0xFFFFFFFF,
  'primary-container': 0xFFCFE7E1,
  'on-primary-container': 0xFF0D3A41,
  'secondary': 0xFF76522F,
  'on-secondary': 0xFFFFFFFF,
  'secondary-container': 0xFFF1E1C4,
  'on-secondary-container': 0xFF3A2812,
  'tertiary': 0xFF8A5300,
  'on-tertiary': 0xFFFFFFFF,
  'tertiary-container': 0xFFFFDFA8,
  'on-tertiary-container': 0xFF3A2300,
  'error': 0xFFA8261D,
  'on-error': 0xFFFFFFFF,
  'error-container': 0xFFFBDCD7,
  'on-error-container': 0xFF5C130D,
  'surface': 0xFFFBF8F2,
  'on-surface': 0xFF29241F,
  'on-surface-variant': 0xFF5B5248,
  'surface-container-low': 0xFFF6F1E8,
  'surface-container': 0xFFF1EBE0,
  'surface-container-high': 0xFFEBE4D7,
  'surface-container-highest': 0xFFE4DCCD,
  'outline': 0xFF857A6D,
  'outline-variant': 0xFFD6CDBF,
  'inverse-surface': 0xFF332E28,
  'inverse-on-surface': 0xFFF6EFE5,
  'inverse-primary': 0xFF94D1D9,
};

const _dark = <String, int>{
  'primary': 0xFF94D1D9,
  'on-primary': 0xFF00363D,
  'primary-container': 0xFF1C4C55,
  'on-primary-container': 0xFFCFEEF1,
  'secondary': 0xFFE3C29C,
  'on-secondary': 0xFF412B12,
  'secondary-container': 0xFF5B4126,
  'on-secondary-container': 0xFFF6DFC2,
  'tertiary': 0xFFFFBA52,
  'on-tertiary': 0xFF442A00,
  'tertiary-container': 0xFF653F00,
  'on-tertiary-container': 0xFFFFDFA8,
  'error': 0xFFFFB4AA,
  'on-error': 0xFF690A05,
  'error-container': 0xFF8C1D16,
  'on-error-container': 0xFFFFDAD5,
  'surface': 0xFF16130F,
  'on-surface': 0xFFECE5DA,
  'on-surface-variant': 0xFFCDC3B5,
  'surface-container-low': 0xFF1E1A16,
  'surface-container': 0xFF231F1A,
  'surface-container-high': 0xFF2D2823,
  'surface-container-highest': 0xFF38322C,
  'outline': 0xFF988D80,
  'outline-variant': 0xFF4B443C,
  'inverse-surface': 0xFFECE5DA,
  'inverse-on-surface': 0xFF332E28,
  'inverse-primary': 0xFF1F5A66,
};

Map<String, Color> _roles(ColorScheme c) => {
  'primary': c.primary,
  'on-primary': c.onPrimary,
  'primary-container': c.primaryContainer,
  'on-primary-container': c.onPrimaryContainer,
  'secondary': c.secondary,
  'on-secondary': c.onSecondary,
  'secondary-container': c.secondaryContainer,
  'on-secondary-container': c.onSecondaryContainer,
  'tertiary': c.tertiary,
  'on-tertiary': c.onTertiary,
  'tertiary-container': c.tertiaryContainer,
  'on-tertiary-container': c.onTertiaryContainer,
  'error': c.error,
  'on-error': c.onError,
  'error-container': c.errorContainer,
  'on-error-container': c.onErrorContainer,
  'surface': c.surface,
  'on-surface': c.onSurface,
  'on-surface-variant': c.onSurfaceVariant,
  'surface-container-low': c.surfaceContainerLow,
  'surface-container': c.surfaceContainer,
  'surface-container-high': c.surfaceContainerHigh,
  'surface-container-highest': c.surfaceContainerHighest,
  'outline': c.outline,
  'outline-variant': c.outlineVariant,
  'inverse-surface': c.inverseSurface,
  'inverse-on-surface': c.onInverseSurface,
  'inverse-primary': c.inversePrimary,
};

/// WCAG 2 contrast ratio.
double _contrast(Color a, Color b) {
  final x = a.computeLuminance() + 0.05;
  final y = b.computeLuminance() + 0.05;
  return x > y ? x / y : y / x;
}

/// Foreground and background token of every pair that carries text.
final _textPairs = [
  ('on-primary', 'primary'),
  ('on-primary-container', 'primary-container'),
  ('on-secondary', 'secondary'),
  ('on-secondary-container', 'secondary-container'),
  ('on-tertiary', 'tertiary'),
  ('on-tertiary-container', 'tertiary-container'),
  ('on-error', 'error'),
  ('on-error-container', 'error-container'),
  ('inverse-on-surface', 'inverse-surface'),
  ('inverse-primary', 'inverse-surface'),
  for (final surface in [
    'surface',
    'surface-container-low',
    'surface-container',
    'surface-container-high',
    'surface-container-highest',
  ]) ...[('on-surface', surface), ('on-surface-variant', surface)],
];

void main() {
  test('D-1 FontWeight moves the weight of the variable font', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final font = FontLoader(appFontFamily)
      ..addFont(rootBundle.load('assets/fonts/PlusJakartaSans.ttf'));
    await font.load();

    double width(FontWeight weight) => (TextPainter(
      text: TextSpan(
        text: 'Simpan catatan harian',
        style: TextStyle(fontFamily: appFontFamily, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
    )..layout()).width;

    // Heavier glyphs are wider; a Flutter that ignores the axis gives equal
    // widths, and then the theme needs fontVariations.
    expect(width(FontWeight.w800), greaterThan(width(FontWeight.w400)));
  });

  for (final (name, theme, brightness, tokens) in [
    ('light', lightTheme, Brightness.light, _light),
    ('dark', darkTheme, Brightness.dark, _dark),
  ]) {
    test('D-1 $name theme uses the token colours', () {
      expect(theme.brightness, brightness);
      expect(_roles(theme.colorScheme), {
        for (final MapEntry(:key, :value) in tokens.entries) key: Color(value),
      });
    });

    test('D-1 $name text pairs reach 4.5:1', () {
      final colors = _roles(theme.colorScheme);
      for (final (foreground, background) in _textPairs) {
        expect(
          _contrast(colors[foreground]!, colors[background]!),
          greaterThanOrEqualTo(4.5),
          reason: '$foreground on $background',
        );
      }
    });
  }
}
