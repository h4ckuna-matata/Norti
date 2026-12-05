import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

/// Text colors that stay readable on a given background.
typedef OnColor = ({bool dark, Color main, Color soft, Color accent});

bool isDark(Color color) => color.computeLuminance() < 0.35;

OnColor onColor(Color background) => isDark(background)
    ? (dark: true, main: paper, soft: paper.withValues(alpha: 0.75), accent: accentOnDark)
    : (dark: false, main: ink, soft: inkSoft, accent: accent);
