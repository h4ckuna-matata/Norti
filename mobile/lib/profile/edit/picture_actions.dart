import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api.dart';
import '../../core/api/generated/api.dart';
import '../../ui/ui.dart';
import 'edit_gallery_tab.dart';

// >------------------------------------------------------------------- Constants
const _maxPickPx = 2400.0;

enum _Source { phone, artwork, remove }

typedef OnPictureSaved = void Function(ProfileOut fromServer);

/// Options sheet for the avatar: phone gallery or remove.
Future<void> changeAvatar(
  BuildContext context,
  WidgetRef ref,
  ProfileOut profile, {
  required OnPictureSaved onSaved,
  required ValueChanged<String> onError,
}) async {
  final t = context.l10n;
  final source = await _askSource(context, t.profileAvatar, hasPicture: profile.avatarUrl != null);
  if (source == null) return;
  final api = ref.read(apiProvider).profiles;
  await _run(t, onSaved, onError, () async {
    if (source == _Source.remove) return api.deleteAvatar(profileId: profile.id);
    final file = await _pick();
    return file == null ? null : api.uploadAvatar(profileId: profile.id, file: file);
  });
}

/// Options sheet for the banner: phone gallery, one of the artist's works or remove.
Future<void> changeBanner(
  BuildContext context,
  WidgetRef ref,
  ProfileOut profile, {
  required List<ArtworkOut> works,
  required OnPictureSaved onSaved,
  required ValueChanged<String> onError,
}) async {
  final t = context.l10n;
  final withImages = works.where((w) => w.imageUrl != null).toList();
  final source = await _askSource(
    context,
    t.profileBanner,
    hasPicture: profile.bannerUrl != null,
    canUseWork: withImages.isNotEmpty,
  );
  if (source == null || !context.mounted) return;
  final api = ref.read(apiProvider).profiles;
  if (source == _Source.artwork) {
    final ids = await pickWorks(context, works: withImages, initial: const [], title: t.profileBannerPickWork, max: 1);
    if (ids == null || ids.isEmpty) return;
    return _run(t, onSaved, onError, () => api.setBannerFromArtwork(profileId: profile.id, artworkId: ids.first));
  }
  await _run(t, onSaved, onError, () async {
    if (source == _Source.remove) return api.deleteBanner(profileId: profile.id);
    final file = await _pick();
    return file == null ? null : api.uploadBanner(profileId: profile.id, file: file);
  });
}

Future<void> _run(
  AppLocalizations t,
  OnPictureSaved onSaved,
  ValueChanged<String> onError,
  Future<ProfileOut?> Function() action,
) async {
  try {
    final result = await action();
    if (result != null) onSaved(result);
  } on DioException catch (e) {
    onError(switch (e.response?.statusCode) {
      400 => t.profilePictureWrongType,
      413 => t.profilePictureTooBig,
      _ => t.profilePictureUploadError,
    });
  }
}

Future<MultipartFile?> _pick() async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
    maxWidth: _maxPickPx,
    maxHeight: _maxPickPx,
  );
  return picked == null ? null : MultipartFile.fromFile(picked.path, filename: picked.name);
}

Future<_Source?> _askSource(BuildContext context, String title, {required bool hasPicture, bool canUseWork = false}) =>
    showAppSheet<_Source>(
      context,
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.l, Space.xl, Space.s),
            child: Text(title, style: context.display(20, weight: 600)),
          ),
          _option(context, Icons.photo_library_outlined, context.l10n.profilePictureFromPhone, _Source.phone),
          if (canUseWork) _option(context, Icons.brush_outlined, context.l10n.profilePictureFromWork, _Source.artwork),
          if (hasPicture) _option(context, Icons.delete_outline, context.l10n.commonDelete, _Source.remove),
          const SizedBox(height: Space.s),
        ],
      ),
    );

Widget _option(BuildContext context, IconData icon, String label, _Source source) => ListTile(
  contentPadding: const EdgeInsets.symmetric(horizontal: Space.xl),
  leading: Icon(icon, color: context.colors.ink),
  title: Text(label, style: context.display(16, weight: 500)),
  onTap: () => Navigator.pop(context, source),
);
