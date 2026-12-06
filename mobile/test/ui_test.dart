import 'package:artapp/ui/ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

// >------------------------------------------------------------------- Constants
const _darkBackground = Color(0xFF1F2A44);

/// Every shared widget on one screen; the golden doubles as a catalog for the team.
class _Catalog extends StatelessWidget {
  const _Catalog(this.theme);

  final ThemeData theme;

  @override
  Widget build(BuildContext context) => MaterialApp(
    theme: theme,
    debugShowCheckedModeBanner: false,
    locale: const Locale('pl'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(
      body: ListView(padding: const EdgeInsets.all(Space.xl), children: [
        _title('AppButton'),
        AppButton(label: 'primary', onPressed: () {}),
        const SizedBox(height: Space.s),
        const AppButton(label: 'primary, disabled', onPressed: null),
        Align(alignment: Alignment.centerLeft, child: AppButton(label: 'quiet', onPressed: () {}, kind: AppButtonKind.quiet)),
        _title('AppIconButton'),
        Row(children: [
          AppIconButton(icon: Icons.close, tooltip: 'Zamknij', onPressed: () {}),
          AppIconButton(icon: Icons.chevron_right, tooltip: 'Dalej', onPressed: () {}),
          AppIconButton(icon: Icons.chat_bubble_outline, tooltip: 'Czat', onPressed: () {}, color: theme.extension<AppColors>()!.accent),
          const AppIconButton(icon: Icons.wallpaper_outlined, tooltip: 'Wyłączony', onPressed: null),
        ]),
        _title('InfoRow'),
        const InfoRow(label: 'wymiary', value: '40 × 50 cm'),
        const SizedBox(height: 6),
        const InfoRow(label: 'opis', value: 'Olej na płótnie, 1889. Dłuższy tekst zawija się pod wartością.'),
        _title('Avatar'),
        const Row(spacing: Space.m, children: [Avatar(name: 'Ola'), Avatar(name: 'jan', size: 36)]),
        _title('OnColor + PageDots'),
        const Row(spacing: Space.s, children: [
          Expanded(child: _OnColorSample(OnPhoto.light)),
          Expanded(child: _OnColorSample(_darkBackground)),
        ]),
      ]),
    ),
  );

  Widget _title(String text) => Padding(
    padding: const EdgeInsets.only(top: Space.xl, bottom: Space.s),
    child: Text(text.toUpperCase(), style: TextStyle(fontFamily: 'PlexMono', fontSize: 11, color: theme.extension<AppColors>()!.accent).copyWith(letterSpacing: 1)),
  );
}

class _OnColorSample extends StatelessWidget {
  const _OnColorSample(this.background);

  final Color background;

  @override
  Widget build(BuildContext context) {
    final on = onColor(background);
    return Container(
      color: background,
      padding: const EdgeInsets.all(Space.m),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.xs, children: [
        Text(on.dark ? 'ciemne tło' : 'jasne tło', style: context.display(16, weight: 600).copyWith(color: on.main)),
        Text('soft', style: context.mono(11, color: on.soft)),
        Text('ACCENT', style: context.mono(11, color: on.accent)),
        PageDots(count: 4, index: 1, color: on.main),
      ]),
    );
  }
}

void main() {
  setUpAll(loadAppFonts);

  testWidgets('ui catalog', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(_Catalog(appLight));
    await expectLater(find.byType(_Catalog), matchesGoldenFile('goldens/ui_catalog.png'));
  });

  testWidgets('ui catalog, dark theme', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(_Catalog(appDark));
    await expectLater(find.byType(_Catalog), matchesGoldenFile('goldens/ui_catalog_dark.png'));
  });

  test('onColor picks light text on dark backgrounds', () {
    expect(onColor(_darkBackground).main, OnPhoto.light);
    expect(onColor(OnPhoto.light).main, OnPhoto.dark);
  });
}
