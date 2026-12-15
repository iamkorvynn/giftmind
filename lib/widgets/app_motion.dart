import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Shared motion durations, curves, and reduced-motion guards for GiftMind.
class AppMotion {
  AppMotion._();

  static const Duration micro = Duration(milliseconds: 180);
  static const Duration transition = Duration(milliseconds: 340);
  static const Duration staggerStep = Duration(milliseconds: 55);
  static const Duration chart = Duration(milliseconds: 520);

  static const Curve easeOut = Curves.easeOutCubic;
  static const Curve springOut = Curves.easeOutBack;

  /// Returns false when platform reduced-motion is requested.
  static bool enabled(BuildContext context) {
    return !(MediaQuery.maybeDisableAnimationsOf(context) ?? false);
  }

  static Duration staggerDelay(int index) {
    final clamped = index.clamp(0, 8);
    return Duration(milliseconds: staggerStep.inMilliseconds * clamped);
  }
}

/// Smooth fade-through + subtle upward slide route transition.
class AppPageRoute<T> extends PageRouteBuilder<T> {
  AppPageRoute({required WidgetBuilder builder, super.settings})
      : super(
          transitionDuration: AppMotion.transition,
          reverseTransitionDuration: const Duration(milliseconds: 260),
          pageBuilder: (context, animation, secondaryAnimation) =>
              builder(context),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (!AppMotion.enabled(context)) {
              return child;
            }
            final curved = CurvedAnimation(
              parent: animation,
              curve: AppMotion.easeOut,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: Tween<double>(begin: 0.0, end: 1.0).animate(curved),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.035),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}

/// Staggered card/row entrance (fade + slight rise + subtle scale).
/// Uses a [Ticker]-driven [AnimationController] with [Interval] so no
/// `dart:async.Timer` is left pending if a test disposes the tree early.
class StaggeredEntrance extends StatefulWidget {
  const StaggeredEntrance({
    super.key,
    required this.child,
    this.index = 0,
  });

  final Widget child;
  final int index;

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _opacity;
  late Animation<Offset> _slide;
  late Animation<double> _scale;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final delay = AppMotion.staggerDelay(widget.index);
    final total = delay + AppMotion.transition;
    _controller = AnimationController(vsync: this, duration: total);
    final start = total.inMicroseconds == 0
        ? 0.0
        : (delay.inMicroseconds / total.inMicroseconds).clamp(0.0, 0.85);
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1.0, curve: AppMotion.easeOut),
    );
    _opacity = Tween<double>(begin: 0.15, end: 1.0).animate(curved);
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.06),
      end: Offset.zero,
    ).animate(curved);
    _scale = Tween<double>(begin: 0.98, end: 1.0).animate(curved);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final enabled = AppMotion.enabled(context);
    if (!enabled) {
      _controller.value = 1.0;
    } else if (!_initialized) {
      _controller.forward();
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!AppMotion.enabled(context)) {
      return widget.child;
    }
    return FadeTransition(
      opacity: _opacity,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(
          scale: _scale,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Subtle spring press scale feedback for interactive pills and cards.
class ScaleTap extends StatefulWidget {
  const ScaleTap({
    super.key,
    required this.child,
    this.onTap,
    this.scaleDown = 0.97,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scaleDown;

  @override
  State<ScaleTap> createState() => _ScaleTapState();
}

class _ScaleTapState extends State<ScaleTap> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final animate = AppMotion.enabled(context);
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTapDown: widget.onTap != null
          ? (_) => setState(() => _pressed = true)
          : null,
      onTapUp: widget.onTap != null
          ? (_) => setState(() => _pressed = false)
          : null,
      onTapCancel: widget.onTap != null
          ? () => setState(() => _pressed = false)
          : null,
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed && animate ? widget.scaleDown : 1.0,
        duration: AppMotion.micro,
        curve: AppMotion.springOut,
        child: widget.child,
      ),
    );
  }
}

/// Animated numeric counter that smoothly counts to [target].
class AnimatedNumberText extends StatelessWidget {
  const AnimatedNumberText({
    super.key,
    required this.target,
    required this.builder,
  });

  final double target;
  final Widget Function(BuildContext context, double value) builder;

  @override
  Widget build(BuildContext context) {
    if (!AppMotion.enabled(context)) {
      return builder(context, target);
    }
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: target),
      duration: AppMotion.chart,
      curve: AppMotion.easeOut,
      builder: (context, value, _) => builder(context, value),
    );
  }
}

/// Subtle celebratory confetti dots used sparingly on birthday hero cards.
class CelebratoryConfettiDots extends StatelessWidget {
  const CelebratoryConfettiDots({
    super.key,
    required this.colors,
  });

  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    final dotSpecs = [
      (top: 12.0, right: 44.0, size: 7.0, color: colors[0]),
      (top: 28.0, right: 18.0, size: 5.5, color: colors[1 % colors.length]),
      (top: 16.0, right: 112.0, size: 5.0, color: colors[2 % colors.length]),
      (top: 52.0, right: 64.0, size: 6.5, color: colors[0]),
    ];

    return IgnorePointer(
      child: Stack(
        children: [
          for (var i = 0; i < dotSpecs.length; i++)
            Positioned(
              top: dotSpecs[i].top,
              right: dotSpecs[i].right,
              child: Container(
                width: dotSpecs[i].size,
                height: dotSpecs[i].size,
                decoration: BoxDecoration(
                  color: dotSpecs[i].color.withValues(alpha: 0.72),
                  shape: BoxShape.circle,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// Slice definition for [AnimatedDonutChart].
class DonutSlice {
  const DonutSlice({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;
}

/// Animated Material 3 donut chart that sweeps slices cleanly on load/update.
class AnimatedDonutChart extends StatelessWidget {
  const AnimatedDonutChart({
    super.key,
    required this.slices,
    required this.trackColor,
    required this.centerValue,
    required this.centerLabel,
    this.size = 128,
  });

  final List<DonutSlice> slices;
  final Color trackColor;
  final String centerValue;
  final String centerLabel;
  final double size;

  @override
  Widget build(BuildContext context) {
    final animate = AppMotion.enabled(context);
    return SizedBox(
      width: size,
      height: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: animate ? 0 : 1, end: 1),
        duration: animate ? AppMotion.chart : Duration.zero,
        curve: AppMotion.easeOut,
        builder: (context, progress, child) {
          return CustomPaint(
            painter: _DonutChartPainter(
              slices: slices,
              trackColor: trackColor,
              progress: progress,
            ),
            child: child,
          );
        },
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                centerValue,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      height: 1.0,
                    ),
              ),
              const SizedBox(height: 2),
              Text(
                centerLabel,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DonutChartPainter extends CustomPainter {
  _DonutChartPainter({
    required this.slices,
    required this.trackColor,
    required this.progress,
  });

  final List<DonutSlice> slices;
  final Color trackColor;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 14.0;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawCircle(center, radius, trackPaint);

    final total = slices.fold<int>(0, (sum, s) => sum + s.count);
    if (total <= 0 || progress <= 0) return;

    const gapRadians = 0.08;
    final nonZeroCount = slices.where((s) => s.count > 0).length;
    final availableRadians =
        (math.pi * 2) - (nonZeroCount > 1 ? gapRadians * nonZeroCount : 0);

    var startAngle = -math.pi / 2;
    for (final slice in slices) {
      if (slice.count <= 0) continue;
      final fullSweep = availableRadians * (slice.count / total);
      final sweep = fullSweep * progress;
      final paint = Paint()
        ..color = slice.color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round;
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += fullSweep + (nonZeroCount > 1 ? gapRadians : 0);
    }
  }

  @override
  bool shouldRepaint(covariant _DonutChartPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.slices != slices ||
        oldDelegate.trackColor != trackColor;
  }
}

/// Finite skeleton shimmer placeholder used while initial state is loading.
class SkeletonCardPlaceholder extends StatefulWidget {
  const SkeletonCardPlaceholder({super.key, this.height = 88});

  final double height;

  @override
  State<SkeletonCardPlaceholder> createState() =>
      _SkeletonCardPlaceholderState();
}

class _SkeletonCardPlaceholderState extends State<SkeletonCardPlaceholder>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!AppMotion.enabled(context)) {
      _controller.value = 1.0;
    } else if (!_initialized) {
      _controller.forward();
    }
    _initialized = true;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final baseColor = isDark
        ? const Color(0xFF2E2121)
        : const Color(0xFFF3E8E2);
    final highlightColor = isDark
        ? const Color(0xFF3E2D2D)
        : const Color(0xFFFFFBF8);

    if (!AppMotion.enabled(context)) {
      return Container(
        height: widget.height,
        decoration: BoxDecoration(
          color: baseColor,
          borderRadius: BorderRadius.circular(20),
        ),
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        final t = _controller.value;
        return Container(
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              begin: Alignment(-1.5 + (3.0 * t), -0.2),
              end: Alignment(-0.5 + (3.0 * t), 0.2),
              colors: [baseColor, highlightColor, baseColor],
            ),
          ),
        );
      },
    );
  }
}
