import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../app/app_drawer.dart';
import '../core/api.dart';
import '../core/api/generated/api.dart';
import '../ui/ui.dart';
import '../wall/wall_view.dart';
import '../wallpaper/wallpaper_service.dart';
import 'artwork_format.dart';
import 'detail_sheet.dart';
import 'feed_provider.dart';

// >------------------------------------------------------------------- Constants
const headerHeight = 68.0;

/// In: context. Out: footer height, grown with the text size (70 = its four lines at 100%) and the system nav bar.
double footerHeightOf(BuildContext context) => textHeight(context, 104, 70) + MediaQuery.viewPaddingOf(context).bottom;

/// Artist name on the left; actions and page dots on the right.
class ArtworkHeader extends ConsumerWidget {
  const ArtworkHeader({super.key, required this.work, required this.index, required this.count, required this.top, required this.on});

  final ArtworkOut work;
  final int index;
  final int count;
  final double top;
  final OnColor on;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.l10n;
    Widget action(IconData icon, String tooltip, VoidCallback? onPressed) =>
        AppIconButton(icon: icon, tooltip: tooltip, onPressed: onPressed, color: on.main);
    return Padding(
      padding: EdgeInsets.fromLTRB(Space.xs, top + Space.l, Space.xs, 0),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Transform.translate(
          offset: const Offset(0, -Space.m), // icon's touch area, so the glyph lines up with the name
          child: MenuButton(color: on.main),
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => context.push('/profile/${work.artist.id}'),
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                work.artist.displayName,
                style: context.display(16, weight: 600).copyWith(color: on.main),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              _HandleAndCity(work: work, on: on),
            ]),
          ),
        ),
        Transform.translate(
          offset: const Offset(0, -Space.s), // compact touch area, as for the menu button
          child: Theme(
            data: Theme.of(context).copyWith(visualDensity: VisualDensity.compact),
            child: Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              Row(mainAxisSize: MainAxisSize.min, children: [
                action(Icons.view_in_ar_outlined, t.feedViewOnWall,
                    work.imageUrl == null ? null : () => openWallView(context, ref.read(dioProvider), work)),
                action(Icons.wallpaper_outlined, t.feedSetWallpaper, () => _setWallpaper(context, ref, work)),
                action(Icons.chat_bubble_outline, t.feedMessageArtist, () => context.push(chatAboutWork(work))),
              ]),
              Padding(
                padding: const EdgeInsets.only(right: Space.s),
                child: PageDots(count: count, index: index, color: on.main),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// In: the work. Out: the device wallpaper set to its image, with a snackbar either way.
Future<void> _setWallpaper(BuildContext context, WidgetRef ref, ArtworkOut work) async {
  final t = context.l10n;
  void say(String text) {
    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  final path = work.imageUrl;
  if (path == null) return say(t.feedNoImage);
  try {
    await WallpaperService.setCurrent(artworkImageUrl(ref.read(baseUrlProvider), path));
    say(t.feedWallpaperSet);
  } on PlatformException {
    say(t.feedWallpaperFailed);
  } on MissingPluginException {
    say(t.feedWallpaperAndroidOnly);
  }
}

/// "@handle · ⌖ City" under the artist's name; the city is where the work is.
class _HandleAndCity extends ConsumerWidget {
  const _HandleAndCity({required this.work, required this.on});

  final ArtworkOut work;
  final OnColor on;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final city = ref.watch(cityNameProvider(work.cityId));
    final style = context.mono(11, color: on.soft);
    return Row(children: [
      Flexible(child: Text('@${work.artist.username}', style: style, maxLines: 1, overflow: TextOverflow.ellipsis)),
      if (city != null) ...[
        const SizedBox(width: Space.s),
        Icon(Icons.place_outlined, size: 12, color: on.soft),
        const SizedBox(width: 2),
        Text(city, style: style, maxLines: 1),
      ],
    ]);
  }
}

/// Tags, title and description below the artwork; tap opens the details.
class ArtworkFooter extends StatelessWidget {
  const ArtworkFooter({super.key, required this.work, required this.on});

  final ArtworkOut work;
  final OnColor on;

  @override
  Widget build(BuildContext context) {
    final description = descriptionOf(work);
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => showDetailSheet(context, work),
      child: SizedBox(
        height: footerHeightOf(context),
        child: Padding(
          padding: EdgeInsets.fromLTRB(Space.xl, 10, Space.xl, 14 + MediaQuery.viewPaddingOf(context).bottom),
          child: Column(mainAxisAlignment: MainAxisAlignment.end, crossAxisAlignment: CrossAxisAlignment.start, spacing: 3, children: [
            if (work.tags.isNotEmpty)
              Text(tagsLine(work.tags.take(2)).toUpperCase(),
                  style: context.mono(11, color: on.accent).copyWith(letterSpacing: 1), maxLines: 1, overflow: TextOverflow.ellipsis),
            Text(titleOf(context.l10n, work), style: context.display(22, weight: 600).copyWith(color: on.main), maxLines: 1, overflow: TextOverflow.ellipsis),
            if (description.isNotEmpty)
              Text(description, style: context.display(14).copyWith(color: on.soft), maxLines: 2, overflow: TextOverflow.ellipsis),
          ]),
        ),
      ),
    );
  }
}
