import 'package:artapp/wallpaper/wallpaper_settings_screen.dart';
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

  testWidgets('enables random wallpapers and persists the selected interval', (
    tester,
  ) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: WallpaperSettingsScreen())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(SwitchListTile));
    await tester.pumpAndSettle();

    expect(calls.single.method, 'setRandomSchedule');
    expect(calls.single.arguments['enabled'], isTrue);
    expect(calls.single.arguments['setNow'], isTrue);
    expect(
      (await SharedPreferences.getInstance()).getBool(
        'random_wallpaper_enabled',
      ),
      isTrue,
    );

    await tester.tap(find.byType(DropdownButtonFormField<int>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('3').last);
    await tester.pumpAndSettle();

    expect(
      (await SharedPreferences.getInstance()).getInt(
        'random_wallpaper_interval_days',
      ),
      3,
    );
    expect(calls.last.arguments['intervalDays'], 3);
  });
}
