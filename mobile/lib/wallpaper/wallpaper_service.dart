import 'package:flutter/services.dart';

class WallpaperService {
  static const _channel = MethodChannel('artapp/wallpaper');

  static Future<void> setCurrent(String imageUrl, String artworkId) =>
      _channel.invokeMethod<void>('setCurrent', {'imageUrl': imageUrl, 'artworkId': artworkId});

  static Future<void> setRandomSchedule({
    required bool enabled,
    required int intervalMinutes,
    required String apiBaseUrl,
    required bool setNow,
  }) => _channel.invokeMethod<void>('setRandomSchedule', {
    'enabled': enabled,
    'intervalMinutes': intervalMinutes,
    'apiBaseUrl': apiBaseUrl,
    'setNow': setNow,
  });

  /// Out: the artwork id the widget launched the app with, once; null otherwise.
  static Future<String?> takeLaunchArtwork() => _getId('takeLaunchArtwork');

  /// Out: the artwork id on the wallpaper now; null if unknown or changed outside the app.
  static Future<String?> currentWallpaperArtworkId() => _getId('currentWallpaperArtworkId');

  /// In: what to do when the widget is tapped while the app runs.
  static void onOpenArtwork(void Function(String id) open) => _channel.setMethodCallHandler((call) async {
    if (call.method == 'openArtwork') open((call.arguments as Map)['artworkId'] as String);
  });

  static Future<String?> _getId(String method) async {
    try {
      return await _channel.invokeMethod<String>(method);
    } on MissingPluginException {
      return null;
    }
  }
}
