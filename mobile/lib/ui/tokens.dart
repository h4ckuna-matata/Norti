import 'package:material_ui/material_ui.dart';

import 'palette.dart';

// >------------------------------------------------------------------- Constants
// Picture frames for "view on your wall"; same values as WallFrame in the Android code.
const frameBlack = Color(0xFF151515);
const frameWhite = Color(0xFFFAF9F6);
const frameOak = Color(0xFFA87B4F);
const frameWalnut = Color(0xFF5A3B26);
const frameGold = Color(0xFFB8963E);
const frameMetal = Color(0xFFA7A9AC);
const matWhite = Color(0xFFF4F1EA);

abstract final class Space {
  static const xs = 4.0;
  static const s = 8.0;
  static const m = 12.0;
  static const l = 16.0;
  static const xl = 20.0;
}

/// In: a height designed at 100% text and the text height inside it. Out: that height plus what the text scale adds.
double textHeight(BuildContext context, double height, double text) =>
    height + MediaQuery.textScalerOf(context).scale(text) - text;

abstract final class Motion {
  static const fade = Duration(milliseconds: 250);
  static const grow = Duration(milliseconds: 300);
}

/// The app's two type faces, colored from the theme: display in ink, mono in soft ink.
extension AppText on BuildContext {
  // Bricolage is a variable font: weight goes through the 'wght' axis.
  TextStyle display(double size, {double weight = 400}) => TextStyle(
    fontFamily: 'Bricolage',
    fontSize: size,
    height: 1.1,
    color: colors.ink,
    fontVariations: [FontVariation.weight(weight)],
  );

  TextStyle mono(double size, {Color? color}) =>
      TextStyle(fontFamily: 'PlexMono', fontSize: size, color: color ?? colors.inkSoft);
}
