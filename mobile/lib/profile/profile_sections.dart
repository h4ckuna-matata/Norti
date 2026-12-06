import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../feed/artwork_format.dart';
import '../ui/ui.dart';
import 'artwork_tile.dart';
import 'profile_gallery.dart';
import 'profile_provider.dart';
import 'profile_style.dart';

// >------------------------------------------------------------------- Constants
const _pinnedHeight = 340.0;
const _forSaleSide = 170.0;

/// In: the texts and a section. Out: the section's name.
String sectionLabel(AppLocalizations t, ProfileThemeSectionsItem section) => switch (section) {
  ProfileThemeSectionsItem.bio => t.profileSectionBio,
  ProfileThemeSectionsItem.pinned => t.profileSectionPinned,
  ProfileThemeSectionsItem.gallery => t.profileSectionGallery,
  ProfileThemeSectionsItem.forSale => t.profileSectionForSale,
  ProfileThemeSectionsItem.links => t.profileSectionLinks,
};

/// One section of the profile body, or null when it has nothing to show.
Widget? profileSection(
  ProfileThemeSectionsItem section,
  ProfileOut profile,
  List<ArtworkOut> works,
  ProfileStyle style,
) {
  final body = switch (section) {
    ProfileThemeSectionsItem.bio => filled(profile.bio) == null ? null : _Bio(text: profile.bio!.trim(), style: style),
    ProfileThemeSectionsItem.pinned => _nonEmpty(pinnedOf(works), (w) => _Pinned(works: w, style: style)),
    ProfileThemeSectionsItem.gallery => _nonEmpty(works, (w) => ProfileGallery(works: w, style: style)),
    ProfileThemeSectionsItem.forSale => _nonEmpty(forSaleOf(works), (w) => _ForSale(works: w, style: style)),
    ProfileThemeSectionsItem.links => _nonEmpty(profile.links, (l) => _Links(links: l, style: style)),
  };
  if (body == null) return null;
  final count = switch (section) {
    ProfileThemeSectionsItem.gallery => works.length,
    ProfileThemeSectionsItem.forSale => forSaleOf(works).length,
    _ => null,
  };
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      _SectionTitle(section: section, count: count, style: style),
      body,
    ],
  );
}

Widget? _nonEmpty<T>(List<T> items, Widget Function(List<T>) build) => items.isEmpty ? null : build(items);

/// "GALERIA ——————— 24"
class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.section, required this.count, required this.style});

  final ProfileThemeSectionsItem section;
  final int? count;
  final ProfileStyle style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(Space.xl, Space.xl * 2, Space.xl, Space.l),
    child: Row(
      spacing: Space.m,
      children: [
        Text(
          sectionLabel(context.l10n, section).toUpperCase(),
          style: style.label(11, color: style.text).copyWith(letterSpacing: 2.4),
        ),
        Expanded(child: Container(height: 1, color: style.line)),
        if (count != null) Text('$count', style: style.label(11, color: style.accent)),
      ],
    ),
  );
}

class _Bio extends StatelessWidget {
  const _Bio({required this.text, required this.style});

  final String text;
  final ProfileStyle style;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: Space.xl),
    child: Text(text, style: style.body(17)),
  );
}

/// Large cards with an index number, the artist's chosen best works.
class _Pinned extends StatelessWidget {
  const _Pinned({required this.works, required this.style});

  final List<ArtworkOut> works;
  final ProfileStyle style;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _pinnedHeight,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Space.xl),
      itemCount: works.length,
      separatorBuilder: (_, _) => const SizedBox(width: Space.l),
      itemBuilder: (_, i) {
        final work = works[i];
        final width = (_pinnedHeight - 52) * aspectOf(work).clamp(0.6, 1.4);
        return SizedBox(
          width: width,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.s,
            children: [
              Expanded(
                child: ArtworkTile(work: work, style: style, heroScope: 'pinned', index: i, full: true),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                spacing: Space.s,
                children: [
                  Text((i + 1).toString().padLeft(2, '0'), style: style.heading(22, weight: 700, color: style.accent)),
                  Expanded(
                    child: Text(titleOf(context.l10n, work), style: style.body(14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _ForSale extends StatelessWidget {
  const _ForSale({required this.works, required this.style});

  final List<ArtworkOut> works;
  final ProfileStyle style;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: textHeight(context, _forSaleSide + 56, 37), // 37 = two title lines of body(13)
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Space.xl),
      itemCount: works.length,
      separatorBuilder: (_, _) => const SizedBox(width: Space.m),
      itemBuilder: (_, i) => SizedBox(
        width: _forSaleSide,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.s,
          children: [
            SizedBox.square(
              dimension: _forSaleSide,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ArtworkTile(work: works[i], style: style, heroScope: 'sale', index: i),
                  ),
                  Positioned(
                    top: Space.s,
                    right: Space.s,
                    child: _PriceTag(work: works[i], style: style),
                  ),
                ],
              ),
            ),
            Text(titleOf(context.l10n, works[i]), style: style.body(13), maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    ),
  );
}

class _PriceTag extends StatelessWidget {
  const _PriceTag({required this.work, required this.style});

  final ArtworkOut work;
  final ProfileStyle style;

  @override
  Widget build(BuildContext context) {
    final reserved = work.status == ArtworkStatus.reserved;
    return DecoratedBox(
      decoration: BoxDecoration(color: reserved ? style.bg : style.accent, borderRadius: BorderRadius.circular(100)),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        child: Text(
          reserved ? context.l10n.profileReserved : context.l10n.profilePrice('${work.price}'),
          style: style.label(11, color: reserved ? style.text : style.onAccent),
        ),
      ),
    );
  }
}

/// Links as rows; a tap copies the address (the app has no browser launcher).
class _Links extends StatelessWidget {
  const _Links({required this.links, required this.style});

  final List<String> links;
  final ProfileStyle style;

  void _copy(BuildContext context, String link) {
    Clipboard.setData(ClipboardData(text: link));
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.l10n.profileLinkCopied(link))));
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      for (final link in links)
        InkWell(
          onTap: () => _copy(context, link),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: Space.xl, vertical: Space.l),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: style.line)),
            ),
            child: Row(
              spacing: Space.m,
              children: [
                Icon(Icons.north_east, size: 18, color: style.accent),
                Expanded(
                  child: Text(
                    link.replaceFirst(RegExp(r'^https?://(www\.)?'), ''),
                    style: style.body(16),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Icon(Icons.copy, size: 16, color: style.soft),
              ],
            ),
          ),
        ),
    ],
  );
}
