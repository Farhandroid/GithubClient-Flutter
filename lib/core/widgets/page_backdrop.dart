import 'package:flutter/services.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// The page background behind [child]. Day: a teal wash that fades into
/// the surface. Night: a soft mint glow placed at [glowAlignment].
/// Both are plain gradients, so nothing is blurred at runtime. Screens that
/// use it have no app bar, so it also keeps the status bar icons readable.
final class PageBackdrop extends StatelessWidget {
  const new({
    required this.child,
    this.glowAlignment = AlignmentDirectional.topEnd,
    super.key,
  });

  final Widget child;
  final AlignmentGeometry glowAlignment;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = theme.extension<AppColors>()!.backdropTint;
    final isDay = theme.brightness == Brightness.light;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDay ? _dayStatusBar : _nightStatusBar,
      child: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: AppSizes.backdropHeight,
            child: IgnorePointer(
              child: ExcludeSemantics(
                child: isDay
                    ? _Wash(tint: tint, surface: theme.colorScheme.surface)
                    : _Glow(tint: tint, alignment: glowAlignment),
              ),
            ),
          ),
          Positioned.fill(child: child),
        ],
      ),
    );
  }
}

// Only the status bar fields: the SystemUiOverlayStyle.dark and .light
// presets also paint the navigation bar black, which this widget must not do.
const _dayStatusBar = SystemUiOverlayStyle(
  statusBarIconBrightness: Brightness.dark,
  statusBarBrightness: Brightness.light,
);

const _nightStatusBar = SystemUiOverlayStyle(
  statusBarIconBrightness: Brightness.light,
  statusBarBrightness: Brightness.dark,
);

final class _Wash extends StatelessWidget {
  const new({required this.tint, required this.surface});

  final Color tint;
  final Color surface;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [tint, surface],
        ),
      ),
    );
  }
}

final class _Glow extends StatelessWidget {
  const new({required this.tint, required this.alignment});

  final Color tint;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: SizedBox.square(
        dimension: AppSizes.glowSize,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(colors: [tint, tint.withAlpha(0)]),
          ),
        ),
      ),
    );
  }
}
