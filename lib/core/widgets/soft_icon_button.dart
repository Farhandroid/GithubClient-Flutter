import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/core/widgets/surface_card.dart';
import 'package:material_ui/material_ui.dart';

/// A 48×48 icon button drawn as a soft raised card, for screens without an
/// app bar. [tooltip] is also its screen reader label. Disabled when
/// [onPressed] is null.
final class SoftIconButton extends StatelessWidget {
  const new({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = onPressed != null;

    return Tooltip(
      message: tooltip,
      child: Semantics(
        button: true,
        enabled: isEnabled,
        child: SurfaceCard(
          radius: AppRadius.md,
          onTap: onPressed,
          child: SizedBox.square(
            dimension: AppSizes.tapTarget,
            child: Icon(
              icon,
              color: isEnabled
                  ? theme.colorScheme.onSurface
                  : theme.disabledColor,
              size: AppSizes.icon,
            ),
          ),
        ),
      ),
    );
  }
}
