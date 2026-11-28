import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MainApp());
}

/// The root widget shown when the process starts.
class MainApp extends StatelessWidget {
  /// Creates the root widget.
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(body: Center(child: Text('Hello World!'))),
    );
  }
}
