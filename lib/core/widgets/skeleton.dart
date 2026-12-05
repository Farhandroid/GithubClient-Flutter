import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:material_ui/material_ui.dart';

final class SkeletonBox extends StatelessWidget {
  const new({
    required this.height,
    this.width,
    this.radius = AppRadius.xs,
    super.key,
  });

  final double height;
  final double? width;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.surfaceContainerHigh;

    return SizedBox(
      width: width,
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(radius),
          color: color,
        ),
      ),
    );
  }
}
