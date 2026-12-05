import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// The arrow chip at the end of a tappable list row. It shows the row opens
/// something; screen readers get that from the row's label instead.
final class RowArrow extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ExcludeSemantics(
      child: SizedBox.square(
        dimension: AppSizes.rowArrow,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            shape: BoxShape.circle,
          ),
          child: Icon(
            Icons.arrow_forward_rounded,
            color: scheme.onPrimaryContainer,
            size: AppSizes.iconSmall,
          ),
        ),
      ),
    );
  }
}
