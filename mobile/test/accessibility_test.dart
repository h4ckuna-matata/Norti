import 'package:artapp/accessibility/a11y_settings.dart';
import 'package:artapp/accessibility/accessibility_screen.dart';
import 'package:artapp/ui/theme.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('dark theme and invert are applied and saved', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        child: MaterialApp(theme: appLight, home: const AccessibilityScreen()),
      ),
    );

    await tester.tap(find.text('Dark'));
    await tester.tap(find.widgetWithText(SwitchListTile, 'Invert colors'));
    await tester.pumpAndSettle();

    final container = ProviderScope.containerOf(tester.element(find.byType(AccessibilityScreen)));
    final settings = container.read(a11yProvider);
    expect(settings.themeMode, ThemeMode.dark);
    expect(settings.invert, isTrue);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('a11y.theme'), 'dark');
    expect(prefs.getBool('a11y.invert'), isTrue);
  });

  test('read restores saved settings', () async {
    SharedPreferences.setMockInitialValues({
      'a11y.theme': 'light',
      'a11y.textScale': 1.5,
      'a11y.invert': true,
      'a11y.plainProfiles': true,
    });
    final settings = A11ySettings.read(await SharedPreferences.getInstance());
    expect(settings.themeMode, ThemeMode.light);
    expect(settings.textScale, 1.5);
    expect(settings.invert, isTrue);
    expect(settings.plainProfiles, isTrue);
  });
}
