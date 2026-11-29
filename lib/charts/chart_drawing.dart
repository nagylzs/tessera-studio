import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:tessera_flutter/tessera_flutter.dart';

import '../l10n/generated/app_localizations.dart';
import 'chart_content.dart';
import 'chart_settings.dart';

/// Draws [content] with fl_chart: this file is the whole adapter between
/// the engine's chart data and the chart package. Reshaped from the tessera
/// example app's `chart_widgets.dart`.
class ChartFigure extends StatelessWidget {
  const ChartFigure({super.key, required this.content});

  final ChartContent content;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (content.problem case final problem?) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            chartProblemText(l10n, problem),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    // the pane's size, for the room the legend may take
    return LayoutBuilder(
      builder: (context, pane) {
        if (content.scatter case final data?) {
          return _scatter(context, data, pane);
        }
        final data = content.data!;
        return switch (content.kind) {
          ChartKind.bar => _bars(context, data, pane, stacked: false),
          ChartKind.stacked => _bars(context, data, pane, stacked: true),
          ChartKind.line => _line(context, data, pane),
          ChartKind.pie => _pie(context, data, pane),
          ChartKind.scatter => throw StateError(
            'a scatter chart has no ChartData',
          ),
        };
      },
    );
  }
}

/// Why there is no chart, for the user.
String chartProblemText(AppLocalizations l10n, ChartProblem problem) =>
    switch (problem) {
      ChartProblem.nothing => l10n.chartNothing,
      ChartProblem.needsTwoValues => l10n.chartNeedsTwoValues,
      ChartProblem.needsTwoValuesOrRecords => l10n.chartNeedsTwoValuesOrRecords,
      ChartProblem.needsTwoMeasures => l10n.chartNeedsTwoMeasures,
      ChartProblem.noBreakdown => l10n.chartNoBreakdown,
      ChartProblem.noPositive => l10n.chartNoPositive,
    };

/// A palette of visually distinct hues, one per series, computed in OKLCH
/// like the grid's hue levels; the first hue is the theme's primary.
List<Color> seriesColors(BuildContext context, int count) =>
    seriesColorsOf(Theme.of(context).colorScheme, count);

/// [seriesColors] in a given [scheme].
List<Color> seriesColorsOf(ColorScheme scheme, int count) {
  final start = Oklch.fromArgb(scheme.primary.toARGB32()).hue;
  final dark = scheme.brightness == Brightness.dark;
  return [
    for (var i = 0; i < math.max(count, 1); i++)
      Color(
        Oklch(
          dark ? 0.72 : 0.58,
          0.14,
          (start + i * HueLevels.goldenAngle) % 360,
        ).toArgb(),
      ),
  ];
}

/// A round tick interval (1, 2, 5 × 10ⁿ) giving about [ticks] steps
/// over [range]; fl_chart's default crowds the axis on a tall chart.
double niceInterval(double range, {int ticks = 8}) {
  if (range <= 0 || !range.isFinite) return 1;
  final raw = range / ticks;
  final magnitude = math
      .pow(10, (math.log(raw) / math.ln10).floor())
      .toDouble();
  final unit = raw / magnitude;
  final step = unit <= 1
      ? 1.0
      : unit <= 2
      ? 2.0
      : unit <= 5
      ? 5.0
      : 10.0;
  return step * magnitude;
}

/// Ticks that fit an axis of [extent] pixels, one per [per] pixels.
int ticksFor(double extent, {double per = 50}) =>
    (extent / per).floor().clamp(3, 8);

/// An axis over [values]: a [niceInterval] for its extent (including zero
/// unless [includeZero] is false) and the extent rounded outwards to whole
/// intervals, so the axis ends on labelled ticks instead of a max label
/// overlapping the tick below it. Whole units on a period axis
/// ([minInterval] 1).
class AxisRange {
  factory AxisRange(
    Iterable<double> values, {
    bool includeZero = true,
    int ticks = 8,
    double minInterval = 0,
  }) {
    var lo = includeZero ? 0.0 : double.infinity;
    var hi = includeZero ? 0.0 : double.negativeInfinity;
    for (final v in values) {
      if (v < lo) lo = v;
      if (v > hi) hi = v;
    }
    if (!lo.isFinite) lo = hi = 0;
    final interval = math.max(niceInterval(hi - lo, ticks: ticks), minInterval);
    final min = (lo / interval).floorToDouble() * interval;
    final max = (hi / interval).ceilToDouble() * interval;
    return AxisRange._(interval, min, max == min ? min + interval : max);
  }

  const AxisRange._(this.interval, this.min, this.max);

  final double interval;
  final double min;
  final double max;

  /// The labelled positions, for measuring and comparing their labels.
  Iterable<double> get ticks sync* {
    final count = ((max - min) / interval).round();
    for (var i = 0; i <= count; i++) {
      yield min + i * interval;
    }
  }
}

/// [values] with room beyond them for a dot of [radius] on an axis [extent]
/// long. An [AxisRange] alone ends close to any value near a round number,
/// with its dot half over the edge of the plot. Values that are not negative
/// stay so: an axis into the negatives would suggest there are some.
List<double> withDotRoom(
  Iterable<double> values, {
  required double extent,
  required double radius,
}) {
  if (values.isEmpty) return const [];
  final lo = values.reduce(math.min);
  final hi = values.reduce(math.max);
  final span = hi - lo;
  final free = extent - 2 * radius;
  final room = span == 0
      ? (lo == 0 ? 1.0 : lo.abs() * 0.05)
      : free > 0
      ? span * radius / free
      : span;
  return [...values, lo >= 0 ? math.max(lo - room, 0.0) : lo - room, hi + room];
}

/// How the numbers of an axis read in [locale]: short forms ("12K", "3.4M")
/// from five digits up, unless they would make two ticks read the same,
/// and as many decimals as the interval needs.
String Function(double) axisNumbers(AxisRange range, String locale) {
  final biggest = math.max(range.min.abs(), range.max.abs());
  final decimals = range.interval >= 1
      ? 0
      : (-math.log(range.interval) / math.ln10).ceil().clamp(1, 6);
  final plain = intl.NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = decimals
    ..minimumFractionDigits = decimals;
  if (biggest < 10000) return plain.format;
  final short = intl.NumberFormat.compact(locale: locale)
    ..maximumFractionDigits = 1;
  final labels = range.ticks.map(short.format).toList();
  return labels.toSet().length == labels.length ? short.format : plain.format;
}

/// Width of [text] in [style], at the user's text size.
double _textWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textDirection: TextDirection.ltr,
    textScaler: MediaQuery.textScalerOf(context),
    maxLines: 1,
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}

/// Reserved width for the [numbers] of the ticks of [range]: the widest,
/// and the gap fl_chart leaves ([SideTitleWidget.space]).
double _axisWidth(
  BuildContext context,
  AxisRange range,
  String Function(double) numbers,
  TextStyle style,
) =>
    [for (final v in range.ticks) _textWidth(context, numbers(v), style)]
        .fold(24.0, math.max) +
    12;

const _axisFontSize = 10.0;

/// Set on the style, not inherited: [_bottomSize] depends on it.
const _axisLineHeight = 1.3;

TextStyle _axisStyle(BuildContext context) => TextStyle(
  fontSize: _axisFontSize,
  height: _axisLineHeight,
  color: Theme.of(context).colorScheme.onSurfaceVariant,
);

/// How much larger than usual the user has their text, on axis labels.
double chartTextScale(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(_axisFontSize) / _axisFontSize;

/// The least height a [ChartFigure] can be drawn in: the labels under the
/// plot, a full legend, and some plot.
double chartMinHeight(BuildContext context) =>
    100 + 50 * chartTextScale(context);

/// The gap fl_chart leaves above a bottom title ([SideTitleWidget.space]).
const _bottomGap = 8.0;

/// Height of the bottom titles: [lines] lines of labels at the user's text
/// size. A fixed height only fits the size it was tried at: with text at
/// 150 % in the system, two lines overflowed 48. Each line is a [Text] of
/// its own, which rounds its height up, hence by line and not in total.
double _bottomSize(BuildContext context, int lines) {
  final line = chartTextScale(context) * _axisFontSize * _axisLineHeight;
  return lines * line.ceilToDouble() + _bottomGap;
}

/// The least height a legend gets before it scrolls: four lines of it at
/// the usual text size.
const _legendMinHeight = 76.0;

/// The height a legend may take in a chart of the [pane]'s size: a quarter
/// of it, at least [_legendMinHeight]. A pie's ([round]) gets a third, as
/// the names of its slices are nowhere else, and all that is left under a
/// circle as wide as the pane. A legend only takes what it needs: the plot
/// keeps the rest.
double legendRoom(BoxConstraints pane, {bool round = false}) {
  if (!pane.hasBoundedHeight) return _legendMinHeight;
  return [
    _legendMinHeight,
    pane.maxHeight / (round ? 3 : 4),
    if (round && pane.hasBoundedWidth) pane.maxHeight - pane.maxWidth,
  ].reduce(math.max);
}

/// The legend fl_chart does not draw: a swatch per series. Scrolls when
/// there is no room for it all, with its scroll bar always shown then: one
/// that only appears on a hover or a drag hid a pie's last slice on the web
/// (2026-11-08).
class _Legend extends StatefulWidget {
  const _Legend(
    this.labels,
    this.colors, {
    required this.room,
    this.selected,
    this.onTap,
  });

  final List<String> labels;
  final List<Color> colors;

  /// The entry to stand out, a pie's shown slice.
  final int? selected;

  /// Where a tap on an entry picks its series or slice.
  final ValueChanged<int>? onTap;

  /// The most height it takes, see [legendRoom].
  final double room;

  @override
  State<_Legend> createState() => _LegendState();
}

class _LegendState extends State<_Legend> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 4),
    child: ConstrainedBox(
      constraints: BoxConstraints(maxHeight: widget.room),
      // the bar below, not the one a desktop adds on its own as well
      child: ScrollConfiguration(
        behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
        child: Scrollbar(
          controller: _scroll,
          thumbVisibility: true,
          child: SingleChildScrollView(
            controller: _scroll,
            // the bar's own lane
            padding: const EdgeInsets.only(right: 12),
            child: Wrap(
              spacing: 12,
              runSpacing: 4,
              children: [
                for (var i = 0; i < widget.labels.length; i++)
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 220),
                    child: _entry(context, i),
                  ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _entry(BuildContext context, int i) {
    final style = Theme.of(context).textTheme.bodySmall;
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 12, height: 12, color: widget.colors[i]),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            widget.labels[i],
            style: i == widget.selected
                ? style?.copyWith(fontWeight: FontWeight.bold)
                : style,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
    final onTap = widget.onTap;
    if (onTap == null) return row;
    return InkWell(
      onTap: () => onTap(i),
      borderRadius: BorderRadius.circular(4),
      child: Semantics(
        button: true,
        selected: i == widget.selected,
        child: row,
      ),
    );
  }
}

/// Axis titles: numbers on the left at the ticks of [left], [bottom] below.
/// fl_chart labels the axis ends as well, so the charts round their ranges
/// to whole intervals ([AxisRange]) and the end labels fall on ticks.
FlTitlesData _titles(
  BuildContext context, {
  required AxisRange left,
  required Widget Function(double value, TitleMeta meta) bottom,
  double? bottomInterval,
  int bottomLines = 1,
  // the end labels of a numeric or time axis collide with their neighbours
  bool bottomEnds = true,
}) {
  final numbers = axisNumbers(left, Localizations.localeOf(context).toString());
  final style = _axisStyle(context);
  return FlTitlesData(
    topTitles: const AxisTitles(),
    rightTitles: const AxisTitles(),
    leftTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: _axisWidth(context, left, numbers, style),
        interval: left.interval,
        getTitlesWidget: (v, meta) => SideTitleWidget(
          meta: meta,
          child: Text(numbers(v), style: style, softWrap: false),
        ),
      ),
    ),
    bottomTitles: AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: _bottomSize(context, bottomLines),
        interval: bottomInterval,
        minIncluded: bottomEnds,
        maxIncluded: bottomEnds,
        getTitlesWidget: bottom,
      ),
    ),
  );
}

/// Grid lines on the same intervals as the titles.
FlGridData _grid(
  BuildContext context,
  double horizontalInterval, {
  double? verticalInterval,
}) {
  final line = FlLine(
    color: Theme.of(context).colorScheme.outlineVariant,
    strokeWidth: 1,
  );
  return FlGridData(
    horizontalInterval: horizontalInterval,
    drawVerticalLine: verticalInterval != null,
    verticalInterval: verticalInterval,
    getDrawingHorizontalLine: (_) => line,
    getDrawingVerticalLine: (_) => line,
  );
}

/// A bottom title for a numeric or period axis.
Widget _bottomTitle(BuildContext context, String text, TitleMeta meta) =>
    SideTitleWidget(
      meta: meta,
      child: Text(text, style: _axisStyle(context)),
    );

/// Room on the right for a bottom title near the chart's edge.
const _rightMargin = EdgeInsets.only(right: 24);

/// fl_chart's default wraps a group's name and value into many lines.
const _tooltipWidth = 260.0;

TextStyle _tooltipStyle(BuildContext context) =>
    TextStyle(color: Theme.of(context).colorScheme.onInverseSurface);

Color _tooltipColor(BuildContext context) =>
    Theme.of(context).colorScheme.inverseSurface;

/// A date, short enough for an axis: the time only when it has one.
String _dateText(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  final date = '${d.year}-${two(d.month)}-${two(d.day)}';
  return d.hour == 0 && d.minute == 0 && d.second == 0
      ? date
      : '$date ${two(d.hour)}:${two(d.minute)}';
}

/// One group's own name. A raw date reads short: the engine's default has
/// the whole timestamp, which fits a table's column but not an axis.
String groupText(TesseraStrings strings, DimensionValue e) => switch (e.value) {
  null => strings.emptyGroup,
  final DateTime d => _dateText(d),
  final value => strings.formatValue(e.dimension, value),
};

/// A group's label with its ancestors when it sits deeper than the first
/// level (visible leaves under an expanded group): "Electronics › Africa",
/// so two "(empty)" groups — or 2024's Q1 and 2025's — can be told apart.
/// [own] names the summary, which has no path.
String pathLabel(
  TesseraStrings strings,
  DimensionPath path,
  String own, {
  String separator = ' › ',
}) => path.isRoot
    ? own
    : path.entries.map((e) => groupText(strings, e)).join(separator);

List<String> _categoryLabels(BuildContext context, ChartData data) {
  final strings = TesseraLocalizations.of(context);
  return [for (final c in data.categories) pathLabel(strings, c.path, c.label)];
}

List<String> _seriesLabels(BuildContext context, ChartData data) {
  final strings = TesseraLocalizations.of(context);
  return [for (final s in data.series) pathLabel(strings, s.path, s.label)];
}

/// Whether any category sits below the first level.
bool deepCategories(ChartData data) =>
    data.categories.any((c) => c.path.length > 1);

/// Lines of a category's label: its ancestors above it when it has any.
int _categoryLines(ChartData data) => deepCategories(data) ? 2 : 1;

/// Narrowest slot a category's name is written in: narrower ones share
/// their name's slot with their neighbours, whose names are left out. Text
/// may be cut short and still say something; a date or a number may not,
/// so it needs its whole width.
double _minLabelWidth(BuildContext context, ChartData data, TextStyle style) {
  final atLeast = 48.0 * chartTextScale(context);
  final strings = TesseraLocalizations.of(context);
  final cs = data.categories;
  if (!cs.every((c) => c.value is DateTime || c.value is num)) return atLeast;
  return cs
          .map(
            (c) =>
                _textWidth(context, pathLabel(strings, c.path, c.label), style),
          )
          .fold(atLeast - 8, math.max) +
      8;
}

/// Bottom titles naming the categories at integer positions; a deep
/// category's own label goes on a second line under its ancestors
/// ("Electronics › North America" would not fit). Where they do not all
/// fit only every n-th is written; the tooltip names the others.
Widget Function(double, TitleMeta) _categoryTitles(
  BuildContext context,
  ChartData data,
) {
  final strings = TesseraLocalizations.of(context);
  final style = _axisStyle(context);
  final minWidth = _minLabelWidth(context, data, style);
  final ancestorsOf = [
    for (final c in data.categories)
      c.path.length > 1
          ? c.path.entries
                .take(c.path.length - 1)
                .map((e) => groupText(strings, e))
                .join(' › ')
          : null,
  ];
  return (v, meta) {
    final i = v.round();
    if ((v - i).abs() > 1e-6 || i < 0 || i >= data.categories.length) {
      return const SizedBox.shrink();
    }
    final slot = meta.parentAxisSize / data.categories.length;
    final step = (minWidth / slot).ceil().clamp(1, 1 << 20);
    if (i % step != 0) return const SizedBox.shrink();
    final category = data.categories[i];
    final own = category.path.isRoot
        ? category.label
        : groupText(strings, category.path.last);
    final ancestors = ancestorsOf[i];
    Widget line(String text) => Text(
      text,
      style: style,
      maxLines: 1,
      softWrap: false,
      textAlign: TextAlign.center,
      overflow: TextOverflow.ellipsis,
    );
    // the label's own stretch of the axis, halfway to its neighbours' on
    // either side, cut where the chart ends: kept on the chart there, it
    // would otherwise slide over the next label (found 2026-11-08)
    final centre = (i + 0.5) * slot;
    final from = math.max(0.0, centre - step * slot / 2);
    final to = math.min(meta.parentAxisSize, centre + step * slot / 2);
    // a little air, or neighbours cut short read as one word
    final width = math.max(to - from - 4, 0.0);
    return SideTitleWidget(
      // fl_chart measures the child once and keeps that for good, so a
      // label whose width changed with the pane stayed where its old width
      // had been fitted in, over its neighbour (found 2026-11-29 on the Mac)
      key: ValueKey((i, width)),
      meta: meta,
      // a name wider than its bar stays on the chart at both ends
      fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
      child: SizedBox(
        width: width,
        child: ancestors == null
            ? line(own)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [line(ancestors), line(own)],
              ),
      ),
    );
  };
}

/// Grouped or stacked bars: one group per category, one rod per series
/// (or one rod with a stack item per series).
Widget _bars(
  BuildContext context,
  ChartData data,
  BoxConstraints pane, {
  required bool stacked,
}) {
  final strings = TesseraLocalizations.of(context);
  final colors = seriesColors(context, data.series.length);
  final labels = _categoryLabels(context, data);
  final series = _seriesLabels(context, data);
  final tops = <double>[];
  final groups = <BarChartGroupData>[];
  // rod widths so the groups fill the chart, set once the width is known
  double rodWidth(double chartWidth) {
    final slots =
        data.categories.length * (stacked ? 2 : data.series.length + 1);
    return ((chartWidth - 60) / math.max(slots, 1)).clamp(1.0, 56.0);
  }

  for (var i = 0; i < data.categories.length; i++) {
    if (stacked) {
      // positives stack upwards from 0, negatives downwards
      var top = 0.0, bottom = 0.0;
      final items = <BarChartRodStackItem>[];
      for (var s = 0; s < data.series.length; s++) {
        final v = data.series[s].values[i];
        if (v == null || v == 0) continue;
        if (v > 0) {
          items.add(BarChartRodStackItem(top, top + v, colors[s]));
          top += v;
        } else {
          items.add(BarChartRodStackItem(bottom + v, bottom, colors[s]));
          bottom += v;
        }
      }
      tops.addAll([top, bottom]);
      groups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              fromY: bottom,
              toY: top,
              rodStackItems: items,
              color: Colors.transparent,
              borderRadius: BorderRadius.zero,
            ),
          ],
        ),
      );
    } else {
      tops.addAll([for (final s in data.series) s.values[i] ?? 0]);
      groups.add(
        BarChartGroupData(
          x: i,
          barsSpace: 1,
          barRods: [
            for (var s = 0; s < data.series.length; s++)
              BarChartRodData(
                toY: data.series[s].values[i] ?? 0,
                color: colors[s],
                borderRadius: BorderRadius.zero,
              ),
          ],
        ),
      );
    }
  }
  return Column(
    children: [
      Expanded(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final range = AxisRange(
              tops,
              ticks: ticksFor(constraints.maxHeight),
            );
            return BarChart(
              BarChartData(
                minY: range.min,
                maxY: range.max,
                barGroups: [
                  for (final g in groups)
                    g.copyWith(
                      barRods: [
                        for (final r in g.barRods)
                          r.copyWith(width: rodWidth(constraints.maxWidth)),
                      ],
                    ),
                ],
                titlesData: _titles(
                  context,
                  left: range,
                  bottom: _categoryTitles(context, data),
                  bottomLines: _categoryLines(data),
                ),
                gridData: _grid(context, range.interval),
                borderData: FlBorderData(show: false),
                barTouchData: BarTouchData(
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (_) => _tooltipColor(context),
                    fitInsideHorizontally: true,
                    fitInsideVertically: true,
                    maxContentWidth: _tooltipWidth,
                    getTooltipItem: (group, gi, rod, ri) {
                      final text = stacked
                          ? [
                              labels[group.x],
                              for (var s = 0; s < data.series.length; s++)
                                if (data.series[s].values[group.x]
                                    case final v?)
                                  '${series[s]}: ${strings.formatNumber(v)}',
                            ].join('\n')
                          : '${labels[group.x]}\n${series[ri]}: '
                                '${strings.formatNumber(data.series[ri].values[group.x] ?? 0)}';
                      return BarTooltipItem(text, _tooltipStyle(context));
                    },
                  ),
                ),
              ),
              duration: Duration.zero,
            );
          },
        ),
      ),
      if (data.series.length > 1 || !data.series.first.path.isRoot)
        _Legend(series, colors, room: legendRoom(pane)),
    ],
  );
}

/// A line chart's horizontal axis.
sealed class LineAxis {
  const LineAxis();

  /// A period axis when every category is a period of one length, a numeric
  /// one when every value is a plain number, else evenly spaced names.
  static LineAxis of(ChartData data) {
    final cs = data.categories;
    // a single point has no scale, and would sit at the end of one
    if (cs.length < 2) return const CategoryAxis();
    final periods = {for (final c in cs) _periodOf(c)};
    if (periods.length == 1 && periods.first != null) {
      return PeriodAxis(periods.first!);
    }
    // a timestamp column with some values at midnight is still timestamps
    if (cs.every((c) => c.value is DateTime)) {
      return const PeriodAxis(ChartPeriod.instant);
    }
    // a date part without a period start (a month on its own, a weekday)
    // is a number too, but an ordinal one: its months are named
    if (cs.every(
      (c) =>
          c.number != null &&
          c.path.entries.isNotEmpty &&
          c.path.last.dimension is! DatePartDimension,
    )) {
      return const NumericAxis();
    }
    return const CategoryAxis();
  }
}

final class CategoryAxis extends LineAxis {
  const CategoryAxis();
}

final class NumericAxis extends LineAxis {
  const NumericAxis();
}

final class PeriodAxis extends LineAxis {
  const PeriodAxis(this.period);

  final ChartPeriod period;
}

/// The length of the periods on a time axis. Its positions count these,
/// so that the labels fall on whole years or months rather than wherever
/// a number of days ends, and a month without sales leaves its gap.
enum ChartPeriod { year, quarter, month, week, day, instant }

ChartPeriod? _periodOf(ChartCategory c) {
  if (c.periodStart == null) return null;
  if (c.value case final DateTime d) {
    final midnight = d.hour == 0 && d.minute == 0 && d.second == 0;
    return midnight ? ChartPeriod.day : ChartPeriod.instant;
  }
  bool has(DatePart part) => c.path.entries.any(
    (e) =>
        e.dimension is DatePartDimension &&
        (e.dimension as DatePartDimension).part == part,
  );
  final last = c.path.last.dimension;
  if (last is! DatePartDimension) return null;
  return switch (last.part) {
    DatePart.year => ChartPeriod.year,
    DatePart.quarter => ChartPeriod.quarter,
    DatePart.month => ChartPeriod.month,
    DatePart.week => ChartPeriod.week,
    // the 5th of no month in particular, or 14:00 of no day: not positions
    DatePart.day => has(DatePart.month) ? ChartPeriod.day : null,
    DatePart.hour => has(DatePart.day) ? ChartPeriod.instant : null,
    DatePart.weekday => null,
  };
}

const _dayMs = 86400000.0;

/// [date]'s position on an axis of [period]s.
double periodPosition(ChartPeriod period, DateTime date) => switch (period) {
  ChartPeriod.year => date.year.toDouble(),
  ChartPeriod.quarter => (date.year * 4 + (date.month - 1) ~/ 3).toDouble(),
  ChartPeriod.month => (date.year * 12 + date.month - 1).toDouble(),
  // 1970-01-05 was a Monday, so whole numbers are the ISO weeks' Mondays
  ChartPeriod.week =>
    ((date.millisecondsSinceEpoch / _dayMs - 4) / 7).roundToDouble(),
  ChartPeriod.day => (date.millisecondsSinceEpoch / _dayMs).roundToDouble(),
  ChartPeriod.instant => date.millisecondsSinceEpoch / _dayMs,
};

/// The label of position [v] on an axis of [period]s.
String periodLabel(ChartPeriod period, double v, TesseraStrings strings) {
  String two(int n) => n.toString().padLeft(2, '0');
  String date(DateTime d) => '${d.year}-${two(d.month)}-${two(d.day)}';
  final n = v.round();
  return switch (period) {
    ChartPeriod.year => '$n',
    ChartPeriod.quarter => '${n ~/ 4} ${strings.quarter(n % 4 + 1)}',
    ChartPeriod.month => '${n ~/ 12}-${two(n % 12 + 1)}',
    ChartPeriod.week => date(
      DateTime.fromMillisecondsSinceEpoch(
        ((v * 7 + 4) * _dayMs).round(),
        isUtc: true,
      ),
    ),
    ChartPeriod.day || ChartPeriod.instant => date(
      DateTime.fromMillisecondsSinceEpoch((v * _dayMs).round(), isUtc: true),
    ),
  };
}

/// One line per series, on the axis [LineAxis.of] finds.
Widget _line(BuildContext context, ChartData source, BoxConstraints pane) {
  final strings = TesseraLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  // an empty group has no place on a numeric or time axis, but is a
  // category like any other on a categorical one
  final trimmed = source.withoutEmpty();
  final axis = LineAxis.of(trimmed);
  final data = axis is CategoryAxis ? source : trimmed;
  final colors = seriesColors(context, data.series.length);
  final series = _seriesLabels(context, data);
  final labels = _categoryLabels(context, data);
  double x(int i) => switch (axis) {
    PeriodAxis(:final period) => periodPosition(
      period,
      data.categories[i].periodStart!,
    ),
    NumericAxis() => data.categories[i].number!.toDouble(),
    CategoryAxis() => i.toDouble(),
  };
  final labelAt = <double, String>{
    for (var i = 0; i < data.categories.length; i++) x(i): labels[i],
  };
  return Column(
    children: [
      Expanded(
        child: Padding(
          padding: _rightMargin,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final range = AxisRange([
                for (final s in data.series)
                  for (final v in s.values) ?v,
              ], ticks: ticksFor(constraints.maxHeight));
              // a real axis is rounded to its ticks too; positions stay
              final xRange = axis is CategoryAxis || data.categories.isEmpty
                  ? null
                  : AxisRange(
                      [for (var i = 0; i < data.categories.length; i++) x(i)],
                      includeZero: false,
                      ticks: ticksFor(
                        constraints.maxWidth,
                        // dates are wide
                        per:
                            (axis is PeriodAxis ? 110 : 90) *
                            chartTextScale(context),
                      ),
                      minInterval: axis is PeriodAxis ? 1 : 0,
                    );
              final numbers = xRange == null
                  ? null
                  : axisNumbers(xRange, locale);
              Widget bottom(double v, TitleMeta meta) => switch (axis) {
                CategoryAxis() => _categoryTitles(context, data)(v, meta),
                NumericAxis() => _bottomTitle(context, numbers!(v), meta),
                PeriodAxis(:final period) => _bottomTitle(
                  context,
                  periodLabel(period, v, strings),
                  meta,
                ),
              };
              // half a slot of room at both ends of a categorical axis
              return LineChart(
                LineChartData(
                  minY: range.min,
                  maxY: range.max,
                  minX: xRange?.min ?? -0.5,
                  maxX: xRange?.max ?? data.categories.length - 0.5,
                  lineBarsData: [
                    for (var s = 0; s < data.series.length; s++)
                      LineChartBarData(
                        color: colors[s],
                        barWidth: 2,
                        dotData: FlDotData(show: data.categories.length <= 60),
                        spots: [
                          for (var i = 0; i < data.categories.length; i++)
                            if (data.series[s].values[i] case final v?)
                              FlSpot(x(i), v)
                            // a blank cell breaks the line on a categorical
                            // axis; on a real axis there is simply no point
                            else if (axis is CategoryAxis)
                              FlSpot.nullSpot,
                        ],
                      ),
                  ],
                  titlesData: _titles(
                    context,
                    left: range,
                    bottom: bottom,
                    bottomInterval: xRange?.interval ?? 1,
                    bottomEnds: xRange == null,
                    bottomLines: xRange == null ? _categoryLines(data) : 1,
                  ),
                  gridData: _grid(context, range.interval),
                  borderData: FlBorderData(show: false),
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => _tooltipColor(context),
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      maxContentWidth: _tooltipWidth,
                      getTooltipItems: (spots) => [
                        for (var k = 0; k < spots.length; k++)
                          LineTooltipItem(
                            [
                              if (k == 0) labelAt[spots[k].x] ?? '',
                              '${series[spots[k].barIndex]}: '
                                  '${strings.formatNumber(spots[k].y)}',
                            ].join('\n'),
                            _tooltipStyle(context),
                          ),
                      ],
                    ),
                  ),
                ),
                duration: Duration.zero,
              );
            },
          ),
        ),
      ),
      if (data.series.length > 1 || !data.series.first.path.isRoot)
        _Legend(series, colors, room: legendRoom(pane)),
    ],
  );
}

Widget _pie(BuildContext context, ChartData data, BoxConstraints pane) =>
    _Pie(data: data, pane: pane);

/// One series as a pie, the largest slice first, see [pieSlices]; the
/// legend carries the percentages too small to fit on their slice.
///
/// fl_chart has no tooltip for a pie, so it has its own: a slice under the
/// pointer, or the last one tapped (on the pie or in the legend, where a
/// thin slice is easier to hit), stands out, and a box names its group, its
/// value and its share. A second tap on it, or one beside the pie, hides it.
class _Pie extends StatefulWidget {
  const _Pie({required this.data, required this.pane});

  final ChartData data;
  final BoxConstraints pane;

  @override
  State<_Pie> createState() => _PieState();
}

class _PieState extends State<_Pie> {
  /// The slice under a mouse, and the one last tapped, by position.
  int? _hovered;
  int? _tapped;

  int? get _shown => _hovered ?? _tapped;

  @override
  void didUpdateWidget(_Pie old) {
    super.didUpdateWidget(old);
    // other slices: what was picked may be another group now, or none
    if (!identical(old.data, widget.data)) _hovered = _tapped = null;
  }

  void _tap(int index) =>
      setState(() => _tapped = _tapped == index ? null : index);

  void _touched(FlTouchEvent event, PieTouchResponse? response) {
    final index = response?.touchedSection?.touchedSectionIndex;
    final slice = index == null || index < 0 ? null : index;
    switch (event) {
      case FlPointerHoverEvent():
        if (_hovered != slice) setState(() => _hovered = slice);
      case FlPointerExitEvent():
        if (_hovered != null) setState(() => _hovered = null);
      case FlTapUpEvent():
        if (slice == null) {
          if (_tapped != null) setState(() => _tapped = null);
        } else {
          _tap(slice);
        }
      // a finger drawn across the pie: the slice under it
      case FlPanUpdateEvent() || FlLongPressMoveUpdate():
        if (slice != null && slice != _tapped) {
          setState(() => _tapped = slice);
        }
      default:
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final l10n = AppLocalizations.of(context);
    final strings = TesseraLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final percent = intl.NumberFormat.percentPattern(
      Localizations.localeOf(context).toString(),
    )..maximumFractionDigits = 0;
    final (:slices, :left) = pieSlices(data);
    final labels = _categoryLabels(context, data);
    String name(int k) => switch (slices[k].index) {
      final i? => labels[i],
      null => l10n.chartOthers,
    };
    final total = slices.fold(0.0, (sum, s) => sum + s.value);
    final colors = [
      for (var k = 0; k < slices.length; k++)
        if (slices[k].index == null)
          scheme.outline
        else
          seriesColors(context, slices.length)[k],
    ];
    final shown = switch (_shown) {
      final k? when k < slices.length => k,
      _ => null,
    };
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, constraints) {
              // fill the pane, with room for the shown slice to stand out
              final radius = (constraints.biggest.shortestSide / 2 - 8).clamp(
                20.0,
                400.0,
              );
              return Stack(
                children: [
                  Positioned.fill(
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 1,
                        centerSpaceRadius: 0,
                        startDegreeOffset: -90,
                        pieTouchData: PieTouchData(
                          touchCallback: _touched,
                          mouseCursorResolver: (_, response) =>
                              (response?.touchedSection?.touchedSectionIndex ??
                                      -1) >=
                                  0
                              ? SystemMouseCursors.click
                              : MouseCursor.defer,
                        ),
                        sections: [
                          for (var k = 0; k < slices.length; k++)
                            PieChartSectionData(
                              value: slices[k].value,
                              color: colors[k],
                              title: slices[k].value / total >= 0.04
                                  ? percent.format(slices[k].value / total)
                                  : '',
                              titleStyle: TextStyle(
                                fontSize: 11,
                                fontWeight: k == shown
                                    ? FontWeight.bold
                                    : FontWeight.normal,
                                color: scheme.brightness == Brightness.dark
                                    ? Colors.black
                                    : Colors.white,
                              ),
                              radius: k == shown ? radius + 6 : radius,
                            ),
                        ],
                      ),
                      duration: Duration.zero,
                    ),
                  ),
                  if (shown != null)
                    Positioned(
                      left: 0,
                      top: 0,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: math.min(
                            _tooltipWidth,
                            constraints.maxWidth / 2,
                          ),
                        ),
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: _tooltipColor(context),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 6,
                            ),
                            child: Text(
                              '${name(shown)}\n'
                              '${strings.formatNumber(slices[shown].value)}'
                              ' · ${percent.format(slices[shown].value / total)}',
                              style: _tooltipStyle(context),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
        _Legend(
          [
            // the percentage first: a long name is cut short
            for (var k = 0; k < slices.length; k++)
              '${percent.format(slices[k].value / total)} ${name(k)}',
          ],
          colors,
          room: legendRoom(widget.pane, round: true),
          selected: shown,
          onTap: _tap,
        ),
      ],
    );
  }
}

/// A scatter dot's radius: a group's grows with its fact count; a record's
/// is small, as there may be thousands of them.
double scatterDotRadius(ScatterPoint p) =>
    p.row != null ? 2.5 : 3 + math.log(p.factCount + 1);

/// A scatter dot's opacity: records overlap, and where they crowd should
/// show.
double scatterDotAlpha(ScatterData data) => data.xMeasure != null ? 0.55 : 0.85;

/// One dot per point, coloured by series; a dot grows with its fact count.
Widget _scatter(BuildContext context, ScatterData data, BoxConstraints pane) {
  final strings = TesseraLocalizations.of(context);
  final locale = Localizations.localeOf(context).toString();
  final colors = seriesColors(context, data.series.length);
  String seriesLabel(ScatterSeries s) =>
      pathLabel(strings, s.path ?? DimensionPath.root, s.label);
  final spots = <ScatterSpot>[];
  final labels = <(double, double), String>{};
  final alpha = scatterDotAlpha(data);
  var biggest = 0.0;
  for (var s = 0; s < data.series.length; s++) {
    for (final p in data.series[s].points) {
      final radius = scatterDotRadius(p);
      biggest = math.max(biggest, radius);
      spots.add(
        ScatterSpot(
          p.x,
          p.y,
          dotPainter: FlDotCirclePainter(
            color: colors[s].withValues(alpha: alpha),
            radius: radius,
          ),
        ),
      );
      final series = seriesLabel(data.series[s]);
      labels[(p.x, p.y)] = [
        if (p.label.isNotEmpty) pathLabel(strings, p.path!, p.label),
        if (series.isNotEmpty) series,
        '${data.xLabel}: ${strings.formatNumber(p.x)}',
        '${data.yLabel}: ${strings.formatNumber(p.y)}',
      ].join('\n');
    }
  }
  return Column(
    children: [
      Expanded(
        child: Padding(
          padding: _rightMargin,
          child: LayoutBuilder(
            builder: (context, constraints) {
              // the plot is a little smaller than this, hence the margin
              final room = biggest + 2;
              final xRange = AxisRange(
                withDotRoom(
                  [for (final s in spots) s.x],
                  extent: constraints.maxWidth,
                  radius: room,
                ),
                includeZero: false,
                ticks: ticksFor(
                  constraints.maxWidth,
                  per: 90 * chartTextScale(context),
                ),
              );
              final yRange = AxisRange(
                withDotRoom(
                  [for (final s in spots) s.y],
                  extent: constraints.maxHeight,
                  radius: room,
                ),
                includeZero: false,
                ticks: ticksFor(constraints.maxHeight),
              );
              final xNumbers = axisNumbers(xRange, locale);
              return ScatterChart(
                ScatterChartData(
                  minX: xRange.min,
                  maxX: xRange.max,
                  minY: yRange.min,
                  maxY: yRange.max,
                  scatterSpots: spots,
                  titlesData: _titles(
                    context,
                    left: yRange,
                    bottom: (v, meta) =>
                        _bottomTitle(context, xNumbers(v), meta),
                    bottomInterval: xRange.interval,
                    bottomEnds: false,
                  ),
                  gridData: _grid(
                    context,
                    yRange.interval,
                    verticalInterval: xRange.interval,
                  ),
                  borderData: FlBorderData(show: false),
                  scatterTouchData: ScatterTouchData(
                    touchTooltipData: ScatterTouchTooltipData(
                      getTooltipColor: (_) => _tooltipColor(context),
                      fitInsideHorizontally: true,
                      fitInsideVertically: true,
                      maxContentWidth: _tooltipWidth,
                      getTooltipItems: (spot) => ScatterTooltipItem(
                        labels[(spot.x, spot.y)] ?? '',
                        textStyle: _tooltipStyle(context),
                      ),
                    ),
                  ),
                ),
                duration: Duration.zero,
              );
            },
          ),
        ),
      ),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          '${data.xLabel} → · ${data.yLabel} ↑',
          style: Theme.of(context).textTheme.bodySmall,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
      ),
      if (data.series.length > 1 || data.series.first.label.isNotEmpty)
        _Legend(
          [for (final s in data.series) seriesLabel(s)],
          colors,
          room: legendRoom(pane),
        ),
    ],
  );
}
