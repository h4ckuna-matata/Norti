import 'package:material_ui/material_ui.dart';

import '../../core/api/generated/api.dart';
import '../../ui/ui.dart';
import '../profile_sections.dart';
import 'edit_widgets.dart';

// >------------------------------------------------------------------- Constants
const _icons = {
  ProfileThemeSectionsItem.bio: Icons.notes_rounded,
  ProfileThemeSectionsItem.pinned: Icons.push_pin_outlined,
  ProfileThemeSectionsItem.gallery: Icons.photo_library_outlined,
  ProfileThemeSectionsItem.forSale: Icons.sell_outlined,
  ProfileThemeSectionsItem.links: Icons.link_rounded,
};

/// Order of the profile's sections (drag) and which ones show (switch).
class EditSectionsTab extends StatelessWidget {
  const EditSectionsTab({super.key, required this.theme, required this.onChanged});

  final ProfileTheme theme;
  final ValueChanged<ProfileTheme> onChanged;

  /// Shown sections in their order, then the hidden ones.
  List<ProfileThemeSectionsItem> get _order => [
    ...theme.sections,
    ...ProfileThemeSectionsItem.values.where((s) => !theme.sections.contains(s)),
  ];

  void _reorder(int from, int to) {
    final order = _order;
    order.insert(to, order.removeAt(from));
    onChanged(theme.copyWith(sections: order.where(theme.sections.contains).toList()));
  }

  void _toggle(ProfileThemeSectionsItem section, bool on) {
    final shown = {...theme.sections};
    on ? shown.add(section) : shown.remove(section);
    onChanged(theme.copyWith(sections: _order.where(shown.contains).toList()));
  }

  @override
  Widget build(BuildContext context) {
    final order = _order;
    return ListView(
      padding: const EdgeInsets.only(bottom: Space.xl * 2),
      children: [
        EditGroup(
          title: 'Kolejność sekcji',
          hint: 'Przytrzymaj i przeciągnij. Wyłączone sekcje znikają z profilu.',
          padChild: false,
          child: ReorderableListView(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            buildDefaultDragHandles: false,
            onReorderItem: _reorder,
            children: [
              for (final (i, section) in order.indexed)
                ReorderableDelayedDragStartListener(
                  key: ValueKey(section),
                  index: i,
                  child: _SectionRow(
                    section: section,
                    index: i,
                    shown: theme.sections.contains(section),
                    onToggle: (on) => _toggle(section, on),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SectionRow extends StatelessWidget {
  const _SectionRow({required this.section, required this.index, required this.shown, required this.onToggle});

  final ProfileThemeSectionsItem section;
  final int index;
  final bool shown;
  final ValueChanged<bool> onToggle;

  @override
  Widget build(BuildContext context) => Material(
    color: context.colors.paper,
    child: AnimatedOpacity(
      duration: Motion.fade,
      opacity: shown ? 1 : 0.45,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Space.l, vertical: 2),
        child: Row(
          spacing: Space.m,
          children: [
            ReorderableDragStartListener(
              index: index,
              child: Padding(
                padding: const EdgeInsets.all(Space.s),
                child: Icon(Icons.drag_indicator, color: context.colors.inkSoft),
              ),
            ),
            Icon(_icons[section], color: context.colors.ink),
            Expanded(child: Text(sectionLabels[section]!, style: context.display(16, weight: 500))),
            Switch(value: shown, activeTrackColor: context.colors.accent, onChanged: onToggle),
          ],
        ),
      ),
    ),
  );
}
