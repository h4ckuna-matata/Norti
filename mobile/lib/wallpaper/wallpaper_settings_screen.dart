import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/api.dart';
import '../ui/ui.dart';
import 'wallpaper_service.dart';

// >------------------------------------------------------------------- Constants
const _enabledKey = 'random_wallpaper_enabled';
const _intervalKey = 'random_wallpaper_interval_days';

class WallpaperSettingsScreen extends ConsumerStatefulWidget {
  const WallpaperSettingsScreen({super.key});

  @override
  ConsumerState<WallpaperSettingsScreen> createState() =>
      _WallpaperSettingsScreenState();
}

class _WallpaperSettingsScreenState
    extends ConsumerState<WallpaperSettingsScreen> {
  var _enabled = false;
  var _intervalDays = 1;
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
    if (!mounted) return;
    setState(() {
      _preferences = preferences;
      _enabled = preferences.getBool(_enabledKey) ?? false;
      _intervalDays = preferences.getInt(_intervalKey) ?? 1;
      _loading = false;
    });
  }

  Future<void> _update({bool? enabled, int? intervalDays}) async {
    final nextEnabled = enabled ?? _enabled;
    final nextInterval = intervalDays ?? _intervalDays;
    setState(() => _saving = true);

    try {
      await WallpaperService.setRandomSchedule(
        enabled: nextEnabled,
        intervalDays: nextInterval,
        apiBaseUrl: ref.read(baseUrlProvider),
        setNow: enabled == true && !_enabled,
      );
      final preferences = _preferences!;
      await preferences.setBool(_enabledKey, nextEnabled);
      await preferences.setInt(_intervalKey, nextInterval);
      if (!mounted) return;
      setState(() {
        _enabled = nextEnabled;
        _intervalDays = nextInterval;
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
              Text('Wallpaper', style: display(24, weight: 600)),
              const SizedBox(height: Space.l),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Change wallpaper automatically'),
                subtitle: const Text('Choose a random artwork from the feed.'),
                value: _enabled,
                onChanged: _saving ? null : (value) => _update(enabled: value),
              ),
              const SizedBox(height: Space.l),
              Text('Change every', style: display(16, weight: 600)),
              const SizedBox(height: Space.s),
              DropdownButtonFormField<int>(
                initialValue: _intervalDays,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  suffixText: 'days',
                ),
                items: [
                  for (var days = 1; days <= 30; days++)
                    DropdownMenuItem(value: days, child: Text('$days')),
                ],
                onChanged: _saving
                    ? null
                    : (days) {
                        if (days != null) _update(intervalDays: days);
                      },
              ),
              const SizedBox(height: Space.m),
              Text(
                'Android may apply scheduled changes later than the selected interval.',
                style: mono(12),
              ),
            ],
          ),
  );
}
