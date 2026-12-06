import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/generated/api.dart';
import '../../ui/ui.dart';
import '../profile_provider.dart';
import '../profile_shapes.dart';
import '../profile_style.dart';
import 'edit_widgets.dart';

// >------------------------------------------------------------------- Constants
const _avatarLabels = {
  ProfileThemeAvatarShape.circle: 'Koło',
  ProfileThemeAvatarShape.rounded: 'Miękki',
  ProfileThemeAvatarShape.square: 'Kwadrat',
  ProfileThemeAvatarShape.arch: 'Łuk',
  ProfileThemeAvatarShape.hexagon: 'Plaster',
  ProfileThemeAvatarShape.blob: 'Kleks',
};
const _artworkLabels = {
  ProfileThemeArtworkShape.sharp: 'Ostre rogi',
  ProfileThemeArtworkShape.rounded: 'Zaokrąglone',
  ProfileThemeArtworkShape.arch: 'Okno (łuk)',
};

/// Shape of the avatar and of the artwork tiles, each shown on the artist's own pictures.
class EditShapesTab extends ConsumerWidget {
  const EditShapesTab({super.key, required this.profile, required this.sample, required this.onChanged});

  final ProfileOut profile;
  final ArtworkOut? sample;
  final ValueChanged<ProfileTheme> onChanged;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = profile.theme;
    final style = ProfileStyle.of(theme);
    final avatar = ref.watch(mediaImageProvider(profile.avatarUrl));
    final work = ref.watch(mediaImageProvider(sample?.thumbnailUrl ?? sample?.imageUrl));
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xl * 2),
      children: [
        EditGroup(
          title: 'Zdjęcie profilowe',
          child: Wrap(
            spacing: Space.m,
            runSpacing: Space.m,
            children: [
              for (final MapEntry(key: shape, value: label) in _avatarLabels.entries)
                ChoiceCard(
                  label: label,
                  selected: theme.avatarShape == shape,
                  onTap: () => onChanged(theme.copyWith(avatarShape: shape)),
                  child: _Shaped(path: (s) => avatarPath(shape, s), image: avatar, color: style.accent),
                ),
            ],
          ),
        ),
        EditGroup(
          title: 'Kształt prac',
          hint: 'Obowiązuje w galerii, wyróżnionych i na sprzedaż.',
          child: Wrap(
            spacing: Space.m,
            runSpacing: Space.m,
            children: [
              for (final MapEntry(key: shape, value: label) in _artworkLabels.entries)
                ChoiceCard(
                  label: label,
                  width: 96,
                  height: 120,
                  selected: theme.artworkShape == shape,
                  onTap: () => onChanged(theme.copyWith(artworkShape: shape)),
                  child: _Shaped(
                    path: (s) => artworkPath(shape, s),
                    image: work,
                    color: style.text.withValues(alpha: 0.3),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Shaped extends StatelessWidget {
  const _Shaped({required this.path, required this.image, required this.color});

  final Path Function(Size size) path;
  final ImageProvider? image;
  final Color color;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(Space.s),
    child: PathClip(
      path: path,
      child: image == null
          ? ColoredBox(color: color, child: const SizedBox.expand())
          : Image(image: image!, fit: BoxFit.cover, width: double.infinity, height: double.infinity),
    ),
  );
}
