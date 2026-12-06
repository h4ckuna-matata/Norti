import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../chat/artwork_thumb.dart';
import '../core/api.dart';
import '../feed/artwork_format.dart';
import '../feed/feed_provider.dart';
import '../ui/ui.dart';
import 'wallpaper_service.dart';

// >------------------------------------------------------------------- Constants
const _enabledKey = 'random_wallpaper_enabled';
const _legacyIntervalKey = 'random_wallpaper_interval_days';
const _intervalUnitKey = 'random_wallpaper_interval_unit';
const _intervalValueKey = 'random_wallpaper_interval_value';

enum WallpaperIntervalUnit {
  minutes(15, 59),
  hours(1, 24),
  days(1, 30);

  const WallpaperIntervalUnit(this.minimum, this.maximum);

  final int minimum;
  final int maximum;

  String label(AppLocalizations t) => switch (this) {
    WallpaperIntervalUnit.minutes => t.wallpaperUnitMinutes,
    WallpaperIntervalUnit.hours => t.wallpaperUnitHours,
    WallpaperIntervalUnit.days => t.wallpaperUnitDays,
  };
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
  String? _currentId;
  SharedPreferences? _preferences;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final currentId = WallpaperService.currentWallpaperArtworkId();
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
    String Function(AppLocalizations t)? syncError;
    if (defaultTargetPlatform == TargetPlatform.android) {
      try {
        await WallpaperService.setRandomSchedule(
          enabled: enabled,
          intervalMinutes: _toMinutes(unit, intervalValue),
          apiBaseUrl: ref.read(baseUrlProvider),
          setNow: false,
        );
      } on PlatformException catch (error) {
        syncError = (t) => error.message ?? t.wallpaperLoadFailed;
      } on MissingPluginException {
        syncError = (t) => t.wallpaperAndroidOnly;
      }
    }
    final id = await currentId;
    if (!mounted) return;
    setState(() {
      _currentId = id;
      _preferences = preferences;
      _enabled = enabled;
      _intervalUnit = unit;
      _intervalValue = intervalValue;
      _loading = false;
    });
    if (syncError != null) _showError(syncError);
  }

  Future<void> _openCurrent(String id) async {
    await context.push('/artwork/$id');
    final currentId = await WallpaperService.currentWallpaperArtworkId();
    if (mounted) setState(() => _currentId = currentId);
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
      _showError((t) => error.message ?? t.wallpaperUpdateFailed);
    } on MissingPluginException {
      _showError((t) => t.wallpaperAndroidOnly);
    } catch (error) {
      _showError((t) => t.wallpaperSaveFailed('$error'));
    }
  }

  void _selectUnit(WallpaperIntervalUnit unit) {
    final value = _intervalValue.clamp(unit.minimum, unit.maximum).toInt();
    _update(intervalUnit: unit, intervalValue: value);
  }

  String _intervalLabel(AppLocalizations t) => switch (_intervalUnit) {
    WallpaperIntervalUnit.minutes => t.wallpaperIntervalMinutes(_intervalValue),
    WallpaperIntervalUnit.hours => t.wallpaperIntervalHours(_intervalValue),
    WallpaperIntervalUnit.days => t.wallpaperIntervalDays(_intervalValue),
  };

  /// In: the message, built once the screen is known to be mounted. Out: a snackbar.
  void _showError(String Function(AppLocalizations t) message) {
    if (!mounted) return;
    setState(() => _saving = false);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message(context.l10n))));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(t.wallpaperSettingsTitle)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(Space.xl),
              children: [
                Text(t.wallpaperTitle, style: context.display(24, weight: 600)),
                const SizedBox(height: Space.l),
                if (_currentId case final id?) ...[
                  _CurrentWallpaper(artworkId: id, onTap: () => _openCurrent(id)),
                  const SizedBox(height: Space.l),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(t.wallpaperAutoTitle),
                  subtitle: Text(t.wallpaperAutoSubtitle),
                  value: _enabled,
                  onChanged: _saving
                      ? null
                      : (value) => _update(enabled: value),
                ),
                const SizedBox(height: Space.l),
                SegmentedButton<WallpaperIntervalUnit>(
                  showSelectedIcon: false,
                  segments: [
                    for (final unit in WallpaperIntervalUnit.values)
                      ButtonSegment(value: unit, label: Text(unit.label(t))),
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
                    Text(
                      t.wallpaperInterval,
                      style: context.display(16, weight: 600),
                    ),
                    Row(
                      children: [
                        IconButton(
                          tooltip: t.wallpaperIntervalDecrease,
                          onPressed:
                              _saving || _intervalValue <= _intervalUnit.minimum
                              ? null
                              : () =>
                                    _update(intervalValue: _intervalValue - 1),
                          icon: const Icon(Icons.remove),
                        ),
                        SizedBox(
                          width: 76,
                          child: Text(
                            _intervalLabel(t),
                            textAlign: TextAlign.center,
                            style: context.mono(13),
                          ),
                        ),
                        IconButton(
                          tooltip: t.wallpaperIntervalIncrease,
                          onPressed:
                              _saving || _intervalValue >= _intervalUnit.maximum
                              ? null
                              : () =>
                                    _update(intervalValue: _intervalValue + 1),
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: Space.m),
                Text(t.wallpaperIntervalNote, style: context.mono(12)),
              ],
            ),
    );
  }
}

/// In: the wallpaper's artwork id. Out: a label and a tappable row with its thumb, title and artist; nothing until loaded.
class _CurrentWallpaper extends ConsumerWidget {
  const _CurrentWallpaper({required this.artworkId, required this.onTap});

  final String artworkId;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final work = ref.watch(artworkProvider(artworkId)).value;
    if (work == null) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.wallpaperCurrent, style: context.mono(12)),
        const SizedBox(height: Space.s),
        InkWell(
          onTap: onTap,
          child: Row(children: [
            ArtworkThumb(path: work.imageUrl, size: 56),
            const SizedBox(width: Space.m),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titleOf(context.l10n, work), style: context.display(17, weight: 600), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(work.artist.displayName, style: context.mono(12)),
                ],
              ),
            ),
          ]),
        ),
      ],
    );
  }
}
