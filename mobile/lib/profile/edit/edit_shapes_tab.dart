import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/generated/api.dart';
import '../../ui/ui.dart';
import '../profile_provider.dart';
import '../profile_shapes.dart';
import '../profile_style.dart';
import 'edit_widgets.dart';

// >------------------------------------------------------------------- Constants
const _avatarShapes = [
  ProfileThemeAvatarShape.circle,
  ProfileThemeAvatarShape.rounded,
  ProfileThemeAvatarShape.square,
  ProfileThemeAvatarShape.arch,
  ProfileThemeAvatarShape.hexagon,
  ProfileThemeAvatarShape.blob,
];

String _avatarLabel(AppLocalizations t, ProfileThemeAvatarShape shape) => switch (shape) {
  ProfileThemeAvatarShape.circle => t.profileAvatarCircle,
  ProfileThemeAvatarShape.rounded => t.profileAvatarRounded,
  ProfileThemeAvatarShape.square => t.profileAvatarSquare,
  ProfileThemeAvatarShape.arch => t.profileAvatarArch,
  ProfileThemeAvatarShape.hexagon => t.profileAvatarHexagon,
  ProfileThemeAvatarShape.blob => t.profileAvatarBlob,
};

String _artworkLabel(AppLocalizations t, ProfileThemeArtworkShape shape) => switch (shape) {
  ProfileThemeArtworkShape.sharp => t.profileArtworkSharp,
  ProfileThemeArtworkShape.rounded => t.profileArtworkRounded,
  ProfileThemeArtworkShape.arch => t.profileArtworkArch,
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
          title: context.l10n.profileAvatar,
          child: Wrap(
            spacing: Space.m,
            runSpacing: Space.m,
            children: [
              for (final shape in _avatarShapes)
                ChoiceCard(
                  label: _avatarLabel(context.l10n, shape),
                  selected: theme.avatarShape == shape,
                  onTap: () => onChanged(theme.copyWith(avatarShape: shape)),
                  child: _Shaped(path: (s) => avatarPath(shape, s), image: avatar, color: style.accent),
                ),
            ],
          ),
        ),
        EditGroup(
          title: context.l10n.profileArtworkShape,
          hint: context.l10n.profileArtworkShapeHint,
          child: Wrap(
            spacing: Space.m,
            runSpacing: Space.m,
            children: [
              for (final shape in ProfileThemeArtworkShape.values)
                ChoiceCard(
                  label: _artworkLabel(context.l10n, shape),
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
