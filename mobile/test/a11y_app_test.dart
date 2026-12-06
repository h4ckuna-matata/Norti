import 'package:artapp/accessibility/a11y_settings.dart';
import 'package:artapp/core/api.dart';
import 'package:artapp/feed/artwork_label.dart';
import 'package:artapp/core/api/generated/api.dart';
import 'package:artapp/profile/edit/edit_style_tab.dart';
import 'package:artapp/profile/profile_button.dart';
import 'package:artapp/profile/profile_sections.dart';
import 'package:artapp/profile/profile_style.dart';
import 'package:artapp/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'fixtures.dart';
import 'helpers.dart';
import 'profile_test.dart' show profileWith;

/// In: a widget. Out: it pumped on a phone screen at double text size, in a Scaffold.
Future<void> _pumpDoubleText(WidgetTester tester, Widget body) {
  usePhoneScreen(tester);
  return tester.pumpWidget(
    ProviderScope(
      overrides: [cityNameProvider.overrideWith((ref, id) => 'Kraków')],
      child: polishApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
          child: child!,
        ),
        home: Scaffold(body: body),
      ),
    ),
  );
}

Future<void> _pumpTrueColors(WidgetTester tester, {required bool invert}) => tester.pumpWidget(
  ProviderScope(
    overrides: [a11yProvider.overrideWith(() => A11yNotifier(A11ySettings(invert: invert)))],
    child: const TrueColors(child: SizedBox(key: Key('image'))),
  ),
);

void main() {
  setUpAll(loadAppFonts);

  testWidgets('true colors leave the image alone without inversion', (tester) async {
    await _pumpTrueColors(tester, invert: false);
    expect(find.byType(ColorFiltered), findsNothing);
    expect(find.byKey(const Key('image')), findsOneWidget);
  });

  testWidgets('true colors invert the image back under inversion', (tester) async {
    await _pumpTrueColors(tester, invert: true);
    expect(find.ancestor(of: find.byKey(const Key('image')), matching: find.byType(ColorFiltered)), findsOneWidget);
  });

  testWidgets('feed header fits with double text size in dark mode', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [cityNameProvider.overrideWith((ref, id) => 'Kraków')],
        child: polishApp(
          theme: appDark,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)),
            child: child!,
          ),
          home: Scaffold(
            body: ArtworkHeader(work: fixtureArtworks.first, top: 0, on: onColor(OnPhoto.dark)),
          ),
        ),
      ),
    );

    expect(find.text('Kraków'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('feed footer fits with double text size', (tester) async {
    await _pumpDoubleText(
      tester,
      Align(alignment: Alignment.bottomCenter, child: ArtworkFooter(work: fixtureArtworks.first, index: 0, count: 100, on: onColor(OnPhoto.dark))),
    );
    expect(find.text('1/100'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('style tab fits with double text size', (tester) async {
    await _pumpDoubleText(tester, EditStyleTab(theme: const ProfileTheme(), onChanged: (_) {}));
    expect(tester.takeException(), isNull);
  });

  testWidgets('for-sale strip fits with double text size', (tester) async {
    final style = ProfileStyle.of(const ProfileTheme());
    final profile = profileWith(const ProfileTheme());
    await _pumpDoubleText(
      tester,
      SingleChildScrollView(child: profileSection(ProfileThemeSectionsItem.forSale, profile, fixtureArtworks, style)),
    );
    expect(find.text('Returning from a Banquet'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.pump(const Duration(seconds: 2)); // let the tiles' reveal timers finish
  });

  testWidgets('buttons with long labels fit with double text size', (tester) async {
    await _pumpDoubleText(
      tester,
      Column(children: [
        ProfileButton(style: ProfileStyle.of(const ProfileTheme()), label: 'Napisz wiadomość do autora', icon: Icons.chat, onPressed: () {}),
        AppButton(label: 'Could not check offer status. Retry.', onPressed: () {}),
      ]),
    );
    expect(tester.takeException(), isNull);
  });
}
