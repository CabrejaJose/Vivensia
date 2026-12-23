import 'package:material_ui/material_ui.dart';

import '../tokens/motion_tokens.dart';

/// Envoltura táctil que aplica una micro-escala orgánica al presionar
/// sin interferir con el gesto de desplazamiento ni con `InkWell`.
class VivPressableScale extends StatefulWidget {
  const VivPressableScale({
    required this.child,
    super.key,
    this.enabled = true,
    this.pressedScale = 0.975,
  });

  final Widget child;
  final bool enabled;
  final double pressedScale;

  @override
  State<VivPressableScale> createState() => _VivPressableScaleState();
}

class _VivPressableScaleState extends State<VivPressableScale> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (!widget.enabled || _pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled || MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (_) => _setPressed(true),
      onPointerUp: (_) => _setPressed(false),
      onPointerCancel: (_) => _setPressed(false),
      child: AnimatedScale(
        scale: _pressed ? widget.pressedScale : 1.0,
        duration: VivMotion.press,
        curve: VivMotion.standard,
        child: widget.child,
      ),
    );
  }
}

/// Animación de entrada escalonada (fade + desplazamiento vertical suave).
///
/// Usa un único [AnimationController] con [Interval] para evitar temporizadores
/// pendientes al desmontar el widget y respeta `disableAnimations`.
class VivFadeSlideIn extends StatefulWidget {
  const VivFadeSlideIn({
    required this.child,
    super.key,
    this.index = 0,
    this.duration = VivMotion.normal,
    this.offsetY = 14,
  });

  final Widget child;
  final int index;
  final Duration duration;
  final double offsetY;

  @override
  State<VivFadeSlideIn> createState() => _VivFadeSlideInState();
}

class _VivFadeSlideInState extends State<VivFadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<double> _translate;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final clampedIndex = widget.index.clamp(0, 6);
    final delayMs = clampedIndex * VivMotion.staggerStep.inMilliseconds;
    final totalMs = delayMs + widget.duration.inMilliseconds;
    final start = totalMs == 0 ? 0.0 : delayMs / totalMs;

    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: totalMs),
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: VivMotion.standard),
    );
    _opacity = curved;
    _translate = Tween<double>(begin: widget.offsetY, end: 0).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return widget.child;
    }
    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: _opacity.value,
        child: Transform.translate(
          offset: Offset(0, _translate.value),
          child: child,
        ),
      ),
    );
  }
}

/// Contador numérico animado con cifras tabulares para métricas del hogar.
class VivAnimatedCount extends StatelessWidget {
  const VivAnimatedCount({
    required this.value,
    required this.style,
    super.key,
    this.duration = VivMotion.slow,
  });

  final int value;
  final TextStyle? style;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) {
      return Text('$value', style: style);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.toDouble()),
      duration: duration,
      curve: VivMotion.standard,
      builder: (context, animatedValue, _) =>
          Text('${animatedValue.round()}', style: style),
    );
  }
}
