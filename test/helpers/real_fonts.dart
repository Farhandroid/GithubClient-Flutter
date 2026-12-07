import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:github_client_flutter/app/theme/app_fonts.dart';

/// Loads the app's bundled fonts, so text is measured as on a device
/// instead of with the test font, which draws every glyph 1 em wide.
///
/// Fonts stay loaded for the rest of the test file, so call it only in
/// files whose layout expectations are written for the real fonts.
Future<void> loadRealFonts() async {
  const fontAssets = {
    AppFonts.sans: 'assets/fonts/PlusJakartaSans-Variable.ttf',
    AppFonts.mono: 'assets/fonts/JetBrainsMono-Variable.ttf',
  };
  for (final MapEntry(key: family, value: asset) in fontAssets.entries) {
    await (FontLoader(family)..addFont(rootBundle.load(asset))).load();
  }
}

/// The words in [paragraph] that are split across two lines, such as
/// "mojomb" / "o". A break after a space or a hyphen is not a split.
List<String> wordsBrokenAcrossLines(RenderParagraph paragraph) {
  final text = paragraph.text.toPlainText();
  final wordCharacter = RegExp(r'[\p{L}\p{N}]', unicode: true);
  bool isWordCharacter(int index) => wordCharacter.hasMatch(text[index]);

  final brokenWords = <String>[];
  double? previousTop;
  for (var index = 0; index < text.length; index++) {
    final boxes = paragraph.getBoxesForSelection(
      TextSelection(baseOffset: index, extentOffset: index + 1),
    );
    if (boxes.isEmpty) {
      continue;
    }
    final top = boxes.first.top;
    final startsNewLine = previousTop != null && top > previousTop;
    previousTop = top;
    if (!startsNewLine || !isWordCharacter(index - 1)) {
      continue;
    }
    if (!isWordCharacter(index)) {
      continue;
    }
    var wordStart = index - 1;
    while (wordStart > 0 && isWordCharacter(wordStart - 1)) {
      wordStart--;
    }
    var wordEnd = index + 1;
    while (wordEnd < text.length && isWordCharacter(wordEnd)) {
      wordEnd++;
    }
    brokenWords.add(text.substring(wordStart, wordEnd));
  }
  return brokenWords;
}
