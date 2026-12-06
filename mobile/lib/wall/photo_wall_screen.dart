import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../core/api/generated/api.dart';
import '../feed/artwork_format.dart';
import '../ui/ui.dart';
import 'wall_frame.dart';

/// Fallback without AR: the user photographs their wall and places the artwork on it by hand.
/// There is no real scale here, so the size label stays visible.
class PhotoWallScreen extends StatefulWidget {
  const PhotoWallScreen({super.key, required this.work, required this.image});

  final ArtworkOut work;
  final Uint8List image;

  @override
  State<PhotoWallScreen> createState() => _PhotoWallScreenState();
}

class _PhotoWallScreenState extends State<PhotoWallScreen> {
  final _shotKey = GlobalKey();
  Uint8List? _photo;
  WallFrame _frame = WallFrame.none;
  Offset? _center;
  double _pxPerCm = 0;
  double _rotation = 0;
  ({Offset focal, Offset center, double px, double rotation})? _gestureStart;

  Future<void> _pick(ImageSource source) async {
    final file = await ImagePicker().pickImage(source: source, maxWidth: 2400);
    if (file == null) return;
    final bytes = await file.readAsBytes();
    setState(() => _photo = bytes);
  }

  // Shares the photo with the artwork only; labels and controls sit outside the captured boundary.
  Future<void> _share() async {
    final title = titleOf(context.l10n, widget.work);
    final boundary = _shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final image = await boundary.toImage(pixelRatio: MediaQuery.devicePixelRatioOf(context));
    final png = await image.toByteData(format: ui.ImageByteFormat.png);
    await SharePlus.instance.share(ShareParams(
      text: title,
      files: [XFile.fromData(png!.buffer.asUint8List(), mimeType: 'image/png', name: 'na-scianie.png')],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final photo = _photo;
    return Scaffold(
      backgroundColor: photo == null ? context.colors.paper : OnPhoto.dark,
      body: photo == null ? _intro() : _placing(photo),
    );
  }

  Widget _intro() => SafeArea(
    child: Padding(
      padding: const EdgeInsets.fromLTRB(28, Space.s, 28, 40),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, spacing: Space.xl, children: [
        AppIconButton(icon: Icons.close, tooltip: context.l10n.commonClose, onPressed: () => Navigator.pop(context)),
        Expanded(
          child: Container(
            decoration: BoxDecoration(border: Border.all(color: context.colors.inkSoft, width: 0.5)),
            alignment: Alignment.center,
            child: Icon(Icons.photo_camera_outlined, size: 56, color: context.colors.inkSoft),
          ),
        ),
        Text(context.l10n.wallIntroTitle, style: context.display(30, weight: 800)),
        Text(context.l10n.wallIntroBody,
            style: context.mono(12).copyWith(height: 1.55)),
        AppButton(label: context.l10n.wallTakePhoto, onPressed: () => _pick(ImageSource.camera)),
        Center(
          child: AppButton(
            label: context.l10n.wallPickFromGallery,
            kind: AppButtonKind.quiet,
            onPressed: () => _pick(ImageSource.gallery),
          ),
        ),
      ]),
    ),
  );

  Widget _placing(Uint8List photo) => LayoutBuilder(builder: (context, box) {
    final work = widget.work;
    // First guess: the artwork takes about 45% of the screen width.
    if (_pxPerCm == 0) _pxPerCm = box.maxWidth * 0.45 / work.widthCm;
    final center = _center ??= Offset(box.maxWidth / 2, box.maxHeight * 0.38);
    final outer = Size(
      (work.widthCm + 2 * _frame.padCm) * _pxPerCm,
      (work.heightCm + 2 * _frame.padCm) * _pxPerCm,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onScaleStart: (d) => _gestureStart = (focal: d.focalPoint, center: center, px: _pxPerCm, rotation: _rotation),
      onScaleUpdate: (d) {
        final start = _gestureStart!;
        setState(() {
          _center = start.center + (d.focalPoint - start.focal);
          _pxPerCm = (start.px * d.scale).clamp(0.5, 20.0);
          _rotation = start.rotation + d.rotation;
        });
      },
      child: Stack(children: [
        // Outside the boundary: the shared picture must not carry this filter.
        TrueColors(child: RepaintBoundary(
          key: _shotKey,
          child: Stack(children: [
            Positioned.fill(child: Image.memory(photo, fit: BoxFit.cover)),
            Positioned(
              left: center.dx - outer.width / 2,
              top: center.dy - outer.height / 2,
              width: outer.width,
              height: outer.height,
              child: Transform.rotate(
                angle: _rotation,
                child: FramedArtwork(image: widget.image, frame: _frame, pxPerCm: _pxPerCm),
              ),
            ),
          ]),
        )),
        Positioned(
          left: center.dx - 80,
          top: center.dy + outer.height / 2 + Space.s,
          width: 160,
          child: IgnorePointer(
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(color: OnPhoto.scrim, borderRadius: BorderRadius.circular(10)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: Space.s, vertical: 3),
                  child: Text(sizeLine(work), style: context.mono(11, color: OnPhoto.light)),
                ),
              ),
            ),
          ),
        ),
        SafeArea(child: _controls()),
      ]),
    );
  });

  Widget _controls() => Padding(
    padding: const EdgeInsets.fromLTRB(Space.l, Space.l, Space.l, 28),
    child: Column(children: [
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        DecoratedBox(
          decoration: const BoxDecoration(color: OnPhoto.scrim, shape: BoxShape.circle),
          child: AppIconButton(icon: Icons.close, tooltip: context.l10n.commonClose, onPressed: () => Navigator.pop(context), color: OnPhoto.light),
        ),
        FilledButton.icon(
          onPressed: _share,
          style: FilledButton.styleFrom(backgroundColor: OnPhoto.light, foregroundColor: OnPhoto.dark, shape: const StadiumBorder()),
          icon: const Icon(Icons.ios_share, size: 16),
          label: Text(context.l10n.wallShare, style: context.display(14, weight: 600)),
        ),
      ]),
      const Spacer(),
      DecoratedBox(
        decoration: BoxDecoration(color: OnPhoto.scrim, borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Space.m, vertical: Space.s),
          child: Text(context.l10n.wallGestureHint, style: context.mono(11, color: OnPhoto.light)),
        ),
      ),
      const SizedBox(height: 14),
      FrameChips(selected: _frame, onSelected: (f) => setState(() => _frame = f)),
    ]),
  );
}
