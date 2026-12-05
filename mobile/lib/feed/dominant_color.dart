import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

// >------------------------------------------------------------------- Constants
const _sampleSize = 32;
const _mute = 0.15;
const _grey = Color(0xFF808080);

/// Background color of an artwork, computed once per image.
final dominantColorProvider = FutureProvider.family<Color, ImageProvider>((ref, image) => dominantColorOf(image));

Future<Color> dominantColorOf(ImageProvider image) async => _muted(dominantOf(await _smallPixels(image)));

/// In: RGBA bytes. Out: average color of the most common 3-bit-per-channel bucket.
Color dominantOf(Uint8List rgba) {
  final buckets = <int, List<int>>{};
  for (var i = 0; i + 3 < rgba.length; i += 4) {
    if (rgba[i + 3] < 128) continue;
    final key = (rgba[i] >> 5) << 6 | (rgba[i + 1] >> 5) << 3 | rgba[i + 2] >> 5;
    final b = buckets.putIfAbsent(key, () => [0, 0, 0, 0]);
    b[0]++;
    b[1] += rgba[i];
    b[2] += rgba[i + 1];
    b[3] += rgba[i + 2];
  }
  if (buckets.isEmpty) return _grey;
  final top = buckets.values.reduce((a, b) => b[0] > a[0] ? b : a);
  return Color.fromARGB(255, top[1] ~/ top[0], top[2] ~/ top[0], top[3] ~/ top[0]);
}

bool isDark(Color color) => color.computeLuminance() < 0.35;

Color _muted(Color color) => Color.lerp(color, _grey, _mute)!;

// Non-uniform resize keeps area proportions, which is all the color count needs.
Future<Uint8List> _smallPixels(ImageProvider image) async {
  final stream = ResizeImage(image, width: _sampleSize, height: _sampleSize)
      .resolve(ImageConfiguration.empty);
  final done = Completer<ui.Image>();
  late final ImageStreamListener listener;
  listener = ImageStreamListener(
    (info, _) => done.complete(info.image),
    onError: (e, s) => done.completeError(e, s),
  );
  stream.addListener(listener);
  try {
    final pixels = await (await done.future).toByteData();
    return pixels!.buffer.asUint8List();
  } finally {
    stream.removeListener(listener);
  }
}
