import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/vivensia_colors.dart';
import '../tokens/tokens.dart';

/// Barra de progreso animada con relleno degradado índigo-cian y etiqueta opcional.
class VivProgressBar extends StatelessWidget {
  const VivProgressBar({
    required this.value,
    super.key,
    this.label,
    this.valueLabel,
  });

  /// Entre 0 y 1. `null` para progreso indeterminado.
  final double? value;
  final String? label;
  final String? valueLabel;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final clamped = value?.clamp(0.0, 1.0);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget bar;
    if (clamped == null) {
      bar = const LinearProgressIndicator();
    } else {
      bar = _AnimatedTrackBar(
        value: clamped,
        animate: !disableAnimations,
        trackColor: scheme.primary.withValues(alpha: 0.14),
        fillStart: scheme.primary,
        fillEnd: viv.decorativeSage,
      );
    }

    return Semantics(
      label: label,
      value: valueLabel,
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (label != null || valueLabel != null) ...[
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: VivSpacing.sm,
                runSpacing: VivSpacing.xs,
                children: [
                  if (label != null)
                    Text(
                      label!,
                      style: text.labelMedium?.copyWith(
                        color: viv.textSecondary,
                      ),
                    ),
                  if (valueLabel != null)
                    Text(valueLabel!, style: text.labelLarge),
                ],
              ),
              const SizedBox(height: VivSpacing.sm),
            ],
            bar,
          ],
        ),
      ),
    );
  }
}

class _AnimatedTrackBar extends StatelessWidget {
  const _AnimatedTrackBar({
    required this.value,
    required this.animate,
    required this.trackColor,
    required this.fillStart,
    required this.fillEnd,
  });

  final double value;
  final bool animate;
  final Color trackColor;
  final Color fillStart;
  final Color fillEnd;

  @override
  Widget build(BuildContext context) {
    Widget buildTrack(double progress) => ClipRRect(
      borderRadius: VivRadius.pillAll,
      child: Container(
        height: 8,
        color: trackColor,
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: progress.clamp(0.0, 1.0),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: VivRadius.pillAll,
              gradient: LinearGradient(colors: [fillStart, fillEnd]),
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    );

    if (!animate) return buildTrack(value);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value),
      duration: VivMotion.slow,
      curve: VivMotion.standard,
      builder: (context, animated, _) => buildTrack(animated),
    );
  }
}

/// Anillo circular animado de progreso para tarjetas Hero y métricas clave.
class VivCircularProgressRing extends StatelessWidget {
  const VivCircularProgressRing({
    required this.value,
    required this.foregroundColor,
    super.key,
    this.size = 84,
    this.strokeWidth = 7,
    this.trackColor,
  });

  /// Valor entre 0 y 1.
  final double value;
  final Color foregroundColor;
  final double size;
  final double strokeWidth;
  final Color? trackColor;

  @override
  Widget build(BuildContext context) {
    final clamped = value.clamp(0.0, 1.0);
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    final track = trackColor ?? foregroundColor.withValues(alpha: 0.22);
    final text = Theme.of(context).textTheme;

    Widget buildRing(double progress) => SizedBox.square(
      dimension: size,
      child: CustomPaint(
        painter: _RingPainter(
          progress: progress,
          strokeWidth: strokeWidth,
          trackColor: track,
          arcColor: foregroundColor,
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(VivSpacing.sm),
              child: Text(
                '${(progress * 100).round()}%',
                style: text.titleLarge?.copyWith(
                  color: foregroundColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
      ),
    );

    if (disableAnimations) return buildRing(clamped);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: clamped),
      duration: VivMotion.slow,
      curve: VivMotion.standard,
      builder: (context, animated, _) => buildRing(animated),
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.arcColor,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final arcPaint = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(_RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.arcColor != arcColor;
}

/// Indicador circular de carga con etiqueta accesible.
class VivLoader extends StatelessWidget {
  const VivLoader({required this.semanticsLabel, super.key, this.size = 32});

  final String semanticsLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: size,
      child: CircularProgressIndicator(
        strokeWidth: 3,
        semanticsLabel: semanticsLabel,
      ),
    );
  }
}
