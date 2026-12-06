import 'package:artapp/wallpaper/wallpaper_settings_screen.dart';
import 'package:artapp/ui/theme.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _wallpaperChannel = MethodChannel('artapp/wallpaper');

void main() {
  final calls = <MethodCall>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_wallpaperChannel, (call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_wallpaperChannel, null);
  });

  testWidgets('selects minute intervals and persists them', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(theme: appLight, home: const WallpaperSettingsScreen())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(calls.first.method, 'setRandomSchedule');
    expect(calls.first.arguments['enabled'], isFalse);
    expect(calls.last.arguments['enabled'], isTrue);
    expect(calls.last.arguments['setNow'], isTrue);
    expect(calls.last.arguments['intervalMinutes'], 1440);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        'random_wallpaper_enabled',
      ),
      isTrue,
    );

    await tester.tap(find.text('Minutes'));
    await tester.pumpAndSettle();
    expect(find.text('15 min'), findsOneWidget);
    expect(calls.last.arguments['intervalMinutes'], 15);

    await tester.tap(find.byTooltip('Increase interval'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('random_wallpaper_interval_unit'), 'minutes');
    expect(preferences.getInt('random_wallpaper_interval_value'), 16);
    expect(preferences.getInt('random_wallpaper_interval_days'), isNull);
    expect(calls.last.arguments['intervalMinutes'], 16);
  });

  testWidgets('migrates the existing saved day interval', (tester) async {
    SharedPreferences.setMockInitialValues({
      'random_wallpaper_enabled': true,
      'random_wallpaper_interval_days': 3,
    });
    await tester.pumpWidget(
      ProviderScope(child: MaterialApp(theme: appLight, home: const WallpaperSettingsScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('3 days'), findsOneWidget);
    await tester.tap(find.text('Hours'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('random_wallpaper_interval_unit'), 'hours');
    expect(preferences.getInt('random_wallpaper_interval_value'), 3);
    expect(preferences.getInt('random_wallpaper_interval_days'), isNull);
    expect(calls.last.arguments['intervalMinutes'], 180);
  });
}
