import 'package:artapp/wallpaper/wallpaper_settings_screen.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

const _wallpaperChannel = MethodChannel('artapp/wallpaper');

void main() {
  final calls = <MethodCall>[];

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_wallpaperChannel, (call) async {
          if (call.method == 'setRandomSchedule') calls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(_wallpaperChannel, null);
  });

  testWidgets('selects minute intervals and persists them', (tester) async {
    await tester.pumpWidget(
      ProviderScope(child: polishApp(home: const WallpaperSettingsScreen())),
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

    await tester.tap(find.text('Minuty'));
    await tester.pumpAndSettle();
    expect(find.text('15 min'), findsOneWidget);
    expect(calls.last.arguments['intervalMinutes'], 15);

    await tester.tap(find.byTooltip('Dłuższy odstęp'));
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
      ProviderScope(child: polishApp(home: const WallpaperSettingsScreen())),
    );
    await tester.pumpAndSettle();

    expect(find.text('3 dni'), findsOneWidget);
    await tester.tap(find.text('Godziny'));
    await tester.pumpAndSettle();

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('random_wallpaper_interval_unit'), 'hours');
    expect(preferences.getInt('random_wallpaper_interval_value'), 3);
    expect(preferences.getInt('random_wallpaper_interval_days'), isNull);
    expect(calls.last.arguments['intervalMinutes'], 180);
  });
}
