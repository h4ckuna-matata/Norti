import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api/generated/api.dart';
import '../feed/artwork_format.dart';
import '../feed/feed_provider.dart';
import '../ui/l10n.dart';

// >------------------------------------------------------------------- Constants
const _channel = MethodChannel('artapp/wall');

/// What the photo fallback screen needs: the artwork and its image bytes.
typedef WallArgs = ({ArtworkOut work, Uint8List image});

/// Shows the artwork on the user's wall: in AR when the phone supports it, else on a photo of the wall.
/// In: the artwork (must have an image). Out: opens the AR screen or pushes /wall; returns once opened.
Future<void> openWallView(BuildContext context, Dio dio, ArtworkOut work) async {
  final path = work.imageUrl;
  if (path == null) return;
  final messenger = ScaffoldMessenger.of(context);
  final t = context.l10n;
  try {
    final response = await dio.get<List<int>>(
      artworkImageUrl(dio.options.baseUrl, path),
      options: Options(responseType: ResponseType.bytes),
    );
    final image = Uint8List.fromList(response.data!);
    final ar = await _channel.invokeMethod<bool>('isArSupported') ?? false;
    if (ar) {
      await _channel.invokeMethod('open', {
        'bytes': image,
        'widthCm': work.widthCm.toDouble(),
        'heightCm': work.heightCm.toDouble(),
        'title': titleOf(t, work),
      });
    } else if (context.mounted) {
      await context.push('/wall', extra: (work: work, image: image));
    }
  } on DioException {
    messenger.showSnackBar(SnackBar(content: Text(t.wallLoadFailed)));
  }
}
