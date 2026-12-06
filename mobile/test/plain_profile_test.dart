import 'package:artapp/accessibility/a11y_settings.dart';
import 'package:artapp/core/api.dart';
import 'package:artapp/core/api/generated/api.dart';
import 'package:artapp/profile/profile_provider.dart';
import 'package:artapp/profile/profile_style.dart';
import 'package:artapp/profile/profile_view.dart';
import 'package:artapp/ui/ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';
import 'profile_test.dart';

const _loud = ProfileTheme(
  font: ProfileThemeFont.pixel,
  bgColor: '#FF00AA',
  textColor: '#00FF00',
  accentColor: '#FFFF00',
  texture: ProfileThemeTexture.dots,
  galleryLayout: ProfileThemeGalleryLayout.masonry,
);

void main() {
  setUpAll(loadAppFonts);

  test('plain style takes app colors and Bricolage, keeps the layout', () {
    final style = ProfileStyle.plain(_loud, darkColors);
    expect(style.bg, darkColors.paper);
    expect(style.text, darkColors.ink);
    expect(style.accent, darkColors.accent);
    expect(style.theme.font, ProfileThemeFont.bricolage);
    expect(style.theme.texture, ProfileThemeTexture.none);
    expect(style.theme.galleryLayout, ProfileThemeGalleryLayout.masonry);
  });

  testWidgets('with plain profiles on, the page uses the app paper color', (tester) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          a11yProvider.overrideWith(() => A11yNotifier(const A11ySettings(plainProfiles: true))),
          mediaImageProvider.overrideWith((ref, path) => null),
          meProvider.overrideWith((ref) => Future.error('offline')),
        ],
        child: MaterialApp(
          theme: appLight,
          home: Scaffold(
            body: ProfileView(profile: profileWith(_loud), works: profileWorks),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    final box = tester.widget<ColoredBox>(
      find.descendant(of: find.byType(ProfileView), matching: find.byType(ColoredBox)).first,
    );
    expect(box.color, lightColors.paper);
  });
}
