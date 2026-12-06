import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api.dart';
import '../ui/ui.dart';
import 'wallpaper_service.dart';

// >------------------------------------------------------------------- Constants
const _enabledKey = 'random_wallpaper_enabled';
const _legacyIntervalKey = 'random_wallpaper_interval_days';
const _intervalUnitKey = 'random_wallpaper_interval_unit';
const _intervalValueKey = 'random_wallpaper_interval_value';

enum WallpaperIntervalUnit {
  minutes('Minutes', 15, 59),
  hours('Hours', 1, 24),
  days('Days', 1, 30);

  const WallpaperIntervalUnit(this.label, this.minimum, this.maximum);

  final String label;
  final int minimum;
  final int maximum;
}

class WallpaperSettingsScreen extends ConsumerStatefulWidget {
  const WallpaperSettingsScreen({super.key});

  @override
  ConsumerState<WallpaperSettingsScreen> createState() =>
      _WallpaperSettingsScreenState();
}

class _WallpaperSettingsScreenState
    extends ConsumerState<WallpaperSettingsScreen> {
  var _enabled = false;
  var _intervalUnit = WallpaperIntervalUnit.days;
  var _intervalValue = 1;
  var _loading = true;
  var _saving = false;
  SharedPreferences? _preferences;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final preferences = await SharedPreferences.getInstance();
    final storedUnit = preferences.getString(_intervalUnitKey);
    final unit = switch (storedUnit) {
      'minutes' => WallpaperIntervalUnit.minutes,
      'hours' => WallpaperIntervalUnit.hours,
      _ => WallpaperIntervalUnit.days,
    };
    final savedValue = storedUnit == null
        ? preferences.getInt(_legacyIntervalKey) ?? 1
        : preferences.getInt(_intervalValueKey) ?? 1;
    final enabled = preferences.getBool(_enabledKey) ?? false;
    final intervalValue = savedValue.clamp(unit.minimum, unit.maximum).toInt();
    String? syncError;
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        await WallpaperService.setRandomSchedule(
          enabled: enabled,
          intervalMinutes: _toMinutes(unit, intervalValue),
          apiBaseUrl: ref.read(baseUrlProvider),
          setNow: false,
        );
      } on PlatformException catch (error) {
        syncError = error.message ?? 'Could not load wallpaper settings.';
      } on MissingPluginException {
        syncError = 'Automatic wallpapers are only available on Android.';
      }
    }
    if (!mounted) return;
    setState(() {
      _preferences = preferences;
      _enabled = enabled;
      _intervalUnit = unit;
      _intervalValue = intervalValue;
      _loading = false;
    });
    if (syncError != null) _showError(syncError);
  }

  int _toMinutes(WallpaperIntervalUnit unit, int value) => switch (unit) {
    WallpaperIntervalUnit.minutes => value,
    WallpaperIntervalUnit.hours => value * 60,
    WallpaperIntervalUnit.days => value * 24 * 60,
  };

  Future<void> _update({
    bool? enabled,
    WallpaperIntervalUnit? intervalUnit,
    int? intervalValue,
  }) async {
    final nextEnabled = enabled ?? _enabled;
    final nextUnit = intervalUnit ?? _intervalUnit;
    final nextValue = intervalValue ?? _intervalValue;
    setState(() => _saving = true);

    try {
      await WallpaperService.setRandomSchedule(
        enabled: nextEnabled,
        intervalMinutes: _toMinutes(nextUnit, nextValue),
        apiBaseUrl: ref.read(baseUrlProvider),
        setNow: enabled == true && !_enabled,
      );
      final preferences = _preferences!;
      await preferences.setBool(_enabledKey, nextEnabled);
      await preferences.setString(_intervalUnitKey, nextUnit.name);
      await preferences.setInt(_intervalValueKey, nextValue);
      await preferences.remove(_legacyIntervalKey);
      if (!mounted) return;
      setState(() {
        _enabled = nextEnabled;
        _intervalUnit = nextUnit;
        _intervalValue = nextValue;
        _saving = false;
      });
    } on PlatformException catch (error) {
      _showError(error.message ?? 'Could not update wallpaper settings.');
    } on MissingPluginException {
      _showError('Automatic wallpapers are only available on Android.');
    } catch (error) {
      _showError('Could not save wallpaper settings: $error');
    }
  }

  void _selectUnit(WallpaperIntervalUnit unit) {
    final value = _intervalValue.clamp(unit.minimum, unit.maximum).toInt();
    _update(intervalUnit: unit, intervalValue: value);
  }

  String get _intervalLabel => switch (_intervalUnit) {
    WallpaperIntervalUnit.minutes => '$_intervalValue min',
    WallpaperIntervalUnit.hours =>
      '$_intervalValue ${_intervalValue == 1 ? 'hour' : 'hours'}',
    WallpaperIntervalUnit.days =>
      '$_intervalValue ${_intervalValue == 1 ? 'day' : 'days'}',
  };

  void _showError(String message) {
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Settings')),
    body: _loading
        ? const Center(child: CircularProgressIndicator())
        : ListView(
            padding: const EdgeInsets.all(Space.xl),
            children: [
              Text('Wallpaper', style: context.display(24, weight: 600)),
              const SizedBox(height: Space.l),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Change wallpaper automatically'),
                subtitle: const Text('Choose a random artwork from the feed.'),
                value: _enabled,
                onChanged: _saving ? null : (value) => _update(enabled: value),
              ),
              const SizedBox(height: Space.l),
              SegmentedButton<WallpaperIntervalUnit>(
                showSelectedIcon: false,
                segments: [
                  for (final unit in WallpaperIntervalUnit.values)
                    ButtonSegment(value: unit, label: Text(unit.label)),
                ],
                selected: {_intervalUnit},
                onSelectionChanged: _saving
                    ? null
                    : (selected) => _selectUnit(selected.first),
              ),
              const SizedBox(height: Space.s),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Interval', style: context.display(16, weight: 600)),
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Decrease interval',
                        onPressed:
                            _saving || _intervalValue <= _intervalUnit.minimum
                            ? null
                            : () => _update(intervalValue: _intervalValue - 1),
                        icon: const Icon(Icons.remove),
                      ),
                      SizedBox(
                        width: 76,
                        child: Text(
                          _intervalLabel,
                          textAlign: TextAlign.center,
                          style: context.mono(13),
                        ),
                      ),
                      IconButton(
                        tooltip: 'Increase interval',
                        onPressed:
                            _saving || _intervalValue >= _intervalUnit.maximum
                            ? null
                            : () => _update(intervalValue: _intervalValue + 1),
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: Space.m),
              Text(
                'Android may delay updates. Minimum interval is 15 minutes.',
                style: context.mono(12),
              ),
            ],
          ),
  );
}
