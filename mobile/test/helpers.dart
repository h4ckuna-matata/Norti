import 'dart:io';

import 'package:artapp/ui/ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  for (final path in paths) {
    loader.addFont(File(path).readAsBytes().then((b) => ByteData.sublistView(b)));
  }
  await loader.load();
}

/// Real fonts instead of the test's boxes, so goldens show actual text and icons.
Future<void> loadAppFonts() async {
  await _loadFont('Bricolage', ['assets/fonts/BricolageGrotesque.ttf']);
  await _loadFont('PlexMono', ['assets/fonts/IBMPlexMono-Regular.ttf', 'assets/fonts/IBMPlexMono-Medium.ttf']);
  await _loadFont('Fraunces', ['assets/fonts/Fraunces.ttf']);
  await _loadFont('InstrumentSerif', ['assets/fonts/InstrumentSerif-Regular.ttf', 'assets/fonts/InstrumentSerif-Italic.ttf']);
  await _loadFont('Caveat', ['assets/fonts/Caveat.ttf']);
  await _loadFont('Unbounded', ['assets/fonts/Unbounded.ttf']);
  await _loadFont('Syne', ['assets/fonts/Syne.ttf']);
  await _loadFont('Pixelify', ['assets/fonts/PixelifySans.ttf']);
  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  await _loadFont('MaterialIcons', ['$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
}

/// 390×844 phone at 2× density, reset after the test.
void usePhoneScreen(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 844) * 2;
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

/// In: a home widget, optional theme and builder. Out: a MaterialApp with the app's Polish texts.
MaterialApp polishApp({required Widget home, ThemeData? theme, TransitionBuilder? builder}) => MaterialApp(
  theme: theme ?? appLight,
  builder: builder,
  locale: const Locale('pl'),
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: home,
);
