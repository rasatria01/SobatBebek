// O-03 dashboard charts (P1, M1): lines by calendar day. A null value breaks the
// line; it is never drawn as 0 or bridged.
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

/// One line; [dash] null draws it solid.
typedef TrendLine = ({
  String label,
  List<double?> values, // one per day
  Color color,
  List<int>? dash,
});

/// A number as written in Indonesian, without a trailing ",0".
String decimal(double value, [int digits = 1]) {
  var text = value.toStringAsFixed(digits);
  if (text.contains('.')) {
    text = text.replaceAll(RegExp(r'\.?0+$'), '');
  }
  return text.replaceAll('.', ',');
}

/// A mortality %: finer, and a death is never written as 0.
String mortalityPercent(double value) {
  final text = decimal(value, 2);
  return value > 0 && text == '0' ? '<0,01' : text;
}

List<FlSpot> spotsOf(List<double?> values) => [
  for (final (i, v) in values.indexed)
    v == null ? FlSpot.nullSpot : FlSpot(i.toDouble(), v),
];

const _axisWidth = 44.0;

class TrendChart extends StatelessWidget {
  const TrendChart({
    super.key,
    required this.lines,
    required this.maxY,
    required this.from,
    required this.to,
    this.markers = const [],
    this.height = 200,
  });

  /// Drawn in order, so the last one is on top.
  final List<TrendLine> lines;
  final double maxY; // split into four equal steps
  final DateTime from;
  final DateTime to;

  /// Day indexes marked with a numbered vertical line, in this order.
  final List<int> markers;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final small = theme.textTheme.bodySmall!;
    final dates = MaterialLocalizations.of(context);
    final last = to.difference(from).inDays;
    return Column(
      children: [
        SizedBox(
          height: height,
          child: Padding(
            // Room for the topmost axis label and a marker on the last day.
            padding: const EdgeInsets.only(top: 8, right: 8),
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: last < 1 ? 1 : last.toDouble(),
                minY: 0,
                maxY: maxY,
                lineTouchData: const LineTouchData(enabled: false),
                gridData: FlGridData(
                  drawVerticalLine: false,
                  horizontalInterval: maxY / 4,
                  getDrawingHorizontalLine: (_) =>
                      FlLine(color: colors.outlineVariant, strokeWidth: 1),
                ),
                borderData: FlBorderData(
                  border: Border(bottom: BorderSide(color: colors.outline)),
                ),
                titlesData: FlTitlesData(
                  topTitles: const AxisTitles(),
                  rightTitles: const AxisTitles(),
                  bottomTitles: const AxisTitles(),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: _axisWidth,
                      interval: maxY / 4,
                      getTitlesWidget: (value, meta) => SideTitleWidget(
                        meta: meta,
                        // Shrinks, rather than wraps, with large phone text.
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text('${decimal(value, 2)}%', style: small),
                        ),
                      ),
                    ),
                  ),
                ),
                extraLinesData: ExtraLinesData(
                  verticalLines: [
                    for (final (n, day) in markers.indexed)
                      VerticalLine(
                        x: day.toDouble(),
                        color: colors.onSurfaceVariant,
                        strokeWidth: 1,
                        label: VerticalLineLabel(
                          show: true,
                          // Neighbours take turns, so close ones stay legible.
                          alignment: n.isEven
                              ? Alignment.topRight
                              : Alignment.bottomRight,
                          padding: const EdgeInsets.symmetric(horizontal: 2),
                          style: small.copyWith(fontWeight: FontWeight.bold),
                          labelResolver: (_) => '${n + 1}',
                        ),
                      ),
                  ],
                ),
                lineBarsData: [
                  for (final line in lines)
                    LineChartBarData(
                      spots: spotsOf(line.values),
                      color: line.color,
                      barWidth: line.dash == null ? 3 : 2,
                      dashArray: line.dash,
                      dotData: FlDotData(
                        // A value between two gaps has no line to be seen on.
                        checkToShowDot: (spot, bar) {
                          final i = bar.spots.indexOf(spot);
                          bool gap(int j) =>
                              j < 0 ||
                              j >= bar.spots.length ||
                              bar.spots[j] == FlSpot.nullSpot;
                          return i >= 0 && gap(i - 1) && gap(i + 1);
                        },
                        getDotPainter: (_, _, _, _) => FlDotCirclePainter(
                          radius: 2.5,
                          color: line.color,
                          strokeWidth: 0,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: _axisWidth, top: 4),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(dates.formatShortMonthDay(from), style: small),
              if (to != from) Text(dates.formatShortMonthDay(to), style: small),
            ],
          ),
        ),
      ],
    );
  }
}

class Legend extends StatelessWidget {
  const Legend(this.lines, {super.key});

  final List<TrendLine> lines;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 16,
    runSpacing: 4,
    children: [
      for (final line in lines)
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _Swatch(line),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                line.label,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
    ],
  );
}

/// A short piece of the line, with its dashes.
class _Swatch extends StatelessWidget {
  const _Swatch(this.line);

  final TrendLine line;

  static const _width = 24.0;

  @override
  Widget build(BuildContext context) {
    final [on, off] = line.dash ?? const [24, 0];
    return SizedBox(
      width: _width,
      height: 3,
      child: Row(
        children: [
          for (var x = 0.0; x + on <= _width; x += on + off)
            Container(
              width: on.toDouble(),
              margin: EdgeInsets.only(
                right: x + 2 * on + off <= _width ? off.toDouble() : 0,
              ),
              color: line.color,
            ),
        ],
      ),
    );
  }
}
