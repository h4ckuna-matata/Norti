import 'package:material_ui/material_ui.dart';

import '../../ui/ui.dart';

/// Titled block of one editor tab: "CZCIONKA" and its controls.
class EditGroup extends StatelessWidget {
  const EditGroup({super.key, required this.title, required this.child, this.hint, this.padChild = true});

  final String title;
  final String? hint;
  final Widget child;
  final bool padChild;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: Space.xl),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.xl),
          child: Text(title.toUpperCase(), style: context.mono(11, color: context.colors.ink).copyWith(letterSpacing: 2)),
        ),
        if (hint != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.xs, Space.xl, 0),
            child: Text(hint!, style: context.mono(11)),
          ),
        const SizedBox(height: Space.m),
        padChild
            ? Padding(
                padding: const EdgeInsets.symmetric(horizontal: Space.xl),
                child: child,
              )
            : child,
      ],
    ),
  );
}

/// Horizontal scroller of choices that lines up with the group padding.
class ChoiceStrip extends StatelessWidget {
  const ChoiceStrip({super.key, required this.height, required this.children});

  final double height;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: textHeight(context, height, 14), // grows with ChoiceCard's caption
    child: ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: Space.xl),
      children: [
        for (final c in children)
          Padding(
            padding: const EdgeInsets.only(right: Space.m),
            child: c,
          ),
      ],
    ),
  );
}

/// A tappable option with a picture and a caption; the chosen one gets a thick ring and a check.
class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.selected,
    required this.onTap,
    required this.label,
    required this.child,
    this.width = 76,
    this.height = 76,
  });

  final bool selected;
  final VoidCallback onTap;
  final String label;
  final Widget child;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => Semantics(
    selected: selected,
    button: true,
    label: label,
    child: GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: width,
        child: Column(
          spacing: Space.s,
          children: [
            AnimatedContainer(
              duration: Motion.fade,
              curve: Curves.easeOut,
              width: width,
              height: height,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: selected ? context.colors.accent : context.colors.ink.withValues(alpha: 0.12), width: selected ? 2.5 : 1),
              ),
              child: Stack(
                children: [
                  Positioned.fill(
                    child: ClipRRect(borderRadius: BorderRadius.circular(10), child: child),
                  ),
                  if (selected)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: CircleAvatar(
                        radius: 9,
                        backgroundColor: context.colors.accent,
                        child: Icon(Icons.check, size: 12, color: context.colors.paper),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              label,
              style: context.mono(10.5, color: selected ? context.colors.ink : context.colors.inkSoft),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    ),
  );
}
