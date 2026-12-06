import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';
import 'artwork_label.dart';

/// In: whether to show it. Out: a bubble just above the artwork footer saying a tap opens the details.
/// Ignores taps, so the footer under it still opens the details.
class FeedTip extends StatelessWidget {
  const FeedTip({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) => Positioned(
    left: Space.xl,
    right: Space.xl,
    bottom: footerHeightOf(context) + Space.s,
    child: IgnorePointer(
      child: AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: Motion.fade,
        child: Align(
          alignment: Alignment.centerLeft,
          child: DecoratedBox(
            decoration: BoxDecoration(color: OnPhoto.dark.withValues(alpha: 0.85), borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s),
              child: Text(context.l10n.feedTipDetails, style: context.display(14).copyWith(color: OnPhoto.light)),
            ),
          ),
        ),
      ),
    ),
  );
}
