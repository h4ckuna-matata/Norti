import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// >------------------------------------------------------------------- Constants
const _themeKey = 'a11y.theme';
const _textScaleKey = 'a11y.textScale';
const _invertKey = 'a11y.invert';
const _plainProfilesKey = 'a11y.plainProfiles';

/// Accessibility choices of this device: theme, extra text size, color inversion, plain profiles.
class A11ySettings {
  const A11ySettings({
    this.themeMode = ThemeMode.system,
    this.textScale = 1,
    this.invert = false,
    this.plainProfiles = false,
  });

  /// In: saved preferences. Out: settings, defaults where nothing is saved.
  factory A11ySettings.read(SharedPreferences prefs) => A11ySettings(
    themeMode: ThemeMode.values.asNameMap()[prefs.getString(_themeKey)] ?? ThemeMode.system,
    textScale: prefs.getDouble(_textScaleKey) ?? 1,
    invert: prefs.getBool(_invertKey) ?? false,
    plainProfiles: prefs.getBool(_plainProfilesKey) ?? false,
  );

  final ThemeMode themeMode;
  final double textScale; // on top of the system's font size
  final bool invert;
  final bool plainProfiles;
}

/// Holds the settings and saves each change at once.
class A11yNotifier extends Notifier<A11ySettings> {
  A11yNotifier([this._saved = const A11ySettings()]);

  final A11ySettings _saved;

  @override
  A11ySettings build() => _saved;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = A11ySettings(themeMode: mode, textScale: state.textScale, invert: state.invert, plainProfiles: state.plainProfiles);
    await (await SharedPreferences.getInstance()).setString(_themeKey, mode.name);
  }

  Future<void> setTextScale(double scale) async {
    state = A11ySettings(themeMode: state.themeMode, textScale: scale, invert: state.invert, plainProfiles: state.plainProfiles);
    await (await SharedPreferences.getInstance()).setDouble(_textScaleKey, scale);
  }

  Future<void> setInvert(bool invert) async {
    state = A11ySettings(themeMode: state.themeMode, textScale: state.textScale, invert: invert, plainProfiles: state.plainProfiles);
    await (await SharedPreferences.getInstance()).setBool(_invertKey, invert);
  }

  Future<void> setPlainProfiles(bool plain) async {
    state = A11ySettings(themeMode: state.themeMode, textScale: state.textScale, invert: state.invert, plainProfiles: plain);
    await (await SharedPreferences.getInstance()).setBool(_plainProfilesKey, plain);
  }
}

final a11yProvider = NotifierProvider<A11yNotifier, A11ySettings>(A11yNotifier.new);
