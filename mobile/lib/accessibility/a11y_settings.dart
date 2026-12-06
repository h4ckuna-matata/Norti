import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

// >------------------------------------------------------------------- Constants
const _themeKey = 'a11y.theme';
const _textScaleKey = 'a11y.textScale';
const _invertKey = 'a11y.invert';
const _plainProfilesKey = 'a11y.plainProfiles';
const _languageKey = 'a11y.language';

/// Accessibility choices of this device: theme, extra text size, color inversion, plain profiles, language.
class A11ySettings {
  const A11ySettings({
    this.themeMode = ThemeMode.system,
    this.textScale = 1,
    this.invert = false,
    this.plainProfiles = false,
    this.language = 'pl',
  });

  /// In: saved preferences. Out: settings, defaults where nothing is saved.
  factory A11ySettings.read(SharedPreferences prefs) => A11ySettings(
    themeMode: ThemeMode.values.asNameMap()[prefs.getString(_themeKey)] ?? ThemeMode.system,
    textScale: prefs.getDouble(_textScaleKey) ?? 1,
    invert: prefs.getBool(_invertKey) ?? false,
    plainProfiles: prefs.getBool(_plainProfilesKey) ?? false,
    language: prefs.getString(_languageKey) ?? 'pl',
  );

  final ThemeMode themeMode;
  final double textScale; // on top of the system's font size
  final bool invert;
  final bool plainProfiles;
  final String language; // 'pl' or 'en'

  /// In: the fields to change. Out: a copy with them changed.
  A11ySettings copyWith({ThemeMode? themeMode, double? textScale, bool? invert, bool? plainProfiles, String? language}) =>
      A11ySettings(
        themeMode: themeMode ?? this.themeMode,
        textScale: textScale ?? this.textScale,
        invert: invert ?? this.invert,
        plainProfiles: plainProfiles ?? this.plainProfiles,
        language: language ?? this.language,
      );
}

/// Holds the settings and saves each change at once.
class A11yNotifier extends Notifier<A11ySettings> {
  A11yNotifier([this._saved = const A11ySettings()]);

  final A11ySettings _saved;

  @override
  A11ySettings build() => _saved;

  Future<void> setThemeMode(ThemeMode mode) async {
    state = state.copyWith(themeMode: mode);
    await (await SharedPreferences.getInstance()).setString(_themeKey, mode.name);
  }

  Future<void> setTextScale(double scale) async {
    state = state.copyWith(textScale: scale);
    await (await SharedPreferences.getInstance()).setDouble(_textScaleKey, scale);
  }

  Future<void> setInvert(bool invert) async {
    state = state.copyWith(invert: invert);
    await (await SharedPreferences.getInstance()).setBool(_invertKey, invert);
  }

  Future<void> setPlainProfiles(bool plain) async {
    state = state.copyWith(plainProfiles: plain);
    await (await SharedPreferences.getInstance()).setBool(_plainProfilesKey, plain);
  }

  Future<void> setLanguage(String language) async {
    state = state.copyWith(language: language);
    await (await SharedPreferences.getInstance()).setString(_languageKey, language);
  }
}

final a11yProvider = NotifierProvider<A11yNotifier, A11ySettings>(A11yNotifier.new);
