import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../feed/artwork_format.dart';
import '../ui/ui.dart';
import 'artwork_tile.dart';
import 'profile_style.dart';

// >------------------------------------------------------------------- Constants
const _stripHeight = 300.0;
const _sidePadding = Space.l;

/// The artist's works in the layout the theme asks for.
class ProfileGallery extends StatelessWidget {
  const ProfileGallery({super.key, required this.works, required this.style});

  final List<ArtworkOut> works;
  final ProfileStyle style;

  @override
  Widget build(BuildContext context) {
    final theme = style.theme;
    final gap = theme.galleryGap.toDouble();
    return switch (theme.galleryLayout) {
      ProfileThemeGalleryLayout.grid => _Grid(works: works, style: style, columns: theme.galleryColumns, gap: gap),
      ProfileThemeGalleryLayout.masonry => _Masonry(
        works: works,
        style: style,
        columns: theme.galleryColumns,
        gap: gap,
      ),
      ProfileThemeGalleryLayout.column => _Column(works: works, style: style, gap: gap),
      ProfileThemeGalleryLayout.strip => _Strip(works: works, style: style, gap: gap),
    };
  }
}

ArtworkTile _tile(ArtworkOut work, ProfileStyle style, int index, {bool full = false}) =>
    ArtworkTile(work: work, style: style, heroScope: 'gallery', index: index, full: full);

class _Grid extends StatelessWidget {
  const _Grid({required this.works, required this.style, required this.columns, required this.gap});

  final List<ArtworkOut> works;
  final ProfileStyle style;
  final int columns;
  final double gap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
    child: LayoutBuilder(
      builder: (context, box) {
        final side = (box.maxWidth - gap * (columns - 1)) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final (i, work) in works.indexed) SizedBox.square(dimension: side, child: _tile(work, style, i)),
          ],
        );
      },
    ),
  );
}

/// Works dealt into columns, each next one to the shortest column, at their own proportions.
class _Masonry extends StatelessWidget {
  const _Masonry({required this.works, required this.style, required this.columns, required this.gap});

  final List<ArtworkOut> works;
  final ProfileStyle style;
  final int columns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final lanes = List.generate(columns, (_) => <(int, ArtworkOut)>[]);
    final heights = List.filled(columns, 0.0);
    for (final (i, work) in works.indexed) {
      final lane = heights.indexOf(heights.reduce((a, b) => a < b ? a : b));
      lanes[lane].add((i, work));
      heights[lane] += 1 / aspectOf(work);
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: gap,
        children: [
          for (final lane in lanes)
            Expanded(
              child: Column(
                spacing: gap,
                children: [
                  for (final (i, work) in lane) AspectRatio(aspectRatio: aspectOf(work), child: _tile(work, style, i)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// One work per row, full width, with its title and price like a catalogue.
class _Column extends StatelessWidget {
  const _Column({required this.works, required this.style, required this.gap});

  final List<ArtworkOut> works;
  final ProfileStyle style;
  final double gap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
    child: Column(
      spacing: gap + Space.xl,
      children: [
        for (final (i, work) in works.indexed)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: Space.s,
            children: [
              AspectRatio(aspectRatio: aspectOf(work), child: _tile(work, style, i, full: true)),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(child: Text(titleOf(context.l10n, work), style: style.heading(18), maxLines: 2)),
                  Text(priceLine(context.l10n, work), style: style.label(11)),
                ],
              ),
            ],
          ),
      ],
    ),
  );
}

/// A horizontal film strip of tall works.
class _Strip extends StatelessWidget {
  const _Strip({required this.works, required this.style, required this.gap});

  final List<ArtworkOut> works;
  final ProfileStyle style;
  final double gap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: _stripHeight,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: _sidePadding),
      itemCount: works.length,
      separatorBuilder: (_, _) => SizedBox(width: gap),
      itemBuilder: (_, i) =>
          SizedBox(width: _stripHeight * aspectOf(works[i]).clamp(0.5, 1.8), child: _tile(works[i], style, i)),
    ),
  );
}
