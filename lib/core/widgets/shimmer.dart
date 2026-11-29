import 'package:material_ui/material_ui.dart';

const _sweepDuration = Duration(milliseconds: 1500);

final class Shimmer extends StatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  State<Shimmer> createState() => _ShimmerState();
}

final class _ShimmerState extends State<Shimmer>
    with SingleTickerProviderStateMixin {
  AnimationController? _controller;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _releaseController();
      return;
    }
    _controller ??= AnimationController(vsync: this, duration: _sweepDuration)
      ..repeat();
  }

  @override
  void dispose() {
    _releaseController();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return RepaintBoundary(child: widget.child);
    }

    final scheme = Theme.of(context).colorScheme;
    final base = scheme.surfaceContainerHigh;
    final highlight = scheme.surfaceContainerHighest;

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: controller,
        builder: (context, child) {
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) {
              final dx = -bounds.width + controller.value * bounds.width * 2;
              return LinearGradient(
                colors: [base, highlight, base],
              ).createShader(Rect.fromLTWH(dx, 0, bounds.width, bounds.height));
            },
            child: child,
          );
        },
        child: widget.child,
      ),
    );
  }

  void _releaseController() {
    _controller?.dispose();
    _controller = null;
  }
}
