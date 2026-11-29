import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

const Map<String, String> fontLicenseAssets = {
  'Plus Jakarta Sans': 'assets/fonts/PlusJakartaSans-OFL.txt',
  'JetBrains Mono': 'assets/fonts/JetBrainsMono-OFL.txt',
};

/// The OFL licenses of the bundled fonts, for Flutter's license page.
Stream<LicenseEntry> fontLicenses(AssetBundle bundle) async* {
  for (final MapEntry(key: font, value: path) in fontLicenseAssets.entries) {
    yield LicenseEntryWithLineBreaks([font], await bundle.loadString(path));
  }
}
