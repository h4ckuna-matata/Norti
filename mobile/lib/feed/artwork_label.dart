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
const headerHeight = 64.0;

/// In: context. Out: footer height, grown with the text size (54 = its three lines at 100%).
double footerHeightOf(BuildContext context) => textHeight(context, 120, 54);

/// Artist name and page dots above the artwork.
class ArtworkHeader extends StatelessWidget {
  const ArtworkHeader({super.key, required this.work, required this.index, required this.count, required this.top, required this.on});

  final ArtworkOut work;
  final int index;
  final int count;
  final double top;
  final OnColor on;

  @override
  Widget build(BuildContext context) => Padding(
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
      Padding(
        padding: const EdgeInsets.only(top: Space.s, right: Space.l),
        child: PageDots(count: count, index: index, color: on.main),
      ),
    ]),
  );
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

/// Size, tags, title and price below the artwork; tap opens the details.
class ArtworkFooter extends ConsumerWidget {
  const ArtworkFooter({super.key, required this.work, required this.on});

  final ArtworkOut work;
  final OnColor on;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tags = tagsLine(work.tags.take(2));
    Future<void> setWallpaper() async {
      final path = work.imageUrl;
      if (path == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('This artwork has no image to set as wallpaper.'),
          ),
        );
        return;
      }

      try {
        await WallpaperService.setCurrent(
          artworkImageUrl(ref.read(baseUrlProvider), path),
        );
        if (context.mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Wallpaper updated.')));
        }
      } on PlatformException catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(error.message ?? 'Could not set wallpaper.'),
            ),
          );
        }
      } on MissingPluginException {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Wallpaper is only available on Android.'),
            ),
          );
        }
      }
    }

    Widget action(IconData icon, String tooltip, VoidCallback? onPressed) =>
        AppIconButton(icon: icon, tooltip: tooltip, onPressed: onPressed, color: on.main);
    return SizedBox(
      height: footerHeightOf(context),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(Space.xl, 10, Space.s, 14),
        child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => showDetailSheet(context, work),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, spacing: 3, children: [
                  Text('${sizeLine(work)}  $tags'.toUpperCase(),
                      style: context.mono(11, color: on.accent).copyWith(letterSpacing: 1), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(titleOf(work), style: context.display(22, weight: 600).copyWith(color: on.main), maxLines: 1, overflow: TextOverflow.ellipsis),
                  Text(priceLine(work), style: context.mono(12, color: on.soft), maxLines: 1, overflow: TextOverflow.ellipsis),
                ]),
              ),
            ),
          ),
          action(Icons.view_in_ar_outlined, 'Zobacz na ścianie',
              work.imageUrl == null ? null : () => openWallView(context, ref.read(dioProvider), work)),
          action(Icons.wallpaper_outlined, 'Ustaw jako tapetę', setWallpaper),
          action(Icons.chat_bubble_outline, 'Napisz do autora', () => context.push(chatAboutWork(work))),
        ]),
      ),
    );
  }
}
