import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/api/generated/api.dart';
import '../../ui/ui.dart';
import '../profile_provider.dart';
import 'edit_widgets.dart';

// >------------------------------------------------------------------- Constants
const maxPinned = 6;
const _layoutIcons = {
  ProfileThemeGalleryLayout.grid: Icons.grid_view_rounded,
  ProfileThemeGalleryLayout.masonry: Icons.dashboard_rounded,
  ProfileThemeGalleryLayout.column: Icons.view_agenda_rounded,
  ProfileThemeGalleryLayout.strip: Icons.view_carousel_rounded,
};

String _layoutLabel(AppLocalizations t, ProfileThemeGalleryLayout layout) => switch (layout) {
  ProfileThemeGalleryLayout.grid => t.profileLayoutGrid,
  ProfileThemeGalleryLayout.masonry => t.profileLayoutMasonry,
  ProfileThemeGalleryLayout.column => t.profileLayoutColumn,
  ProfileThemeGalleryLayout.strip => t.profileLayoutStrip,
};

/// Gallery layout, columns, spacing and the pinned works.
class EditGalleryTab extends ConsumerWidget {
  const EditGalleryTab({
    super.key,
    required this.theme,
    required this.works,
    required this.onChanged,
    required this.onEditPinned,
  });

  final ProfileTheme theme;
  final List<ArtworkOut> works;
  final ValueChanged<ProfileTheme> onChanged;
  final VoidCallback onEditPinned;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pinned = pinnedOf(works);
    final hasColumns =
        theme.galleryLayout == ProfileThemeGalleryLayout.grid ||
        theme.galleryLayout == ProfileThemeGalleryLayout.masonry;
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xl * 2),
      children: [
        EditGroup(
          title: context.l10n.profilePinnedWorks,
          hint: context.l10n.profilePinnedHint(maxPinned),
          child: Row(
            children: [
              Expanded(
                child: SizedBox(
                  height: 64,
                  child: pinned.isEmpty
                      ? Align(
                          alignment: Alignment.centerLeft,
                          child: Text(context.l10n.profilePinnedEmpty, style: context.mono(12)),
                        )
                      : ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final w in pinned)
                              Padding(
                                padding: const EdgeInsets.only(right: Space.s),
                                child: _Thumb(work: w, size: 64),
                              ),
                          ],
                        ),
                ),
              ),
              const SizedBox(width: Space.m),
              OutlinedButton.icon(
                onPressed: works.isEmpty ? null : onEditPinned,
                icon: const Icon(Icons.push_pin_outlined, size: 18),
                label: Text(context.l10n.profilePinnedChoose, style: context.display(14, weight: 600)),
              ),
            ],
          ),
        ),
        EditGroup(
          title: context.l10n.profileGalleryLayout,
          child: Wrap(
            spacing: Space.m,
            runSpacing: Space.m,
            children: [
              for (final MapEntry(key: layout, value: icon) in _layoutIcons.entries)
                ChoiceCard(
                  label: _layoutLabel(context.l10n, layout),
                  selected: theme.galleryLayout == layout,
                  onTap: () => onChanged(theme.copyWith(galleryLayout: layout)),
                  child: Icon(icon, size: 34, color: theme.galleryLayout == layout ? context.colors.accent : context.colors.inkSoft),
                ),
            ],
          ),
        ),
        AnimatedSize(
          duration: Motion.fade,
          child: hasColumns
              ? EditGroup(
                  title: context.l10n.profileGalleryColumns,
                  child: SegmentedButton<int>(
                    showSelectedIcon: false,
                    segments: [
                      for (final n in [2, 3, 4])
                        ButtonSegment(
                          value: n,
                          label: Text('$n', style: context.display(15, weight: 600)),
                        ),
                    ],
                    selected: {theme.galleryColumns},
                    onSelectionChanged: (s) => onChanged(theme.copyWith(galleryColumns: s.first)),
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
        EditGroup(
          title: context.l10n.profileGalleryGap,
          child: Row(
            children: [
              Expanded(
                child: Slider(
                  value: theme.galleryGap.toDouble(),
                  max: 16,
                  divisions: 8,
                  activeColor: context.colors.accent,
                  onChanged: (v) => onChanged(theme.copyWith(galleryGap: v.round())),
                ),
              ),
              SizedBox(width: 40, child: Text('${theme.galleryGap} px', style: context.mono(12))),
            ],
          ),
        ),
      ],
    );
  }
}

class _Thumb extends ConsumerWidget {
  const _Thumb({required this.work, required this.size});

  final ArtworkOut work;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final image = ref.watch(mediaImageProvider(work.thumbnailUrl ?? work.imageUrl));
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: SizedBox.square(
        dimension: size,
        child: image == null ? const ColoredBox(color: Color(0x14000000)) : Image(image: image, fit: BoxFit.cover),
      ),
    );
  }
}

/// Sheet to pick up to [maxPinned] works in order; returns the ids, or null when dismissed.
Future<List<String>?> pickWorks(
  BuildContext context, {
  required List<ArtworkOut> works,
  required List<String> initial,
  required String title,
  int max = maxPinned,
}) => showAppSheet<List<String>>(context, _WorkPicker(works: works, initial: initial, title: title, max: max));

class _WorkPicker extends StatefulWidget {
  const _WorkPicker({required this.works, required this.initial, required this.title, required this.max});

  final List<ArtworkOut> works;
  final List<String> initial;
  final String title;
  final int max;

  @override
  State<_WorkPicker> createState() => _WorkPickerState();
}

class _WorkPickerState extends State<_WorkPicker> {
  late final _picked = [...widget.initial];

  void _toggle(String id) => setState(() {
    if (!_picked.remove(id)) {
      if (widget.max == 1) _picked.clear();
      if (_picked.length < widget.max) _picked.add(id);
    }
  });

  @override
  Widget build(BuildContext context) => SizedBox(
    height: MediaQuery.sizeOf(context).height * 0.7,
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(Space.xl, Space.l, Space.l, Space.s),
          child: Row(
            children: [
              Expanded(child: Text(widget.title, style: context.display(20, weight: 600))),
              if (widget.max > 1) Text('${_picked.length}/${widget.max}', style: context.mono(13)),
              const SizedBox(width: Space.m),
              FilledButton(onPressed: () => Navigator.pop(context, _picked), child: Text(context.l10n.commonDone)),
            ],
          ),
        ),
        Expanded(
          child: GridView.count(
            crossAxisCount: 3,
            padding: const EdgeInsets.all(Space.l),
            mainAxisSpacing: Space.s,
            crossAxisSpacing: Space.s,
            children: [
              for (final w in widget.works)
                GestureDetector(
                  onTap: () => _toggle(w.id),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _Thumb(work: w, size: double.infinity),
                      if (_picked.contains(w.id)) ...[
                        DecoratedBox(
                          decoration: BoxDecoration(
                            border: Border.all(color: context.colors.accent, width: 3),
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        Positioned(
                          top: 6,
                          left: 6,
                          child: CircleAvatar(
                            radius: 12,
                            backgroundColor: context.colors.accent,
                            child: widget.max == 1
                                ? Icon(Icons.check, size: 14, color: context.colors.paper)
                                : Text('${_picked.indexOf(w.id) + 1}', style: context.mono(12, color: context.colors.paper)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
