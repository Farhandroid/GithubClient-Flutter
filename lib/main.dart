import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:github_client_flutter/app/app.dart';
import 'package:github_client_flutter/app/font_licenses.dart';

void main() {
  LicenseRegistry.addLicense(() => fontLicenses(rootBundle));
  runApp(const ProviderScope(child: App()));
}
