import 'package:material_ui/material_ui.dart';

import 'palette.dart';


/// Text colors that stay readable on a given background.
typedef OnColor = ({bool dark, Color main, Color soft, Color accent});

bool isDark(Color color) => color.computeLuminance() < 0.35;

OnColor onColor(Color background) => isDark(background)
    ? (dark: true, main: OnPhoto.light, soft: OnPhoto.light.withValues(alpha: 0.75), accent: OnPhoto.accentOnDark)
    : (dark: false, main: OnPhoto.dark, soft: OnPhoto.darkSoft, accent: OnPhoto.accentOnLight);
