import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/app.dart';

void main() {
  runApp(const ProviderScope(child: App()));
}
