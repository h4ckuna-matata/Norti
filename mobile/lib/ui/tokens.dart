import 'package:material_ui/material_ui.dart';

// >------------------------------------------------------------------- Constants
const paper = Color(0xFFEFEEEA);
const ink = Color(0xFF121212);
const inkSoft = Color(0xFF3A3A36);
const accent = Color(0xFF2F3BFF);
const accentOnDark = Color(0xFFB4BAFF);
const scrim = Color(0x9E121212); // ink at 62%, for controls over a camera image or photo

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

abstract final class Motion {
  static const fade = Duration(milliseconds: 250);
  static const grow = Duration(milliseconds: 300);
}

// Bricolage is a variable font: weight goes through the 'wght' axis.
TextStyle display(double size, {double weight = 400}) => TextStyle(
  fontFamily: 'Bricolage',
  fontSize: size,
  height: 1.1,
  color: ink,
  fontVariations: [FontVariation.weight(weight)],
);

TextStyle mono(double size, {Color color = inkSoft}) =>
    TextStyle(fontFamily: 'PlexMono', fontSize: size, color: color);
