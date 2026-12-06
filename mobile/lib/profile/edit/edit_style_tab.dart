import 'package:material_ui/material_ui.dart';

import '../../core/api/generated/api.dart';
import '../../ui/ui.dart';
import '../profile_shapes.dart';
import '../profile_style.dart';
import 'edit_widgets.dart';
import 'presets.dart';

// >------------------------------------------------------------------- Constants
const _minContrast = 3.0;

String _textureLabel(AppLocalizations t, ProfileThemeTexture texture) => switch (texture) {
  ProfileThemeTexture.none => t.profileTextureNone,
  ProfileThemeTexture.grain => t.profileTextureGrain,
  ProfileThemeTexture.dots => t.profileTextureDots,
  ProfileThemeTexture.grid => t.profileTextureGrid,
};

/// Ready-made looks, font, the three colors and the background texture.
class EditStyleTab extends StatelessWidget {
  const EditStyleTab({super.key, required this.theme, required this.onChanged});

  final ProfileTheme theme;
  final ValueChanged<ProfileTheme> onChanged;

  @override
  Widget build(BuildContext context) {
    final style = ProfileStyle.of(theme);
    final t = context.l10n;
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xl * 2),
      children: [
        EditGroup(
          title: t.profilePresets,
          padChild: false,
          child: ChoiceStrip(
            height: 136,
            children: [
              for (final p in themePresets)
                ChoiceCard(
                  label: presetName(t, p),
                  width: 84,
                  height: 108,
                  selected: usesPreset(theme, p),
                  onTap: () => onChanged(applyPreset(theme, p)),
                  child: _PresetSwatch(preset: p),
                ),
            ],
          ),
        ),
        EditGroup(
          title: t.profileFont,
          padChild: false,
          child: ChoiceStrip(
            height: 104,
            children: [
              for (final MapEntry(key: font, value: f) in profileFonts.entries)
                ChoiceCard(
                  label: f.label,
                  width: 84,
                  selected: theme.font == font,
                  onTap: () => onChanged(theme.copyWith(font: font)),
                  child: ColoredBox(
                    color: style.bg,
                    child: Center(
                      child: Text('Aa', style: ProfileStyle.of(theme.copyWith(font: font)).heading(28)),
                    ),
                  ),
                ),
            ],
          ),
        ),
        EditGroup(
          title: t.profileColors,
          hint: t.profileColorsHint,
          child: Column(
            children: [
              _ColorRow(
                label: t.profileColorBackground,
                hex: theme.bgColor,
                onChanged: (c) => onChanged(theme.copyWith(bgColor: c)),
              ),
              _ColorRow(
                label: t.profileColorText,
                hex: theme.textColor,
                onChanged: (c) => onChanged(theme.copyWith(textColor: c)),
              ),
              _ColorRow(
                label: t.profileColorAccent,
                hex: theme.accentColor,
                onChanged: (c) => onChanged(theme.copyWith(accentColor: c)),
              ),
              if (contrastRatio(style.bg, style.text) < _minContrast)
                _ContrastWarning(onFix: () => onChanged(_fixText(theme))),
            ],
          ),
        ),
        EditGroup(
          title: t.profileTexture,
          padChild: false,
          child: ChoiceStrip(
            height: 100,
            children: [
              for (final texture in ProfileThemeTexture.values)
                ChoiceCard(
                  label: _textureLabel(t, texture),
                  selected: theme.texture == texture,
                  onTap: () => onChanged(theme.copyWith(texture: texture)),
                  child: CustomPaint(
                    painter: TexturePainter(texture, style.text.withValues(alpha: 0.35)),
                    child: ColoredBox(color: style.bg.withValues(alpha: 0.6)),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Text switched to near-black or near-white, whichever reads better on the background.
ProfileTheme _fixText(ProfileTheme theme) {
  final bg = hexColor(theme.bgColor);
  final dark = contrastRatio(bg, OnPhoto.dark) >= contrastRatio(bg, OnPhoto.light);
  return theme.copyWith(textColor: dark ? '#121212' : '#F4F2EC');
}

class _PresetSwatch extends StatelessWidget {
  const _PresetSwatch({required this.preset});

  final ThemePreset preset;

  @override
  Widget build(BuildContext context) {
    final style = ProfileStyle.of(
      ProfileTheme(
        font: preset.font,
        bgColor: preset.bg,
        textColor: preset.text,
        accentColor: preset.accent,
        texture: preset.texture,
      ),
    );
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(color: style.bg),
        CustomPaint(painter: TexturePainter(preset.texture, style.text.withValues(alpha: 0.12))),
        Padding(
          padding: const EdgeInsets.all(Space.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // A picture of the font, not text to read: it keeps its size inside the fixed swatch.
              Text('Aa', style: style.heading(26, weight: 700), textScaler: TextScaler.noScaling),
              const Spacer(),
              Container(
                height: 6,
                width: 34,
                decoration: BoxDecoration(color: style.accent, borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(height: 4),
              Container(height: 3, width: 48, color: style.text.withValues(alpha: 0.3)),
              const SizedBox(height: 3),
              Container(height: 3, width: 28, color: style.text.withValues(alpha: 0.3)),
            ],
          ),
        ),
      ],
    );
  }
}

class _ColorRow extends StatelessWidget {
  const _ColorRow({required this.label, required this.hex, required this.onChanged});

  final String label;
  final String hex;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: () => showColorPicker(
      context,
      title: context.l10n.profileColorPickerTitle(label.toLowerCase()),
      initial: hexColor(hex),
      onChanged: (c) => onChanged(colorHex(c)),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.s),
      child: Row(
        spacing: Space.m,
        children: [
          AnimatedContainer(
            duration: Motion.fade,
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: hexColor(hex),
              shape: BoxShape.circle,
              border: Border.all(color: context.colors.ink.withValues(alpha: 0.15)),
            ),
          ),
          Expanded(child: Text(label, style: context.display(16, weight: 500))),
          Text(hex, style: context.mono(13)),
          Icon(Icons.chevron_right, color: context.colors.inkSoft),
        ],
      ),
    ),
  );
}

class _ContrastWarning extends StatelessWidget {
  const _ContrastWarning({required this.onFix});

  final VoidCallback onFix;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(top: Space.s),
    padding: const EdgeInsets.all(Space.m),
    decoration: BoxDecoration(color: context.colors.warning, borderRadius: BorderRadius.circular(10)),
    child: Row(
      spacing: Space.m,
      children: [
        Icon(Icons.visibility_outlined, size: 20, color: context.colors.onWarning),
        Expanded(
          child: Text(context.l10n.profileContrastWarning, style: context.mono(12, color: context.colors.ink)),
        ),
        TextButton(
          onPressed: onFix,
          child: Text(context.l10n.profileContrastFix, style: context.display(14, weight: 600).copyWith(color: context.colors.accent)),
        ),
      ],
    ),
  );
}
