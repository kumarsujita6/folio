import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/theme/folio_tactile_theme.dart';
import '../../core/theme/folio_theme.dart';
import '../../core/theme/folio_tokens.dart';

enum PlotKind { coverage, runway, trend, categories, utilization }

class SpendLegend extends StatelessWidget {
  const SpendLegend({super.key});

  static const spending = Color(0xFFFFB899);

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: FolioSpacing.md,
    runSpacing: FolioSpacing.sm,
    children: [
      for (final (color, label) in [
        (spending, 'Spending'),
        (context.folioAccent, 'Billed totals'),
      ])
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.circle, size: 12, color: color),
            const SizedBox(width: FolioSpacing.xs),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
    ],
  );
}

/// All plots have a keyboard/screen-reader equivalent to pointer selection.
class Plot extends StatelessWidget {
  const Plot({
    super.key,
    required this.kind,
    required this.values,
    required this.labels,
    required this.selected,
    required this.onSelect,
    this.secondary = const [],
    this.caption = const [],
  });
  final PlotKind kind;
  final List<int> values, secondary;
  final List<String> labels, caption;
  final int selected;
  final ValueChanged<int> onSelect;
  @override
  Widget build(BuildContext context) {
    final ring = kind == PlotKind.categories;
    final strip = kind == PlotKind.coverage || kind == PlotKind.utilization;
    final height = ring
        ? 208.0
        : strip
        ? 28.0
        : 146.0;
    final colors = [
      kind == PlotKind.trend ? SpendLegend.spending : context.folioAccent,
      ring ? const Color(0xFF728CA8) : context.folioAccent,
      ring ? const Color(0xFF8979B1) : context.folioWarning,
      const Color(0xFF86ACBF),
      const Color(0xFFBA9881),
      context.folioTextSecondary,
    ];
    final index = selected.clamp(0, values.length - 1);
    void choose(int i) {
      if (index == i) return;
      HapticFeedback.selectionClick();
      onSelect(i);
    }

    return Semantics(
      label: kind.name,
      value: labels[index],
      increasedValue: index + 1 < labels.length ? labels[index + 1] : null,
      decreasedValue: index > 0 ? labels[index - 1] : null,
      onIncrease: index + 1 < values.length ? () => choose(index + 1) : null,
      onDecrease: index > 0 ? () => choose(index - 1) : null,
      child: Column(
        children: [
          if (!ring)
            Align(
              alignment: Alignment.centerLeft,
              child: _Readout(labels[index]),
            ),
          LayoutBuilder(
            builder: (ctx, box) {
              void touch(Offset at) {
                if (ring) {
                  final fraction =
                      ((at - Offset(box.maxWidth / 2, height / 2)).direction +
                          math.pi / 2) %
                      (math.pi * 2) /
                      (math.pi * 2);
                  var target = values.reduce((a, b) => a + b) * fraction;
                  for (var i = 0; i < values.length; i++) {
                    target -= values[i];
                    if (target <= 0) {
                      choose(i);
                      return;
                    }
                  }
                } else {
                  final x = (at.dx / box.maxWidth).clamp(0.0, 1.0);
                  choose(
                    kind == PlotKind.runway
                        ? (x * (values.length - 1)).round()
                        : (x * values.length).floor().clamp(
                            0,
                            values.length - 1,
                          ),
                  );
                }
              }

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTapDown: (e) => touch(e.localPosition),
                onHorizontalDragUpdate: (e) => touch(e.localPosition),
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: 1),
                  duration: MediaQuery.disableAnimationsOf(ctx)
                      ? Duration.zero
                      : const Duration(milliseconds: 540),
                  curve: Curves.easeOutCubic,
                  builder: (_, t, child) => CustomPaint(
                    painter: _PlotPainter(
                      kind,
                      values,
                      secondary,
                      index,
                      t,
                      colors,
                      context.folioBorder,
                    ),
                    child: SizedBox(
                      width: box.maxWidth,
                      height: height,
                      child: child,
                    ),
                  ),
                  child: ring
                      ? Center(
                          child: SizedBox(
                            width: 132,
                            child: _Readout(labels[index]),
                          ),
                        )
                      : null,
                ),
              );
            },
          ),
          if (caption.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                for (final text in caption)
                  Text(
                    text,
                    style: Theme.of(context).textTheme.labelSmall!.tabular,
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout(this.label);
  final String label;
  @override
  Widget build(BuildContext context) {
    final p = FolioTactilePalette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: p.tile,
        border: Border.all(color: p.surfaceBorder),
        borderRadius: BorderRadius.circular(FolioRadius.sm),
      ),
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelMedium!.tabular
            .copyWith(color: p.textPrimary),
      ),
    );
  }
}

class _PlotPainter extends CustomPainter {
  _PlotPainter(
    this.kind,
    this.a,
    this.b,
    this.index,
    this.t,
    this.palette,
    this.grid,
  );
  final PlotKind kind;
  final List<int> a, b;
  final int index;
  final double t;
  final List<Color> palette;
  final Color grid;
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height, paint = Paint();
    final all = [...a, ...b, 0],
        hi = all.reduce(math.max),
        lo = all.reduce(math.min);
    double y(int v) => h - 12 - (v * t - lo) / math.max(1, hi - lo) * (h - 24);
    final step = w / a.length;
    switch (kind) {
      case PlotKind.coverage:
      case PlotKind.utilization:
        final fraction = hi == 0
            ? 0.0
            : kind == PlotKind.coverage
            ? a.last / hi
            : a.first / hi;
        for (int i = 0; i < 40; i++) {
          final rect = Rect.fromLTWH(i * w / 40, 6, w / 40 - 2, 16);
          final color = kind == PlotKind.coverage
              ? (a.first < a.last ? palette[2] : palette[1])
              : palette[0];
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(2)),
            paint
              ..color = kind == PlotKind.coverage && hi > 0
                  ? (i >= 40 * t
                        ? grid
                        : a.first < a.last
                        ? (i < 40 * t * a.first / hi ? palette[0] : color)
                        : (i < 40 * fraction * t ? palette[0] : color))
                  : i < 40 * fraction * t
                  ? color
                  : grid,
          );
        }
      case PlotKind.categories:
        final total = a.reduce((x, y) => x + y);
        var angle = -math.pi / 2;
        final rect = Rect.fromCircle(
          center: size.center(Offset.zero),
          radius: math.min(h, w) / 2 - 18,
        );
        for (var i = 0; i < a.length; i++) {
          final sweep = a[i] / total * math.pi * 2 * t;
          canvas.drawArc(
            rect,
            angle,
            math.max(0.0, sweep - math.min(.024, sweep * .1)),
            false,
            paint
              ..style = PaintingStyle.stroke
              ..strokeWidth = i == index ? 24 : 14
              ..color = palette[i % palette.length].withValues(
                alpha: i == index ? 1 : .66,
              ),
          );
          angle += sweep;
        }
      case PlotKind.trend:
        for (int i = 0; i < a.length; i++) {
          for (int j = 0; j < 2; j++) {
            final v = j == 0 ? a[i] : b[i];
            final x = i * step + step * (j == 0 ? 0.2 : 0.53);
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTRB(x, y(v), x + step * .27, y(0)),
                const Radius.circular(4),
              ),
              paint..color = palette[j].withValues(alpha: i == index ? 1 : .55),
            );
          }
        }
      case PlotKind.runway:
        final dx = w / (a.length - 1), zero = y(0);
        for (double x = 0; x < w; x += 8) {
          canvas.drawLine(
            Offset(x, zero),
            Offset(x + 4, zero),
            paint..color = palette.last,
          );
        }
        final path = Path()..moveTo(0, y(a.first));
        for (int i = 1; i < a.length; i++) {
          path
            ..lineTo(dx * i, y(a[i - 1]))
            ..lineTo(dx * i, y(a[i]));
        }
        final color = a.last < 0 ? palette[2] : palette[1];
        canvas.drawPath(
          Path.from(path)
            ..lineTo(w, zero)
            ..lineTo(0, zero)
            ..close(),
          paint..color = color.withValues(alpha: .12),
        );
        canvas.drawPath(
          path,
          paint
            ..color = color
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.5
            ..strokeJoin = StrokeJoin.round,
        );
        canvas.drawLine(
          Offset(index * dx, 0),
          Offset(index * dx, h),
          paint
            ..strokeWidth = 1
            ..color = palette.last,
        );
        canvas.drawCircle(
          Offset(index * dx, y(a[index])),
          5,
          paint
            ..color = color
            ..style = PaintingStyle.fill,
        );
    }
  }

  @override
  bool shouldRepaint(_PlotPainter old) =>
      old.index != index ||
      old.t != t ||
      old.a != a ||
      old.b != b ||
      old.grid != grid;
}
