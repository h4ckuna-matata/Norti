import 'package:flutter/services.dart';

class WallpaperService {
  static const _channel = MethodChannel('artapp/wallpaper');

  static Future<void> setCurrent(String imageUrl) =>
      _channel.invokeMethod<void>('setCurrent', {'imageUrl': imageUrl});

  static Future<void> setRandomSchedule({
    required bool enabled,
    required int intervalDays,
    required String apiBaseUrl,
    required bool setNow,
  }) => _channel.invokeMethod<void>('setRandomSchedule', {
    'enabled': enabled,
    'intervalDays': intervalDays,
    'apiBaseUrl': apiBaseUrl,
    'setNow': setNow,
  });
}
