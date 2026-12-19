import 'package:material_ui/material_ui.dart';
import 'package:task_management/presentation/themes/colors/colors.dart';
import 'package:task_management/presentation/themes/tokens/tokens.dart';

/// Base shimmer block with a left-to-right sweep that respects reduced motion.
class DaylineShimmerBox extends StatefulWidget {
  const DaylineShimmerBox({
    super.key,
    required this.width,
    required this.height,
    required this.borderRadius,
    this.animate = true,
  });

  final double width;
  final double height;
  final BorderRadius borderRadius;
  final bool animate;

  @override
  State<DaylineShimmerBox> createState() => _DaylineShimmerBoxState();
}

class _DaylineShimmerBoxState extends State<DaylineShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1300),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncAnimation();
  }

  @override
  void didUpdateWidget(covariant DaylineShimmerBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.animate != widget.animate) {
      _syncAnimation();
    }
  }

  void _syncAnimation() {
    final reducedMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (widget.animate && !reducedMotion) {
      if (!_controller.isAnimating) _controller.repeat();
    } else if (_controller.isAnimating) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final block = Container(
      width: widget.width,
      height: widget.height,
      decoration: BoxDecoration(
        color: DaylineColors.border,
        borderRadius: widget.borderRadius,
      ),
    );

    return AnimatedBuilder(
      animation: _controller,
      child: block,
      builder: (context, child) {
        final reducedMotion =
            MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        if (!widget.animate || reducedMotion) return child!;
        final start = -1 + 2.2 * _controller.value;
        return ShaderMask(
          blendMode: BlendMode.srcIn,
          shaderCallback: (bounds) => LinearGradient(
            begin: Alignment(start, 0),
            end: Alignment(start + 0.9, 0),
            colors: const [
              DaylineColors.border,
              DaylineColors.surface,
              DaylineColors.border,
            ],
            stops: const [0.0, 0.5, 1.0],
          ).createShader(bounds),
          child: child,
        );
      },
    );
  }
}

/// Shimmer placeholder for a text line.
class DaylineShimmerLine extends StatelessWidget {
  const DaylineShimmerLine({
    super.key,
    this.width = 220,
    this.height = 14,
    this.animate = true,
  });

  final double width;
  final double height;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return DaylineShimmerBox(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(DaylineRadius.chip),
      animate: animate,
    );
  }
}

/// Shimmer placeholder for a task card.
class DaylineShimmerCard extends StatelessWidget {
  const DaylineShimmerCard({
    super.key,
    this.width = double.infinity,
    this.height = 96,
    this.animate = true,
  });

  final double width;
  final double height;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return DaylineShimmerBox(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(DaylineRadius.card),
      animate: animate,
    );
  }
}

/// Shimmer placeholder for a circular avatar.
class DaylineShimmerCircle extends StatelessWidget {
  const DaylineShimmerCircle({
    super.key,
    this.size = 48,
    this.animate = true,
  });

  final double size;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return DaylineShimmerBox(
      width: size,
      height: size,
      borderRadius: BorderRadius.circular(DaylineRadius.pill),
      animate: animate,
    );
  }
}

/// Shimmer placeholder for a filter chip.
class DaylineShimmerChip extends StatelessWidget {
  const DaylineShimmerChip({
    super.key,
    this.width = 96,
    this.height = 36,
    this.animate = true,
  });

  final double width;
  final double height;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    return DaylineShimmerBox(
      width: width,
      height: height,
      borderRadius: BorderRadius.circular(DaylineRadius.pill),
      animate: animate,
    );
  }
}
