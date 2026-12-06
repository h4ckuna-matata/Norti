import 'package:material_ui/material_ui.dart';

import 'invert.dart';
import 'palette.dart';
import 'tokens.dart';

/// Round profile picture, or the initial of the name when there is none.
class Avatar extends StatelessWidget {
  const Avatar({super.key, required this.name, this.size = 40, this.image});

  final String name;
  final double size;
  final ImageProvider? image;

  @override
  Widget build(BuildContext context) {
    final image = this.image;
    if (image != null) {
      return TrueColors(child: CircleAvatar(radius: size / 2, backgroundColor: context.colors.ink, backgroundImage: image));
    }
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: context.colors.ink,
      child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase(),
          style: context.display(size * 0.42, weight: 600).copyWith(color: context.colors.paper)),
    );
  }
}
