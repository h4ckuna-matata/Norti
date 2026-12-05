import 'package:material_ui/material_ui.dart';

import '../core/api.dart';
import '../ui/ui.dart';

/// Square artwork thumbnail; a plain box with an icon when there is none yet.
class ArtworkThumb extends StatelessWidget {
  const ArtworkThumb({super.key, required this.path, required this.size});

  final String? path;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: path == null
        ? ColoredBox(color: inkSoft, child: Icon(Icons.image_outlined, color: paper, size: size / 3))
        : Image.network(mediaUrl(path!), fit: BoxFit.cover),
  );
}
