import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_shadows.dart';
import 'package:github_client_flutter/core/widgets/focus_ring.dart';
import 'package:material_ui/material_ui.dart';

/// A raised surface: `surfaceContainerLow` with a soft theme shadow.
/// Tappable when [onTap] is set; the ripple is clipped to the corners.
final class SurfaceCard extends StatelessWidget {
  const new({
    required this.child,
    this.onTap,
    this.radius = AppRadius.lg,
    this.padding = EdgeInsets.zero,
    super.key,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderRadius = BorderRadius.circular(radius);
    final content = Padding(padding: padding, child: child);
    final tap = onTap;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: AppShadows.card(theme.extension<AppColors>()!.cardShadow),
      ),
      child: Material(
        borderRadius: borderRadius,
        clipBehavior: Clip.antiAlias,
        color: theme.colorScheme.surfaceContainerLow,
        child: tap == null
            ? content
            : FocusRing(
                borderRadius: borderRadius,
                child: InkWell(onTap: tap, child: content),
              ),
      ),
    );
  }
}
