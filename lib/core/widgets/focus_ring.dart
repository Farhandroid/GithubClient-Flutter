import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:material_ui/material_ui.dart';

/// Draws a `primary` ring over [child] while keyboard focus is inside it.
///
/// The ink focus overlay alone is too faint to see (about 1.3:1). Like that
/// overlay, the ring shows only when focus moves by keyboard, not on touch.
final class FocusRing extends StatefulWidget {
  const new({required this.borderRadius, required this.child, super.key});

  final BorderRadius borderRadius;
  final Widget child;

  @override
  State<FocusRing> createState() => _FocusRingState();
}

final class _FocusRingState extends State<FocusRing> {
  var _hasFocus = false;

  @override
  void initState() {
    super.initState();
    FocusManager.instance.addHighlightModeListener(_onHighlightModeChange);
  }

  @override
  void dispose() {
    FocusManager.instance.removeHighlightModeListener(_onHighlightModeChange);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isVisible =
        _hasFocus &&
        FocusManager.instance.highlightMode == FocusHighlightMode.traditional;

    return Focus(
      canRequestFocus: false,
      skipTraversal: true,
      includeSemantics: false,
      onFocusChange: (hasFocus) => setState(() => _hasFocus = hasFocus),
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: isVisible
            ? BoxDecoration(
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary,
                  width: AppSizes.focusRing,
                ),
                borderRadius: widget.borderRadius,
              )
            : const BoxDecoration(),
        child: widget.child,
      ),
    );
  }

  void _onHighlightModeChange(FocusHighlightMode mode) {
    if (mounted) {
      setState(() {});
    }
  }
}
