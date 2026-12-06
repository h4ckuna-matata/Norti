import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../ui/ui.dart';

/// A frame around the artwork; widths in cm. Same values as WallFrame in the Android code.
enum WallFrame {
  none(0, 0, Colors.transparent),
  black(2, 0, frameBlack),
  white(2, 0, frameWhite),
  oak(3, 0, frameOak),
  walnut(3, 0, frameWalnut),
  gold(4, 0, frameGold),
  metal(1, 0, frameMetal),
  mat(1.5, 6, frameBlack),
  whiteMat(1.5, 6, frameWhite);

  const WallFrame(this.frameCm, this.matCm, this.color);

  final double frameCm;
  final double matCm;
  final Color color;

  String label(AppLocalizations t) => switch (this) {
    WallFrame.none => t.wallFrameNone,
    WallFrame.black => t.wallFrameBlack,
    WallFrame.white => t.wallFrameWhite,
    WallFrame.oak => t.wallFrameOak,
    WallFrame.walnut => t.wallFrameWalnut,
    WallFrame.gold => t.wallFrameGold,
    WallFrame.metal => t.wallFrameMetal,
    WallFrame.mat => t.wallFrameMat,
    WallFrame.whiteMat => t.wallFrameWhiteMat,
  };

  double get padCm => frameCm + matCm;
}

/// The artwork in its frame and mat, drawn at [pxPerCm]. The frame grows outwards.
class FramedArtwork extends StatelessWidget {
  const FramedArtwork({super.key, required this.image, required this.frame, required this.pxPerCm});

  final Uint8List image;
  final WallFrame frame;
  final double pxPerCm;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: frame.color,
      boxShadow: [
        BoxShadow(color: OnPhoto.dark.withValues(alpha: 0.35), blurRadius: 18, offset: const Offset(0, 10)),
        BoxShadow(color: OnPhoto.dark.withValues(alpha: 0.3), blurRadius: 4, offset: const Offset(0, 2)),
      ],
    ),
    child: Padding(
      padding: EdgeInsets.all(frame.frameCm * pxPerCm),
      child: ColoredBox(
        color: matWhite,
        child: Padding(
          padding: EdgeInsets.all(frame.matCm * pxPerCm),
          child: Image.memory(image, fit: BoxFit.fill, gaplessPlayback: true),
        ),
      ),
    ),
  );
}

/// Row of frame choices over a photo; the selected one is light.
class FrameChips extends StatelessWidget {
  const FrameChips({super.key, required this.selected, required this.onSelected});

  final WallFrame selected;
  final ValueChanged<WallFrame> onSelected;

  @override
  Widget build(BuildContext context) => Wrap(
    alignment: WrapAlignment.center,
    spacing: 6,
    runSpacing: 6,
    children: [
      for (final f in WallFrame.values)
        Semantics(
          selected: f == selected,
          button: true,
          child: GestureDetector(
            onTap: () => onSelected(f),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 14),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: f == selected ? OnPhoto.light : OnPhoto.scrim,
                borderRadius: BorderRadius.circular(22),
              ),
              child: Text(f.label(context.l10n), style: context.mono(12, color: f == selected ? OnPhoto.dark : OnPhoto.light)),
            ),
          ),
        ),
    ],
  );
}
