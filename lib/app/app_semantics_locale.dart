import 'package:material_ui/material_ui.dart';

/// Gives every semantics node below it the app's locale, so screen readers
/// read the app's text in the app's language whatever the phone's language.
final class AppSemanticsLocale extends StatelessWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      localeForSubtree: Localizations.localeOf(context),
      child: child,
    );
  }
}
