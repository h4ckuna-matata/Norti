import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../ui/ui.dart';

/// Square artwork thumbnail; a plain box with an icon when there is none yet.
class ArtworkThumb extends ConsumerWidget {
  const ArtworkThumb({super.key, required this.path, required this.size});

  final String? path;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SizedBox.square(
    dimension: size,
    child: path == null
        ? ColoredBox(color: context.colors.inkSoft, child: Icon(Icons.image_outlined, color: context.colors.paper, size: size / 3))
        : TrueColors(
            child: Image(image: CachedNetworkImageProvider(mediaUrl(ref.watch(baseUrlProvider), path!)), fit: BoxFit.cover),
          ),
  );
}
