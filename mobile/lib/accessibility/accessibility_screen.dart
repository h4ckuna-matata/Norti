import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'a11y_settings.dart';

/// Language, theme, text size, color inversion and plain profiles; each change is saved at once.
class AccessibilityScreen extends ConsumerWidget {
  const AccessibilityScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(a11yProvider);
    final a11y = ref.read(a11yProvider.notifier);
    final t = context.l10n;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: Space.xl),
          children: [
            Row(
              children: [
                AppIconButton(
                  icon: Icons.arrow_back,
                  tooltip: t.commonBack,
                  onPressed: () => context.pop(),
                  color: context.colors.ink,
                ),
                Expanded(child: Text(t.a11yTitle, style: context.display(24, weight: 600))),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: Space.l),
                  _label(context, t.a11yLanguage),
                  _language(s.language, a11y.setLanguage),
                  const SizedBox(height: Space.xl),
                  _label(context, t.a11yTheme),
                  _theme(t, s.themeMode, a11y.setThemeMode),
                  const SizedBox(height: Space.xl),
                  _label(context, t.a11yTextSize),
                  _textSize(context, s.textScale, a11y.setTextScale),
                  const SizedBox(height: Space.l),
                  _switch(context, t.a11yInvert, t.a11yInvertHint, s.invert, a11y.setInvert),
                  _switch(
                    context,
                    t.a11yPlainProfiles,
                    t.a11yPlainProfilesHint,
                    s.plainProfiles,
                    a11y.setPlainProfiles,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.only(bottom: Space.s),
    child: Text(text, style: context.display(16, weight: 600)),
  );

  // Language names stay in their own language, so each is findable whatever is chosen.
  Widget _language(String language, ValueChanged<String> onChanged) => SegmentedButton<String>(
    showSelectedIcon: false,
    segments: const [
      ButtonSegment(value: 'pl', label: Text('Polski')),
      ButtonSegment(value: 'en', label: Text('English')),
    ],
    selected: {language},
    onSelectionChanged: (selected) => onChanged(selected.first),
  );

  Widget _theme(AppLocalizations t, ThemeMode mode, ValueChanged<ThemeMode> onChanged) => SegmentedButton<ThemeMode>(
    showSelectedIcon: false,
    segments: [
      ButtonSegment(value: ThemeMode.system, label: Text(t.a11yThemeSystem)),
      ButtonSegment(value: ThemeMode.light, label: Text(t.a11yThemeLight)),
      ButtonSegment(value: ThemeMode.dark, label: Text(t.a11yThemeDark)),
    ],
    selected: {mode},
    onSelectionChanged: (selected) => onChanged(selected.first),
  );

  Widget _textSize(BuildContext context, double scale, ValueChanged<double> onChanged) {
    final percent = '${(scale * 100).round()}%';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Slider(
          value: scale,
          min: 1,
          max: 2,
          divisions: 4,
          label: percent,
          activeColor: context.colors.accent,
          onChanged: onChanged,
        ),
        Text(
          context.l10n.a11yPreview(percent),
          style: context.display(16),
        ),
      ],
    );
  }

  Widget _switch(BuildContext context, String title, String subtitle, bool value, ValueChanged<bool> onChanged) =>
      SwitchListTile(
        contentPadding: EdgeInsets.zero,
        value: value,
        activeTrackColor: context.colors.accent,
        onChanged: onChanged,
        title: Text(title, style: context.display(16, weight: 500)),
        subtitle: Text(subtitle, style: context.mono(11)),
      );
}
