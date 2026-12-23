import 'dart:math' as math;

import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';

/// Estructura de autenticación inspirada en el diseño de ondas animadas:
/// cabecera índigo con ondas bezier fluidas, marca en blanco, borde inferior
/// curvo convexo y formulario minimalista con campos subrayados.
class AuthWaveScaffold extends StatefulWidget {
  const AuthWaveScaffold({
    required this.title,
    required this.children,
    super.key,
    this.subtitle,
    this.showBackButton = true,
    this.compactHeader = false,
  });

  final String title;
  final String? subtitle;
  final List<Widget> children;
  final bool showBackButton;
  final bool compactHeader;

  @override
  State<AuthWaveScaffold> createState() => _AuthWaveScaffoldState();
}

class _AuthWaveScaffoldState extends State<AuthWaveScaffold>
    with SingleTickerProviderStateMixin {
  late final AnimationController _waveController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 9),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _waveController.stop();
    } else if (!_waveController.isAnimating) {
      _waveController.repeat();
    }
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final viv = context.vivColors;
    final l10n = AppLocalizations.of(context);
    final canPop = widget.showBackButton && Navigator.of(context).canPop();
    final surfaceColor = scheme.surface;

    // Campos minimalistas con línea inferior animada al enfocar.
    final underlineTheme = theme.copyWith(
      inputDecorationTheme: theme.inputDecorationTheme.copyWith(
        filled: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: VivSpacing.xs,
          vertical: VivSpacing.md,
        ),
        border: UnderlineInputBorder(
          borderSide: BorderSide(color: scheme.outlineVariant, width: 1.2),
        ),
        enabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: scheme.outlineVariant, width: 1.2),
        ),
        focusedBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: scheme.primary, width: 2.2),
        ),
        errorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: scheme.error, width: 1.6),
        ),
        focusedErrorBorder: UnderlineInputBorder(
          borderSide: BorderSide(color: scheme.error, width: 2.2),
        ),
        disabledBorder: UnderlineInputBorder(
          borderSide: BorderSide(
            color: scheme.outlineVariant.withValues(alpha: 0.5),
          ),
        ),
      ),
    );

    return Scaffold(
      backgroundColor: surfaceColor,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isTallScreen = constraints.maxHeight >= 760;
          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Column(
                mainAxisAlignment: isTallScreen
                    ? MainAxisAlignment.spaceBetween
                    : MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _WavyHeroHeader(
                    animation: _waveController,
                    brandName: l10n.appName,
                    title: widget.title,
                    subtitle: widget.subtitle,
                    showBack: canPop,
                    compact: widget.compactHeader,
                    spacious: isTallScreen && !widget.compactHeader,
                    surfaceColor: surfaceColor,
                    startColor: viv.heroSurfaceStart,
                    endColor: viv.heroSurfaceEnd,
                    accentColor: viv.decorativeSage,
                    onHero: viv.onHeroSurface,
                  ),
                  Align(
                    alignment: Alignment.topCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 460),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(
                          VivSpacing.xl,
                          VivSpacing.lg,
                          VivSpacing.xl,
                          VivSpacing.xxl,
                        ),
                        child: Theme(
                          data: underlineTheme,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: widget.children,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (isTallScreen) const SizedBox(height: VivSpacing.xxl),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _WavyHeroHeader extends StatelessWidget {
  const _WavyHeroHeader({
    required this.animation,
    required this.brandName,
    required this.title,
    required this.showBack,
    required this.compact,
    required this.spacious,
    required this.surfaceColor,
    required this.startColor,
    required this.endColor,
    required this.accentColor,
    required this.onHero,
    this.subtitle,
  });

  final Animation<double> animation;
  final String brandName;
  final String title;
  final String? subtitle;
  final bool showBack;
  final bool compact;
  final bool spacious;
  final Color surfaceColor;
  final Color startColor;
  final Color endColor;
  final Color accentColor;
  final Color onHero;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final topPad = MediaQuery.paddingOf(context).top;

    return Stack(
      children: [
        Positioned.fill(
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, _) => CustomPaint(
              painter: _LayeredWavePainter(
                phase: animation.value * 2 * math.pi,
                startColor: startColor,
                endColor: endColor,
                accentColor: accentColor,
                surfaceColor: surfaceColor,
              ),
            ),
          ),
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(
            VivSpacing.xl,
            topPad + (spacious ? VivSpacing.xl : VivSpacing.md),
            VivSpacing.xl,
            compact ? 54 : (spacious ? 96 : 68),
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (showBack) ...[
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: onHero.withValues(alpha: 0.16),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: onHero.withValues(alpha: 0.24),
                            ),
                          ),
                          child: BackButton(color: onHero),
                        ),
                        const SizedBox(width: VivSpacing.md),
                      ],
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: onHero.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: onHero.withValues(alpha: 0.35),
                          ),
                        ),
                        child: Icon(
                          LucideIcons.house,
                          color: onHero,
                          size: VivSize.iconSm,
                        ),
                      ),
                      const SizedBox(width: VivSpacing.sm),
                      Flexible(
                        child: Text(
                          brandName,
                          style: text.titleMedium?.copyWith(
                            color: onHero,
                            fontWeight: FontWeight.w800,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: compact ? VivSpacing.xl : VivSpacing.xxl),
                  VivFadeSlideIn(
                    index: 0,
                    child: Semantics(
                      header: true,
                      child: Text(
                        title,
                        style: text.headlineLarge?.copyWith(color: onHero),
                      ),
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: VivSpacing.xs),
                    VivFadeSlideIn(
                      index: 1,
                      child: Text(
                        subtitle!,
                        style: text.bodyMedium?.copyWith(
                          color: onHero.withValues(alpha: 0.86),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _LayeredWavePainter extends CustomPainter {
  const _LayeredWavePainter({
    required this.phase,
    required this.startColor,
    required this.endColor,
    required this.accentColor,
    required this.surfaceColor,
  });

  final double phase;
  final Color startColor;
  final Color endColor;
  final Color accentColor;
  final Color surfaceColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [startColor, endColor],
      ).createShader(rect);
    canvas.drawRect(rect, bgPaint);

    // Onda luminosa superior (cian-índigo suave).
    _drawWave(
      canvas,
      size,
      baseY: size.height * 0.28,
      amplitude: 16,
      frequency: 1.3,
      phaseOffset: phase,
      color: accentColor.withValues(alpha: 0.22),
    );

    // Onda media translúcida.
    _drawWave(
      canvas,
      size,
      baseY: size.height * 0.54,
      amplitude: 20,
      frequency: 1.6,
      phaseOffset: -phase * 0.85 + 1.2,
      color: Colors.white.withValues(alpha: 0.12),
    );

    // Onda profunda inferior para contraste del titular.
    _drawWave(
      canvas,
      size,
      baseY: size.height * 0.72,
      amplitude: 14,
      frequency: 1.15,
      phaseOffset: phase * 0.65 + 2.4,
      color: startColor.withValues(alpha: 0.42),
    );

    // Curva convexa blanca/superficie en el borde inferior.
    final curveHeight = math.min(34.0, size.height * 0.16);
    final bottomCurve = Path()
      ..moveTo(0, size.height - curveHeight * 0.15)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height - curveHeight * 1.45,
        size.width,
        size.height - curveHeight * 0.15,
      )
      ..lineTo(size.width, size.height + 2)
      ..lineTo(0, size.height + 2)
      ..close();
    canvas.drawPath(bottomCurve, Paint()..color = surfaceColor);
  }

  void _drawWave(
    Canvas canvas,
    Size size, {
    required double baseY,
    required double amplitude,
    required double frequency,
    required double phaseOffset,
    required Color color,
  }) {
    final path = Path()..moveTo(0, size.height);
    const steps = 28;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = size.width * t;
      final y =
          baseY + math.sin(t * math.pi * 2 * frequency + phaseOffset) * amplitude;
      if (i == 0) {
        path.lineTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path
      ..lineTo(size.width, size.height)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_LayeredWavePainter oldDelegate) =>
      oldDelegate.phase != phase ||
      oldDelegate.startColor != startColor ||
      oldDelegate.endColor != endColor ||
      oldDelegate.surfaceColor != surfaceColor;
}

/// Emblema animado de sobre con sello de Vivensia (transición tipo origami).
class AuthEnvelopeSeal extends StatelessWidget {
  const AuthEnvelopeSeal({super.key});

  @override
  Widget build(BuildContext context) {
    final viv = context.vivColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget buildEnvelope(double t) => Transform.scale(
      scale: 0.72 + 0.28 * t,
      child: Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: SizedBox(
          width: 96,
          height: 70,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(96, 70),
                painter: _EnvelopePainter(
                  startColor: viv.heroSurfaceStart,
                  endColor: viv.heroSurfaceEnd,
                  accentColor: viv.decorativeSage,
                ),
              ),
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: viv.onHeroSurface,
                  shape: BoxShape.circle,
                  boxShadow: VivElevation.low,
                ),
                child: Icon(
                  LucideIcons.house,
                  size: 16,
                  color: viv.heroSurfaceEnd,
                ),
              ),
            ],
          ),
        ),
      ),
    );

    if (disableAnimations) return buildEnvelope(1);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: VivMotion.slow,
      curve: VivMotion.emphasized,
      builder: (context, value, _) => buildEnvelope(value),
    );
  }
}

class _EnvelopePainter extends CustomPainter {
  const _EnvelopePainter({
    required this.startColor,
    required this.endColor,
    required this.accentColor,
  });

  final Color startColor;
  final Color endColor;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, const Radius.circular(16));
    final bodyPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [startColor, endColor],
      ).createShader(rect);
    canvas.drawRRect(rrect, bodyPaint);

    // Solapa superior tipo origami.
    final flap = Path()
      ..moveTo(4, 4)
      ..lineTo(size.width / 2, size.height * 0.56)
      ..lineTo(size.width - 4, 4)
      ..close();
    canvas.drawPath(
      flap,
      Paint()..color = accentColor.withValues(alpha: 0.3),
    );
    canvas.drawPath(
      flap,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );
  }

  @override
  bool shouldRepaint(_EnvelopePainter oldDelegate) =>
      oldDelegate.startColor != startColor || oldDelegate.endColor != endColor;
}

/// Insignia festoneada de 6 pétalos que gira y se fusiona hacia el centro
/// revelando un check blanco (inspirada en el reel de verificación).
class AuthFlowerVerifiedBadge extends StatelessWidget {
  const AuthFlowerVerifiedBadge({super.key, this.size = 92});

  final double size;

  @override
  Widget build(BuildContext context) {
    final viv = context.vivColors;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);

    Widget buildBadge(double t) {
      final collapse = Curves.easeOutBack.transform(t.clamp(0.0, 1.0));
      final rotation = (1.0 - t) * math.pi * 0.85;
      final checkScale = ((t - 0.45) / 0.55).clamp(0.0, 1.0);
      return SizedBox.square(
        dimension: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Transform.rotate(
              angle: rotation,
              child: CustomPaint(
                size: Size.square(size),
                painter: _ScallopedBadgePainter(
                  collapse: collapse,
                  startColor: viv.heroSurfaceEnd,
                  endColor: viv.decorativeSage,
                ),
              ),
            ),
            Transform.scale(
              scale: checkScale,
              child: Icon(
                LucideIcons.check,
                color: viv.onHeroSurface,
                size: size * 0.42,
              ),
            ),
          ],
        ),
      );
    }

    if (disableAnimations) return buildBadge(1);

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      curve: VivMotion.standard,
      builder: (context, value, _) => buildBadge(value),
    );
  }
}

class _ScallopedBadgePainter extends CustomPainter {
  const _ScallopedBadgePainter({
    required this.collapse,
    required this.startColor,
    required this.endColor,
  });

  final double collapse;
  final Color startColor;
  final Color endColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final petalRadius = size.width * 0.24;
    final orbit = size.width * (0.34 - 0.14 * collapse);
    const petals = 6;

    for (var i = 0; i < petals; i++) {
      final angle = (i * 2 * math.pi) / petals;
      final petalCenter = Offset(
        center.dx + math.cos(angle) * orbit,
        center.dy + math.sin(angle) * orbit,
      );
      final color = Color.lerp(startColor, endColor, i / (petals - 1))!;
      canvas.drawCircle(petalCenter, petalRadius, Paint()..color = color);
    }
    canvas.drawCircle(
      center,
      size.width * 0.28 * collapse.clamp(0.0, 1.0),
      Paint()..color = startColor,
    );
  }

  @override
  bool shouldRepaint(_ScallopedBadgePainter oldDelegate) =>
      oldDelegate.collapse != collapse ||
      oldDelegate.startColor != startColor ||
      oldDelegate.endColor != endColor;
}

/// Separador limpio "o continúa con" y botón táctil para iniciar con Google.
class AuthGoogleSection extends StatelessWidget {
  const AuthGoogleSection({
    required this.onPressed,
    super.key,
    this.isLoading = false,
    this.enabled = true,
  });

  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final viv = context.vivColors;
    final isDark = scheme.brightness == Brightness.dark;
    final callback = (enabled && !isLoading) ? onPressed : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Divider(color: scheme.outlineVariant)),
            Flexible(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: VivSpacing.md),
                child: Text(
                  l10n.orContinueWith,
                  style: text.bodySmall?.copyWith(color: viv.textSecondary),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
            Expanded(child: Divider(color: scheme.outlineVariant)),
          ],
        ),
        const SizedBox(height: VivSpacing.lg),
        Semantics(
          button: true,
          enabled: callback != null,
          child: VivPressableScale(
            enabled: callback != null,
            pressedScale: 0.97,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: isDark ? scheme.surfaceContainerHigh : scheme.surface,
                borderRadius: VivRadius.pillAll,
                border: Border.all(color: scheme.outlineVariant, width: 1.2),
                boxShadow: isDark ? VivElevation.darkLow : VivElevation.low,
              ),
              child: Material(
                type: MaterialType.transparency,
                borderRadius: VivRadius.pillAll,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: callback,
                  borderRadius: VivRadius.pillAll,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: VivSize.buttonHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: VivSpacing.xl,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (isLoading)
                            SizedBox.square(
                              dimension: VivSize.iconMd,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: scheme.primary,
                              ),
                            )
                          else
                            _GoogleMark(
                              blue: scheme.primary,
                              red: scheme.error,
                              yellow: viv.gold,
                              green: viv.success,
                            ),
                          const SizedBox(width: VivSpacing.md),
                          Flexible(
                            child: Text(
                              l10n.continueWithGoogle,
                              style: text.labelLarge?.copyWith(
                                color: viv.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark({
    required this.blue,
    required this.red,
    required this.yellow,
    required this.green,
  });

  final Color blue;
  final Color red;
  final Color yellow;
  final Color green;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 20,
      child: CustomPaint(
        painter: _GoogleGPainter(
          blue: blue,
          red: red,
          yellow: yellow,
          green: green,
        ),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter({
    required this.blue,
    required this.red,
    required this.yellow,
    required this.green,
  });

  final Color blue;
  final Color red;
  final Color yellow;
  final Color green;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.19;
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );

    Paint arcPaint(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.butt;

    canvas.drawArc(rect, -0.78, -1.55, false, arcPaint(red));
    canvas.drawArc(rect, -2.33, -1.55, false, arcPaint(yellow));
    canvas.drawArc(rect, 2.38, -1.55, false, arcPaint(green));
    canvas.drawArc(rect, 0.83, -0.83, false, arcPaint(blue));

    final barY = size.height / 2;
    canvas.drawLine(
      Offset(size.width * 0.52, barY),
      Offset(size.width - stroke * 0.35, barY),
      Paint()
        ..color = blue
        ..strokeWidth = stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_GoogleGPainter oldDelegate) =>
      oldDelegate.blue != blue ||
      oldDelegate.red != red ||
      oldDelegate.yellow != yellow ||
      oldDelegate.green != green;
}
